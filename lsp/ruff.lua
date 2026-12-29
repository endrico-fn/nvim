return {
  on_attach = function(client)
    -- Yield hover docs to basedpyright / ty
    client.server_capabilities.hoverProvider = false
  end,
  init_options = {
    settings = {
      logLevel = "error",
    },
  },
}
