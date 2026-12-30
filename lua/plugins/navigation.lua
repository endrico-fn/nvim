return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      win = {
        border = "single",
      },
      spec = {
        { "<leader>b", group = "Buffer", icon = "󰓩 " },
        { "<leader>c", group = "Code", icon = " ", mode = { "n", "x" } },
        { "<leader>d", group = "Debug", icon = " ", mode = { "n", "x" } },
        { "<leader>D", group = "Database", icon = " " },
        { "<leader>f", group = "Find / Files", icon = " " },
        { "<leader>g", group = "Git / GitHub", icon = "󰊢 ", mode = { "n", "x" } },
        { "<leader>gh", group = "Hunks", icon = " ", mode = { "n", "x" } },
        { "<leader>h", group = "Harpoon", icon = "󰛢 " },
        { "<leader>o", group = "Tasks", icon = " " },
        { "<leader>q", group = "Session / Quit", icon = " " },
        { "<leader>R", group = "HTTP / REST", icon = "󰖟 " },
        { "<leader>s", group = "Search", icon = "󰍉 ", mode = { "n", "x" } },
        { "<leader>t", group = "Test", icon = "󰙨 " },
        { "<leader>u", group = "UI / Toggles", icon = " " },
        { "<leader>w", group = "Window / Terminal", icon = " " },
        { "<leader>x", group = "Diagnostics / Lists", icon = " " },
        { "<leader>y", group = "Yank", icon = "󰆏 ", mode = { "n", "x" } },
        { "<leader>1", hidden = true },
        { "<leader>2", hidden = true },
        { "<leader>3", hidden = true },
        { "<leader>4", hidden = true },
        { "<leader>5", hidden = true },
        { "g", group = "Goto", mode = { "n", "x" } },
        { "gr", group = "LSP", mode = { "n", "x" } },
        { "gs", group = "Surround", mode = { "n", "x" } },
        { "z", group = "Fold / Cursor", mode = { "n", "x" } },
        { "[", group = "Prev", mode = { "n", "x", "o" } },
        { "]", group = "Next", mode = { "n", "x", "o" } },
      },
    },
  },

  {
    "smart-splits-nvim/smart-splits.nvim",
    lazy = false,
    dependencies = {
      {
        "smart-splits-nvim/backend-kitty",
        main = "smart-splits-backend-kitty",
        cond = vim.env.KITTY_WINDOW_ID ~= nil,
        opts = {},
      },
    },
    opts = function()
      return {
        mux = vim.env.KITTY_WINDOW_ID and { backend = "smart-splits-backend-kitty" } or nil,
      }
    end,
    keys = {
      {
        "<C-h>",
        function()
          require("smart-splits").move_cursor_left()
        end,
        mode = { "n", "t" },
        desc = "Go to left window",
      },
      {
        "<C-j>",
        function()
          require("smart-splits").move_cursor_down()
        end,
        mode = { "n", "t" },
        desc = "Go to lower window",
      },
      {
        "<C-k>",
        function()
          require("smart-splits").move_cursor_up()
        end,
        mode = { "n", "t" },
        desc = "Go to upper window",
      },
      {
        "<C-l>",
        function()
          require("smart-splits").move_cursor_right()
        end,
        mode = { "n", "t" },
        desc = "Go to right window",
      },
      {
        "<C-Left>",
        function()
          require("smart-splits").resize_left()
        end,
        desc = "Resize window left",
      },
      {
        "<C-Down>",
        function()
          require("smart-splits").resize_down()
        end,
        desc = "Resize window down",
      },
      {
        "<C-Up>",
        function()
          require("smart-splits").resize_up()
        end,
        desc = "Resize window up",
      },
      {
        "<C-Right>",
        function()
          require("smart-splits").resize_right()
        end,
        desc = "Resize window right",
      },
    },
  },

  {
    "folke/flash.nvim",
    ---@type Flash.Config
    opts = {},
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash jump",
      },
      {
        "S",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash treesitter",
      },
      {
        "r",
        mode = "o",
        function()
          require("flash").remote()
        end,
        desc = "Remote flash",
      },
      {
        "R",
        mode = { "o", "x" },
        function()
          require("flash").treesitter_search()
        end,
        desc = "Treesitter search",
      },
      {
        "<C-s>",
        mode = { "c" },
        function()
          require("flash").toggle()
        end,
        desc = "Toggle flash search",
      },
    },
  },

  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      settings = {
        save_on_toggle = true,
      },
    },
    keys = {
      {
        "<leader>ha",
        function()
          require("harpoon"):list():add()
        end,
        desc = "Add file",
      },
      {
        "<leader>hh",
        function()
          local harpoon = require("harpoon")
          harpoon.ui:toggle_quick_menu(harpoon:list(), { border = "single" })
        end,
        desc = "Quick menu",
      },
      {
        "<leader>1",
        function()
          require("harpoon"):list():select(1)
        end,
        desc = "Harpoon file 1",
      },
      {
        "<leader>2",
        function()
          require("harpoon"):list():select(2)
        end,
        desc = "Harpoon file 2",
      },
      {
        "<leader>3",
        function()
          require("harpoon"):list():select(3)
        end,
        desc = "Harpoon file 3",
      },
      {
        "<leader>4",
        function()
          require("harpoon"):list():select(4)
        end,
        desc = "Harpoon file 4",
      },
      {
        "<leader>5",
        function()
          require("harpoon"):list():select(5)
        end,
        desc = "Harpoon file 5",
      },
    },
  },

  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    opts = {
      headerMaxWidth = 80,
    },
    keys = {
      {
        "<leader>sr",
        function()
          local grug = require("grug-far")
          local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
          local opts = {
            transient = true,
            prefills = {
              filesFilter = ext and ext ~= "" and ("*." .. ext) or nil,
            },
          }
          local mode = vim.fn.mode()
          if mode == "v" or mode == "V" or mode == "\22" then
            grug.with_visual_selection(opts)
          else
            grug.open(opts)
          end
        end,
        mode = { "n", "x" },
        desc = "Search and replace (grug-far)",
      },
    },
  },

  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {
      focus = true,
      win = {
        border = "single",
      },
    },
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (workspace)" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Diagnostics (buffer)" },
      { "<leader>xs", "<cmd>Trouble symbols toggle<cr>", desc = "Document symbols" },
      { "<leader>xl", "<cmd>Trouble lsp toggle<cr>", desc = "LSP defs/refs" },
      { "<leader>xL", "<cmd>Trouble loclist toggle<cr>", desc = "Location list" },
      { "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix list" },
    },
  },

  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      {
        "]t",
        function()
          require("todo-comments").jump_next()
        end,
        desc = "Next todo comment",
      },
      {
        "[t",
        function()
          require("todo-comments").jump_prev()
        end,
        desc = "Prev todo comment",
      },
      { "<leader>xt", "<cmd>Trouble todo toggle<cr>", desc = "Todo list" },
      {
        "<leader>st",
        function()
          Snacks.picker.todo_comments()
        end,
        desc = "Todo comments",
      },
    },
  },
}
