---@type overseer.TemplateFileDefinition
return {
  name = "pnpm Dev",
  builder = function()
    return {
      cmd = { "pnpm", "dev" },
      components = { "default" },
    }
  end,
  condition = {
    callback = function(search)
      local dir = (search and search.dir) or vim.fn.getcwd()
      return vim.fn.filereadable(dir .. "/pnpm-lock.yaml") == 1
    end,
  },
}
