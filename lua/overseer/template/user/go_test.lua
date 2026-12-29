---@type overseer.TemplateFileDefinition
return {
  name = "Go Test All",
  builder = function()
    return {
      cmd = { "go", "test", "-v", "./..." },
      components = { { "on_output_quickfix", open_on_match = true }, "default" },
    }
  end,
  condition = {
    callback = function(search)
      local dir = (search and search.dir) or vim.fn.getcwd()
      return vim.fn.filereadable(dir .. "/go.mod") == 1
    end,
  },
}
