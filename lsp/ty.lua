local function find_ty_root(bufnr)
  local ty_toml = vim.fs.root(bufnr, { "ty.toml" })
  if ty_toml then
    return ty_toml
  end

  local pyproject_root = vim.fs.root(bufnr, { "pyproject.toml" })
  if pyproject_root then
    local f = io.open(vim.fs.joinpath(pyproject_root, "pyproject.toml"), "r")
    if f then
      local content = f:read("*a")
      f:close()
      if content:match("%[tool%.ty[%.%]]") then
        return pyproject_root
      end
    end
  end

  return nil
end

---@type vim.lsp.Config
return {
  -- Conditional hybrid Python setup: only attach `ty` when the project opts in
  -- via `ty.toml` or `[tool.ty]` in `pyproject.toml`; otherwise `basedpyright` owns Python.
  root_dir = function(bufnr, on_dir)
    local root = find_ty_root(bufnr)
    if root then
      on_dir(root)
    end
  end,
}
