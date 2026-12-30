return {
  {
    "catgoose/nvim-colorizer.lua",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      options = {
        parsers = {
          css = true,
          names = { enable = false },
          tailwind = {
            enable = true,
            lsp = {
              enable = false,
              disable_document_color = false,
            },
          },
        },
        display = {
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
      win_opts = {
        border = "single",
      },
    },
  },
}
