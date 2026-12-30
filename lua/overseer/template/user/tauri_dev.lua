---@param dir string
---@return string[]|nil
local function detect_tauri(dir)
  local pkg_path = dir .. "/package.json"
  if vim.fn.filereadable(pkg_path) == 1 then
    local ok, lines = pcall(vim.fn.readfile, pkg_path)
    if ok and lines then
      local parsed_ok, pkg = pcall(vim.json.decode, table.concat(lines, "\n"))
      if parsed_ok and type(pkg) == "table" and pkg.scripts and pkg.scripts.tauri then
        if vim.fn.filereadable(dir .. "/pnpm-lock.yaml") == 1 then
          return { "pnpm", "tauri", "dev" }
        end
        return { "npm", "run", "tauri", "--", "dev" }
      end
    end
  end

  local has_conf = vim.fn.filereadable(dir .. "/src-tauri/tauri.conf.json") == 1
    or #vim.fn.glob(dir .. "/apps/*/src-tauri/tauri.conf.json", false, true) > 0
  if has_conf and vim.fn.executable("cargo-tauri") == 1 then
    return { "cargo", "tauri", "dev" }
  end

  return nil
end

---@type overseer.TemplateFileDefinition
return {
  name = "Tauri Dev",
  builder = function()
    return {
      cmd = detect_tauri(vim.fn.getcwd()) or { "pnpm", "tauri", "dev" },
      components = { "default" },
    }
  end,
  condition = {
    callback = function(search)
      local dir = (search and search.dir) or vim.fn.getcwd()
      return detect_tauri(dir) ~= nil
    end,
  },
}
