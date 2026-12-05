#!/usr/bin/env bash

# hdev: open the current repo as a Herdr workspace with nvim, claude and lazygit tabs.

set -euo pipefail

SESSION="${HDEV_SESSION:-Personal}"
TABS=('nvim=nvim' 'claude=claude' 'lazygit=lazygit')

function usage() {
    cat <<EOF
Usage: hdev

Opens the current repo (or folder) as a Herdr workspace and switches to it.
Inside Herdr it joins the current session; outside it uses the ${SESSION}
session (set HDEV_SESSION to change it) and attaches. Rerunning just switches.
EOF
}

function die() {
    echo "hdev: $*" >&2
    exit 1
}

function inside_herdr() {
    [[ "${HERDR_ENV:-}" == 1 ]]
}

# Inside Herdr, calls go to the session this shell runs in.
function hd() {
    if inside_herdr; then
        herdr "$@"
    else
        herdr --session "${SESSION}" "$@"
    fi
}

function session_status() {
    herdr session list | awk -v name="${SESSION}" '$1 == name { print $2 }'
}

function start_session() {
    local status
    status="$(session_status)"

    [[ "${status}" == running ]] && return 0

    echo "Starting herdr session ${SESSION}..."
    nohup herdr --session "${SESSION}" server >/dev/null 2>&1 &

    for _ in {1..50}; do
        if [[ "$(session_status)" == running ]]; then
            [[ "${status}" == stopped ]] && restore_programs
            return 0
        fi
        sleep 0.1
    done

    die "herdr session ${SESSION} did not start"
}

# The command a tab with this label runs; fails for a tab hdev didn't make.
function tab_command() {
    local spec
    for spec in "${TABS[@]}"; do
        [[ "${spec%%=*}" == "$1" ]] && { echo "${spec#*=}"; return 0; }
    done
    return 1
}

# A stopped session (e.g. after a reboot) comes back with its layout, and herdr
# resumes each Claude tab from its saved session. Every other tab is a bare shell,
# so start its program again. Tabs hdev didn't make are left alone.
function restore_programs() {
    local tab label pane cmd

    echo "Restoring programs in ${SESSION}..."
    while read -r tab label <&3; do
        cmd="$(tab_command "${label}")" || continue
        pane="$(hd pane list | jq -r --arg tab "${tab}" '[.result.panes[] | select(.tab_id == $tab)][0].pane_id')"
        # herdr resumes a Claude tab that has a saved session; start one only if it hasn't
        if [[ "${label}" == claude ]] \
            && [[ "$(hd pane get "${pane}" | jq '.result.pane.agent_session != null')" == true ]]; then
            continue
        fi
        wait_for_pane "${pane}" && hd pane run "${pane}" "${cmd}" >/dev/null
    done 3< <(hd tab list | jq -r '.result.tabs[] | "\(.tab_id) \(.label)"')
}

# A restored pane's shell starts a moment after the server does.
function wait_for_pane() {
    for _ in {1..50}; do
        hd pane process-info --pane "$1" >/dev/null 2>&1 && return 0
        sleep 0.1
    done
    echo "hdev: pane $1 did not come back; skipped" >&2
    return 1
}

function workspace_id() {
    hd workspace list \
        | jq -r --arg label "$1" '.result.workspaces[] | select(.label == $label) | .workspace_id' \
        | head -1
}

# Commands are typed into each tab's shell, so the shell (and any crash output)
# stays visible if the program exits.
function create_workspace() {
    local label="$1" dir="$2" created ws_id first_tab first_pane spec pane

    echo "Creating workspace ${label}..."
    created="$(hd workspace create --cwd "${dir}" --label "${label}" --no-focus)"
    ws_id="$(jq -r .result.workspace.workspace_id <<<"${created}")"
    first_tab="$(jq -r .result.tab.tab_id <<<"${created}")"
    first_pane="$(jq -r .result.root_pane.pane_id <<<"${created}")"

    hd tab rename "${first_tab}" "${TABS[0]%%=*}" >/dev/null

    for spec in "${TABS[@]:1}"; do
        pane="$(hd tab create --workspace "${ws_id}" --cwd "${dir}" --label "${spec%%=*}" --no-focus \
            | jq -r .result.root_pane.pane_id)"
        hd pane run "${pane}" "${spec#*=}" >/dev/null
    done

    hd pane run "${first_pane}" "${TABS[0]#*=}" >/dev/null
    hd tab focus "${first_tab}" >/dev/null
}

# Title-cased name for the sidebar. The remote's repo name keeps word breaks a folder
# often drops (claude-code vs ~/.claudecode): claude-code -> Claude Code, TravelMap -> Travel Map.
function workspace_label() {
    local dir="$1" name

    name="$(git -C "${dir}" remote get-url origin 2>/dev/null || true)"
    name="$(basename "${name:-${dir}}" .git)"
    name="${name#.}"

    sed -E 's/([a-z0-9])([A-Z])/\1 \2/g; s/[-_.]+/ /g' <<<"${name}" \
        | awk '{ for (i = 1; i <= NF; i++) $i = toupper(substr($i, 1, 1)) substr($i, 2) } 1'
}

function main() {
    local tool dir label

    case "${1:-}" in
        '') ;;
        -h | --help) usage; return ;;
        *) die "unexpected argument '$1' (see hdev --help)" ;;
    esac

    for tool in herdr jq; do
        command -v "${tool}" >/dev/null 2>&1 || die "${tool} not found"
    done

    dir="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
    label="$(workspace_label "${dir}")"

    inside_herdr || start_session
    [[ -n "$(workspace_id "${label}")" ]] || create_workspace "${label}" "${dir}"
    hd workspace focus "$(workspace_id "${label}")" >/dev/null

    inside_herdr || exec herdr session attach "${SESSION}"
}

main "$@"
