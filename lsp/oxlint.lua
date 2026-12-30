local util = require("lspconfig.util")

---@type vim.lsp.Config
return {
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    local config_files = { ".oxlintrc.json", ".oxlintrc.jsonc", "oxlint.config.ts", "oxlint.config.mts" }
    local root_markers = util.insert_package_json(
      vim.fn.has("nvim-0.11.3") == 1 and { config_files } or config_files,
      { "oxlint", "vite%-plus" },
      fname
    )
    root_markers = util.root_markers_with_field(
      root_markers,
      { "vite.config.ts" },
      { "vite%-plus", "lint:" },
      fname,
      "all"
    )
    local root = vim.fs.root(fname, root_markers)
    if root then
      on_dir(root)
    end
  end,
}
