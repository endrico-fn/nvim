return {
  {
    "nvim-neotest/neotest",
    lazy = true,
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "antoinemadec/FixCursorHold.nvim",
      "nvim-treesitter/nvim-treesitter",
      "nvim-neotest/neotest-python",
      "marilari88/neotest-vitest",
      { "fredrikaverpil/neotest-golang", version = "*" },
    },
    keys = {
      {
        "<leader>tt",
        function()
          require("neotest").run.run()
        end,
        desc = "Run nearest",
      },
      {
        "<leader>tf",
        function()
          require("neotest").run.run(vim.fn.expand("%"))
        end,
        desc = "Run file",
      },
      {
        "<leader>ta",
        function()
          require("neotest").run.run(vim.uv.cwd())
        end,
        desc = "Run suite",
      },
      {
        "<leader>ts",
        function()
          require("neotest").summary.toggle()
        end,
        desc = "Toggle summary",
      },
      {
        "<leader>to",
        function()
          require("neotest").output.open({ enter = true, auto_close = true })
        end,
        desc = "Show output",
      },
      {
        "<leader>tO",
        function()
          require("neotest").output_panel.toggle()
        end,
        desc = "Toggle output panel",
      },
      {
        "<leader>tS",
        function()
          require("neotest").run.stop()
        end,
        desc = "Stop",
      },
      {
        "<leader>td",
        function()
          require("neotest").run.run({ strategy = "dap" })
        end,
        desc = "Debug nearest",
      },
    },
    config = function()
      local adapters = {
        require("neotest-python")({
          dap = { justMyCode = false },
        }),
        require("neotest-vitest"),
        require("neotest-golang")({
          dap_mode = "dap-go",
        }),
      }

      -- Use rustaceanvim's built-in neotest adapter instead of neotest-rust.
      local ok, rust_adapter = pcall(require, "rustaceanvim.neotest")
      if ok then
        table.insert(adapters, rust_adapter)
      end

      require("neotest").setup({
        adapters = adapters,
        floating = {
          border = "single",
        },
        output = {
          open_on_run = false,
        },
      })
    end,
  },
}
