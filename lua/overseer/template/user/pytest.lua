---@type overseer.TemplateFileDefinition
return {
  name = "Pytest",
  builder = function()
    return {
      cmd = { "pytest" },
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
