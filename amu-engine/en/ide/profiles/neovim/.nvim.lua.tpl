-- AMU project-local Neovim config for @PROJECT@ (3 spaces, UTF-8, 120 cols)
vim.opt_local.tabstop = 3
vim.opt_local.shiftwidth = 3
vim.opt_local.softtabstop = 3
vim.opt_local.expandtab = true
vim.opt_local.textwidth = 120
vim.opt_local.colorcolumn = "120"

-- Optional ada_language_server setup (safe no-op if nvim-lspconfig is absent)
local ok, lspconfig = pcall(require, "lspconfig")
if ok and lspconfig.ada_ls then
  lspconfig.ada_ls.setup({
    settings = {
      ada = {
        projectFile = "@PROJECT_LOWER@.gpr",
      },
    },
  })
end
