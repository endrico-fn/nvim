return {
  before_init = function(_, config)
    local ok, schemastore = pcall(require, "schemastore")
    if not ok then
      return
    end
    config.settings = config.settings or {}
    config.settings.yaml = config.settings.yaml or {}
    config.settings.yaml.schemas =
      vim.tbl_deep_extend("force", config.settings.yaml.schemas or {}, schemastore.yaml.schemas())
  end,
  settings = {
    yaml = {
      schemaStore = {
        -- Disable built-in schemaStore to avoid duplicate fetches with SchemaStore.nvim
        enable = false,
        url = "",
      },
      format = { enable = true },
      validate = true,
      keyOrdering = false,
    },
  },
}
