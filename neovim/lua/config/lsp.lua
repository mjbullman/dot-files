-- ==============================
-- LSP Configuration
-- Author: Martin Bullman
-- ==============================

-- =============================
-- LSP UI configuration
-- =============================

-- better diagnostic configuration
vim.diagnostic.config({
    virtual_text = false, -- using tiny-inline-diagnostic instead
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = '󰅙',
            [vim.diagnostic.severity.WARN] = '󰀦',
            [vim.diagnostic.severity.HINT] = '󰛨',
            [vim.diagnostic.severity.INFO] = '󰋼',
        },
    },
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    float = {
        border = 'rounded',
        source = 'if_many', -- show source if multiple
        header = '',
        prefix = '',
    },
})

-- enable inlay hints by default (types, parameter names, etc.)
vim.lsp.inlay_hint.enable(true)

-- =============================
-- LSP server configuration
-- =============================

-- configure LSP with Blink.cmp capabilities (applies to all servers)
-- individual server configs are auto-loaded from lsp/<name>.lua by vim.lsp.enable()
vim.lsp.config('*', {
    capabilities = require('blink.cmp').get_lsp_capabilities(),
    root_markers = { '.editorconfig', '.git' },
})

-- enable all LSP servers
vim.lsp.enable({
    'ruff',
    'vtsls',
    'lua_ls',
    'vue_ls',
    'clangd',
    'css_ls',
    'jsonls',
    'bashls',
    'html_ls',
    'marksman',
    'eslint_ls',
    'dockerls',
    'basedpyright',
    'rust_analyzer',
    'markdown-oxide',
})

-- =============================
-- LSP keymaps (global)
-- =============================

-- toggle inlay hints
vim.keymap.set('n', '<leader>th', function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
    vim.notify('Inlay hints: ' .. tostring(vim.lsp.inlay_hint.is_enabled()), vim.log.levels.INFO)
end, { desc = 'Toggle inlay hints' })

-- LSP management
vim.keymap.set('n', '<leader>li', '<cmd>checkhealth vim.lsp<cr>', { desc = 'LSP Info' })
vim.keymap.set('n', '<leader>ll', function()
    vim.cmd.tabnew(vim.lsp.log.get_filename())
end, { desc = 'LSP Log' })
vim.keymap.set('n', '<leader>lr', '<cmd>lsp restart<cr>', { desc = 'LSP Restart' })

-- code lens (native; only servers that advertise codeLensProvider)

-- align code lenses with the line's indent. Native code lens pads each lens
-- line to its range's start column, and vtsls starts that range at the symbol
-- name, so lenses sat under the name instead of under `export`. Responses get
-- their start column moved back to the indent (keeping the order of lenses on
-- one row); the server's own range is restored before codeLens/resolve.
-- Defined before codelens.enable() so the first request is already wrapped.
local lens_cols = setmetatable({}, { __mode = 'k' }) -- lens -> { orig, new }

local function align_lenses(bufnr, lenses)
    local row_min = {}
    for _, lens in ipairs(lenses) do
        local s = lens.range.start
        row_min[s.line] = math.min(row_min[s.line] or math.huge, s.character)
    end
    for _, lens in ipairs(lenses) do
        local s = lens.range.start
        local line = vim.api.nvim_buf_get_lines(bufnr, s.line, s.line + 1, false)[1] or ''
        local indent = math.min(#line:match('^%s*'), row_min[s.line])
        local new = indent + s.character - row_min[s.line]
        lens_cols[lens] = { orig = s.character, new = new }
        s.character = new
    end
end

vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('codelens-align', { clear = true }),
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if not client or client._codelens_aligned then
            return
        end
        client._codelens_aligned = true
        local request = client.request
        client.request = function(self, method, params, handler, bufnr)
            if type(handler) == 'function' and method == 'textDocument/codeLens' then
                local inner = handler
                handler = function(err, result, ctx, ...)
                    if not err and result and vim.api.nvim_buf_is_valid(ctx.bufnr) then
                        align_lenses(ctx.bufnr, result)
                    end
                    return inner(err, result, ctx, ...)
                end
            elseif type(handler) == 'function' and method == 'codeLens/resolve' and lens_cols[params] then
                local cols = lens_cols[params]
                params = vim.deepcopy(params)
                params.range.start.character = cols.orig
                local inner = handler
                handler = function(err, result, ctx, ...)
                    if not err and result then
                        result.range.start.character = cols.new
                        lens_cols[result] = cols
                    end
                    return inner(err, result, ctx, ...)
                end
            end
            return request(self, method, params, handler, bufnr)
        end
    end,
})

