local function uses_ty(bufnr)
  if vim.fs.root(bufnr, { "ty.toml" }) then
    return true
  end

  local pyproject_root = vim.fs.root(bufnr, { "pyproject.toml" })
  if pyproject_root then
    local f = io.open(vim.fs.joinpath(pyproject_root, "pyproject.toml"), "r")
    if f then
      local content = f:read("*a")
      f:close()
      if content:match("%[tool%.ty%]") then
        return true
      end
    end
  end

  return false
end

---@type vim.lsp.Config
return {
  -- Conditional hybrid Python setup: yield to `ty` when the project explicitly
  -- configures `ty.toml` or `[tool.ty]` in `pyproject.toml`.
  root_dir = function(bufnr, on_dir)
    if uses_ty(bufnr) then
      return
    end
    local root = vim.fs.root(bufnr, {
      "pyrightconfig.json",
      "pyproject.toml",
      "setup.py",
      "setup.cfg",
      "requirements.txt",
      "Pipfile",
      ".git",
    })
    local bufname = vim.api.nvim_buf_get_name(bufnr)
    local fallback = bufname ~= "" and vim.fs.dirname(bufname) or vim.fn.getcwd()
    on_dir(root or fallback)
  end,
  settings = {
    basedpyright = {
      disableOrganizeImports = true,
      analysis = {
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "openFilesOnly",
        typeCheckingMode = "standard",
        inlayHints = {
          variableTypes = true,
          functionReturnTypes = true,
          callArgumentNames = true,
          genericTypes = false,
        },
      },
    },
  },
}
