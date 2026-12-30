local util = require("lspconfig.util")

---@type vim.lsp.Config
return {
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    local root = util.root_pattern(".graphqlrc*", ".graphql.config.*", "graphql.config.*")(fname)
    if root then
      on_dir(root)
    elseif vim.bo[bufnr].filetype == "graphql" and fname ~= "" then
      on_dir(vim.fs.dirname(fname))
    end
  end,
}
