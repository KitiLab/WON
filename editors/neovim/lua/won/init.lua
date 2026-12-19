local M = {}

local function find_bin(name)
  if vim.fn.executable(name) == 1 then
    return name
  end
  local won_home = vim.env.WON_HOME
  if won_home and won_home ~= "" then
    local p = won_home .. "/bin/" .. name
    if vim.fn.executable(p) == 1 then
      return p
    end
  end
  local home_bin = vim.fn.expand("~/.won/bin/" .. name)
  if vim.fn.executable(home_bin) == 1 then
    return home_bin
  end
  return name
end

function M.attach_lsp(bufnr)
  local won_bin = find_bin("won")
  if vim.fn.executable(won_bin) ~= 1 then
    return
  end
  local root_dir = vim.fs.dirname(
    vim.fs.find({ "won.toml", ".git", "VERSION" }, { upward = true, path = vim.api.nvim_buf_get_name(bufnr) })[1]
      or vim.api.nvim_buf_get_name(bufnr)
  )
  vim.lsp.start({
    name = "won-lsp",
    cmd = { won_bin, "lsp" },
    root_dir = root_dir,
    filetypes = { "won" },
  }, { bufnr = bufnr })
end

function M.setup()
  vim.api.nvim_create_user_command("WonBuild", function()
    local file = vim.fn.expand("%:p")
    local out = vim.fn.expand("%:p:r")
    vim.cmd("!" .. find_bin("wonc") .. " build -o " .. vim.fn.shellescape(out) .. " " .. vim.fn.shellescape(file))
  end, {})

  vim.api.nvim_create_user_command("WonRun", function()
    local file = vim.fn.expand("%:p")
    local out = "/tmp/" .. vim.fn.expand("%:t:r")
    vim.cmd("!" .. find_bin("wonc") .. " build -o " .. vim.fn.shellescape(out) .. " " .. vim.fn.shellescape(file) .. " && " .. vim.fn.shellescape(out))
  end, {})

  vim.api.nvim_create_user_command("WonSeal", function()
    local file = vim.fn.expand("%:p")
    local out = vim.fn.expand("%:p:r") .. "_sealed"
    vim.cmd("!" .. find_bin("wonc") .. " build --seal-caps -o " .. vim.fn.shellescape(out) .. " " .. vim.fn.shellescape(file))
  end, {})

  vim.api.nvim_create_user_command("WonAudit", function()
    local file = vim.fn.expand("%:p")
    vim.cmd("!" .. find_bin("wonc") .. " audit " .. vim.fn.shellescape(file))
  end, {})
end

return M
