vim.bo.commentstring = "// %s"
vim.bo.expandtab = true
vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.softtabstop = 4

local ok, won = pcall(require, "won")
if ok then
  won.attach_lsp(0)
end
