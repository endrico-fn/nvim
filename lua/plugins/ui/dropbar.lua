return {
  {
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPost", "BufNewFile" },
    keys = {
      {
        "<leader>wb",
        function()
          require("dropbar.api").pick()
        end,
        desc = "Pick breadcrumb",
      },
    },
    opts = function()
      local default_enable = require("dropbar.configs").opts.bar.enable
      return {
        bar = {
          enable = function(buf, win, info)
            if vim.bo[buf].buftype == "terminal" then
              return false
            end
            return default_enable(buf, win, info)
          end,
        },
      }
    end,
  },
}