vim.lsp.codelens.enable(true)

vim.keymap.set('n', '<leader>lc', vim.lsp.codelens.run, { desc = 'Run code lens' })
vim.keymap.set('n', '<leader>tl', function()
    local on = not vim.lsp.codelens.is_enabled()
    vim.lsp.codelens.enable(on)
    vim.notify('Code lens: ' .. tostring(on), vim.log.levels.INFO)
end, { desc = 'Toggle code lens' })

-- =============================
-- LSP keymaps (buffer-local)
-- =============================

-- create autocmd that fires when LSP attaches to buffer
vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('UserLspConfig', {}),
    callback = function(ev)
        -- navigation with Telescope LSP pickers (better UI)
        vim.keymap.set('n', 'gd', '<cmd>Telescope lsp_definitions<cr>', {
            buffer = ev.buf,
            desc = 'Go to definition',
        })
        vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, {
            buffer = ev.buf,
            desc = 'Go to declaration',
        })
        vim.keymap.set('n', 'gi', '<cmd>Telescope lsp_implementations<cr>', {
            buffer = ev.buf,
            desc = 'Go to implementation',
        })
        vim.keymap.set('n', 'gr', '<cmd>Telescope lsp_references<cr>', {
            buffer = ev.buf,
            desc = 'Show references',
        })
        vim.keymap.set('n', 'gt', '<cmd>Telescope lsp_type_definitions<cr>', {
            buffer = ev.buf,
            desc = 'Go to type definition',
        })

        -- document/workspace symbols with Telescope
        vim.keymap.set('n', '<leader>ls', '<cmd>Telescope lsp_document_symbols<cr>', {
            buffer = ev.buf,
            desc = 'Document symbols',
        })
        vim.keymap.set('n', '<leader>lS', '<cmd>Telescope lsp_dynamic_workspace_symbols<cr>', {
            buffer = ev.buf,
            desc = 'Workspace symbols',
        })

        -- documentation
        vim.keymap.set('n', 'K', vim.lsp.buf.hover, {
            buffer = ev.buf,
            desc = 'Hover documentation',
        })
        vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, {
            buffer = ev.buf,
            desc = 'Signature help',
        })
        -- no insert-mode <C-k>: it shadowed blink's completion-menu nav.
        -- blink shows signature help automatically (signature.enabled = true).

        -- code actions
        vim.keymap.set({ 'n', 'v' }, '<leader>ca', vim.lsp.buf.code_action, {
            buffer = ev.buf,
            desc = 'Code action',
        })
        vim.keymap.set('n', '<leader>cf', function()
            vim.lsp.buf.code_action({ apply = true })
        end, {
            buffer = ev.buf,
            desc = 'Quick fix (apply first action)',
        })
        vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, {
            buffer = ev.buf,
            desc = 'Rename symbol',
        })

        -- formatting is handled by conform.nvim (see config/conform.lua)

        -- workspace folders
        vim.keymap.set('n', '<leader>wa', vim.lsp.buf.add_workspace_folder, {
            buffer = ev.buf,
            desc = 'Add workspace folder',
        })
        vim.keymap.set('n', '<leader>wr', vim.lsp.buf.remove_workspace_folder, {
            buffer = ev.buf,
            desc = 'Remove workspace folder',
        })
        vim.keymap.set('n', '<leader>wl', function()
            print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
        end, {
            buffer = ev.buf,
            desc = 'List workspace folders',
        })

    end,
})
