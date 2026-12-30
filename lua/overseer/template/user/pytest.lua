---@type overseer.TemplateFileDefinition
return {
  name = "Pytest",
  builder = function()
    local cwd = vim.fn.getcwd()
    local venv_pytest = vim.fs.joinpath(cwd, ".venv/bin/pytest")
    local cmd = { "pytest" }
    if vim.fn.executable(venv_pytest) == 1 then
      cmd = { venv_pytest }
    elseif vim.fn.filereadable(vim.fs.joinpath(cwd, "uv.lock")) == 1 and vim.fn.executable("uv") == 1 then
      cmd = { "uv", "run", "pytest" }
    end
    return {
      cmd = cmd,
      components = { { "on_output_quickfix", open_on_match = true }, "default" },
    }
  end,
  condition = {
    callback = function(search)
      local dir = (search and search.dir) or vim.fn.getcwd()
      return vim.fn.filereadable(dir .. "/pyproject.toml") == 1 or vim.fn.filereadable(dir .. "/pytest.ini") == 1
    end,
  },
}
