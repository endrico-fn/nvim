---@type vim.lsp.Config
return {
  on_init = function(client)
    client.server_capabilities.colorProvider = false
  end,
  settings = {
    css = {
      lint = {
        -- Prevent false warnings on Tailwind v4 directives (@theme, @apply, @source, etc.)
        unknownAtRules = "ignore",
      },
    },
    scss = {
      lint = {
        unknownAtRules = "ignore",
      },
    },
    less = {
      lint = {
        unknownAtRules = "ignore",
      },
    },
  },
}
