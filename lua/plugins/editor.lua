return {
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
    keys = {
      {
        "<leader>qs",
        function()
          require("persistence").load()
        end,
        desc = "Restore session",
      },
      {
        "<leader>qS",
        function()
          require("persistence").select()
        end,
        desc = "Select session",
      },
      {
        "<leader>ql",
        function()
          require("persistence").load({ last = true })
        end,
        desc = "Restore last session",
      },
      {
        "<leader>qd",
        function()
          require("persistence").stop()
        end,
        desc = "Don't save current session",
      },
    },
  },

  {
    "nvim-mini/mini.pairs",
    event = "InsertEnter",
    opts = {},
  },

  {
    "nmac427/guess-indent.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      override_editorconfig = false,
    },
  },

  {
    "nvim-mini/mini.ai",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-treesitter/nvim-treesitter-textobjects" },
    opts = function()
      local ai = require("mini.ai")
      return {
        n_lines = 500,
        mappings = {
          around_next = "aN",
          inside_next = "iN",
          around_last = "aL",
          inside_last = "iL",
        },
        custom_textobjects = {
          f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
          c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
          a = ai.gen_spec.treesitter({ a = "@parameter.outer", i = "@parameter.inner" }),
          o = ai.gen_spec.treesitter({
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
          }),
        },
      }
    end,
  },

  {
    "nvim-mini/mini.surround",
    event = "VeryLazy",
    opts = {
      -- Use `gs` prefix so there is zero conflict with flash.nvim (`s`/`S`).
      mappings = {
        add = "gsa",
        delete = "gsd",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        replace = "gsr",
        update_n_lines = "gsn",
      },
    },
  },

  {
    "folke/ts-comments.nvim",
    event = "VeryLazy",
    opts = {},
  },

  {
    "Wansmer/treesj",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    keys = {
      {
        "<leader>m",
        function()
          require("treesj").toggle()
        end,
        desc = "Toggle split/join block",
      },
      {
        "<leader>M",
        function()
          require("treesj").toggle({ split = { recursive = true } })
        end,
        desc = "Toggle split/join (recursive)",
      },
    },
    opts = {
      use_default_keymaps = false,
      max_join_length = 150,
    },
  },

  {
    "monaqa/dial.nvim",
    keys = {
      {
        "<C-a>",
        function()
          return require("dial.map").manipulate("increment", "normal")
        end,
        desc = "Increment",
      },
      {
        "<C-x>",
        function()
          return require("dial.map").manipulate("decrement", "normal")
        end,
        desc = "Decrement",
      },
      {
        "<C-a>",
        function()
          return require("dial.map").manipulate("increment", "visual")
        end,
        mode = "x",
        desc = "Increment",
      },
      {
        "<C-x>",
        function()
          return require("dial.map").manipulate("decrement", "visual")
        end,
        mode = "x",
        desc = "Decrement",
      },
      {
        "g<C-a>",
        function()
          return require("dial.map").manipulate("increment", "gvisual")
        end,
        mode = "x",
        desc = "Increment (sequence)",
      },
      {
        "g<C-x>",
        function()
          return require("dial.map").manipulate("decrement", "gvisual")
        end,
        mode = "x",
        desc = "Decrement (sequence)",
      },
    },
    config = function()
      local augend = require("dial.augend")
      require("dial.config").augends:register_group({
        default = {
          augend.integer.alias.decimal,
          augend.integer.alias.hex,
          augend.date.alias["%Y/%m/%d"],
          augend.date.alias["%Y-%m-%d"],
          augend.semver.alias.semver,
          augend.constant.alias.bool,
          augend.constant.alias.Bool,
          augend.constant.new({ elements = { "&&", "||" }, word = false, cyclic = true }),
          augend.constant.new({ elements = { "let", "const" }, word = true, cyclic = true }),
          augend.constant.new({ elements = { "===", "!==" }, word = false, cyclic = true }),
          augend.constant.new({ elements = { "==", "!=" }, word = false, cyclic = true }),
          augend.constant.new({ elements = { "public", "private" }, word = true, cyclic = true }),
          augend.constant.new({ elements = { "TODO", "DONE" }, word = true, cyclic = true }),
        },
      })
    end,
  },

  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-mini/mini.icons",
    },
    opts = {},
  },
}
