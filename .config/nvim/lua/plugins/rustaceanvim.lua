
local function reload_workspace(bufnr)
  local clients = vim.lsp.get_clients { bufnr = bufnr, name = 'rust_analyzer' }
  for _, client in ipairs(clients) do
    vim.notify 'Reloading Cargo Workspace'
    ---@diagnostic disable-next-line:param-type-mismatch
    client:request('rust-analyzer/reloadWorkspace', nil, function(err)
      if err then
        error(tostring(err))
      end
      vim.notify 'Cargo workspace reloaded'
    end, 0)
  end
end

local function find_nightly_rustfmt()
    if vim.fn.executable("rustup") == 1 then
        local path = vim.trim(vim.fn.system({ "rustup", "which", "--toolchain", "nightly", "rustfmt" }))
        if vim.v.shell_error == 0 and vim.fn.executable(path) == 1 then
            return path
        end
    end
end

-- vim.print("vim.g.loaded_rustaceanvim check in config = " .. vim.inspect(vim.g.loaded_rustaceanvim))
vim.g.rustaceanvim = function()
    local nightly_rustfmt = find_nightly_rustfmt()
    return {
        -- LSP configuration
        server = {
            cmd = { "rust-analyzer" },
            -- Keep rust-analyzer's built-in formatter path so it passes the selected lines.
            cmd_env = nightly_rustfmt and { RUSTFMT = nightly_rustfmt },
            on_attach = function(client, bufnr)
                -- you can also put keymaps in here
                -- supports rust-analyzer's grouping
                -- or vim.lsp.buf.codeAction() if you don't want grouping.
                vim.keymap.set( "n", "gra", function() vim.cmd.RustLsp('codeAction')
                    end, { silent = true, buffer = bufnr })
                -- Override Neovim's built-in hover keymap with rustaceanvim's hover actions
                vim.keymap.set( "n", "K", function() vim.cmd.RustLsp({ 'hover', 'actions' }) end,
                    { silent = true, buffer = bufnr })
                -- Copied this from nvim.lspconfig, not sure if it's anymore useful
                vim.api.nvim_buf_create_user_command(bufnr, 'LspCargoReload', function()
                    reload_workspace(bufnr)
                end, { desc = 'Reload current cargo workspace' })
            end,
            default_settings = {
                -- rust-analyzer language server configuration
                ['rust-analyzer'] = {
                    cargo = {
                        allTargets = true,
                    },
                    rustfmt = nightly_rustfmt and {
                        rangeFormatting = { enable = true },
                    },
                },
            },
            status_notify_level = "warning",
        },
        dap = {
            adapter = function()
                local dap = require("dap")
                if not dap.adapters.codelldb then
                    require("dap.loader").setup(dap)
                end
                return dap.adapters.codelldb
            end,
            configuration = function()
                return {
                    type = "codelldb",
                    name = "Rust debug",
                    request = "launch",
                    sourceLanguages = { "rust" },
                }
            end,
        },
    }
end

return {
    {
        'mrcjkb/rustaceanvim',
        dependencies = {
            "mfussenegger/nvim-dap",
        },
        version = '^9', -- Recommended
        lazy = false, -- This plugin is already lazy
    }
}
