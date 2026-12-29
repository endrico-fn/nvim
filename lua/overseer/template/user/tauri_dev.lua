---@type overseer.TemplateFileDefinition
return {
  name = "Tauri Dev",
  builder = function()
    return {
      cmd = { "cargo", "tauri", "dev" },
      components = { "default" },
    }
  end,
  condition = {
    callback = function(search)
      local dir = (search and search.dir) or vim.fn.getcwd()
      return vim.fn.filereadable(dir .. "/src-tauri/tauri.conf.json") == 1
    end,
  },
}
