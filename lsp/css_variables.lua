---@type vim.lsp.Config
return {
  -- Only attach when a real project root exists (avoids scanning **/*.css from cwd on standalone files).
  -- Keeps colorProvider enabled because css-variables-language-server only reports var(--...) usages,
  -- complementing nvim-colorizer.lua (literals) and cssls (colorProvider disabled).
  root_dir = function(bufnr, on_dir)
    local root_markers = {
      { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock", "package.json" },
      { ".git" },
    }
    local project_root = vim.fs.root(bufnr, root_markers)
    if project_root then
      on_dir(project_root)
    end
  end,
}
