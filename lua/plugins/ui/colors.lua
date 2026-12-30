return {
  {
    "catgoose/nvim-colorizer.lua",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      filetypes = { "*" },
      options = {
        parsers = {
          css = true,
          css_fn = true,
          names = { enable = false },
          hex = { rrggbbaa = true },
          css_var = {
            enable = true,
            parsers = { css = true },
          },
          tailwind = {
            enable = true,
            lsp = {
              enable = false,
              disable_document_color = false,
            },
          },
        },
        display = {
          mode = "background",
          disable_document_color = false,
        },
      },
    },
  },

  {
    "uga-rosa/ccc.nvim",
    cmd = { "CccPick", "CccConvert" },
    keys = {
      { "<leader>cP", "<cmd>CccPick<cr>", desc = "Color picker" },
      { "<leader>cT", "<cmd>CccConvert<cr>", desc = "Convert color format" },
    },
    opts = {
      alpha_show = "auto",
      win_opts = {
        border = "single",
      },
    },
  },
}
