local mason_packages = vim.fn.stdpath("data") .. "/mason/packages"
local global_plugins = {}

local svelte_plugin = mason_packages .. "/svelte-language-server/node_modules/typescript-svelte-plugin"
if vim.uv.fs_stat(svelte_plugin) then
  table.insert(global_plugins, {
    name = "typescript-svelte-plugin",
    location = svelte_plugin,
    enableForWorkspaceTypeScriptVersions = true,
    languages = { "svelte" },
  })
end

local astro_plugin = mason_packages .. "/astro-language-server/node_modules/@astrojs/ts-plugin"
if vim.uv.fs_stat(astro_plugin) then
  table.insert(global_plugins, {
    name = "@astrojs/ts-plugin",
    location = astro_plugin,
    enableForWorkspaceTypeScriptVersions = true,
    languages = { "astro" },
  })
end

---@type vim.lsp.Config
return {
  on_attach = function(client, bufnr)
    if client and client.server_capabilities.semanticTokensProvider then
      client.server_capabilities.semanticTokensProvider.range = false
    end

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
    end

    map("n", "gS", function()
      local params = vim.lsp.util.make_position_params(0, client.offset_encoding or "utf-16")
      client:request("workspace/executeCommand", {
        command = "typescript.goToSourceDefinition",
        arguments = { params.textDocument.uri, params.position },
      }, function(err, result)
        if err then
          vim.notify("goToSourceDefinition: " .. err.message, vim.log.levels.ERROR)
          return
        end
        if result and #result > 0 then
          vim.lsp.util.show_document(result[1], client.offset_encoding or "utf-16", { focus = true })
        else
          vim.notify("No source definition found", vim.log.levels.INFO)
        end
      end, bufnr)
    end, "Goto source definition")

    map("n", "<leader>co", function()
      client:exec_cmd({
        title = "Organize imports",
        command = "typescript.organizeImports",
        arguments = { vim.uri_from_bufnr(bufnr) },
      }, { bufnr = bufnr })
    end, "Organize imports")

    map("n", "<leader>cU", function()
      client:exec_cmd({
        title = "Remove unused imports",
        command = "typescript.removeUnusedImports",
        arguments = { vim.uri_from_bufnr(bufnr) },
      }, { bufnr = bufnr })
    end, "Remove unused imports")
  end,
  filetypes = {
    "javascript",
    "javascriptreact",
    "javascript.jsx",
    "typescript",
    "typescriptreact",
    "typescript.tsx",
  },
  settings = {
    complete_function_calls = true,
    vtsls = {
      enableMoveToFileCodeAction = true,
      autoUseWorkspaceTsdk = true,
      tsserver = #global_plugins > 0 and { globalPlugins = global_plugins } or nil,
      experimental = {
        maxInlayHintLength = 30,
        completion = {
          enableServerSideFuzzyMatch = true,
        },
      },
    },
    typescript = {
      updateImportsOnFileMove = { enabled = "always" },
      suggest = { completeFunctionCalls = true },
      preferences = { useAliasesForRenames = false },
      inlayHints = {
        enumMemberValues = { enabled = true },
        functionLikeReturnTypes = { enabled = true },
        parameterNames = { enabled = "literals" },
        parameterTypes = { enabled = true },
        propertyDeclarationTypes = { enabled = true },
        variableTypes = { enabled = false },
      },
    },
    javascript = {
      updateImportsOnFileMove = { enabled = "always" },
      suggest = { completeFunctionCalls = true },
      preferences = { useAliasesForRenames = false },
      inlayHints = {
        enumMemberValues = { enabled = true },
        functionLikeReturnTypes = { enabled = true },
        parameterNames = { enabled = "literals" },
        parameterTypes = { enabled = true },
        propertyDeclarationTypes = { enabled = true },
        variableTypes = { enabled = false },
      },
    },
  },
}
