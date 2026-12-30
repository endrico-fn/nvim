---@type overseer.TemplateFileDefinition
return {
  name = "Cargo Test",
  builder = function()
    local cmd = vim.fn.executable("cargo-nextest") == 1 and { "cargo", "nextest", "run" } or { "cargo", "test" }
    return {
      cmd = cmd,
      components = { { "on_output_quickfix", open_on_match = true }, "default" },
    }
  end,
  condition = {
    callback = function(search)
      local dir = (search and search.dir) or vim.fn.getcwd()
      return vim.fn.filereadable(dir .. "/Cargo.toml") == 1
    end,
  },
}
