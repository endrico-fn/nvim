return {
  {
    "mfussenegger/nvim-dap",
    lazy = true,
    dependencies = {
      {
        "igorlfs/nvim-dap-view",
        version = "1.*",
        opts = {
          auto_toggle = true,
          virtual_text = {
            enabled = true,
          },
          winbar = {
            sections = { "console", "watches", "scopes", "exceptions", "breakpoints", "threads", "repl" },
            default_section = "scopes",
            controls = {
              enabled = true,
              position = "right",
            },
          },
          windows = {
            size = 0.25,
          },
        },
      },
    },
    keys = {
      {
        "<leader>db",
        function()
          require("dap").toggle_breakpoint()
        end,
        desc = "Toggle breakpoint",
      },
      {
        "<leader>dB",
        function()
          require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
        end,
        desc = "Conditional breakpoint",
      },
      {
        "<leader>dc",
        function()
          require("dap").continue()
        end,
        desc = "Start or continue",
      },
      {
        "<leader>di",
        function()
          require("dap").step_into()
        end,
        desc = "Step into",
      },
      {
        "<leader>do",
        function()
          require("dap").step_over()
        end,
        desc = "Step over",
      },
      {
        "<leader>dO",
        function()
          require("dap").step_out()
        end,
        desc = "Step out",
      },
      {
        "<leader>dl",
        function()
          require("dap").run_last()
        end,
        desc = "Run last",
      },
      {
        "<leader>dt",
        function()
          require("dap").terminate()
        end,
        desc = "Terminate",
      },
      { "<leader>du", "<cmd>DapViewToggle<cr>", desc = "Toggle DAP view" },
      { "<leader>dw", "<cmd>DapViewWatch<cr>", desc = "Add watch" },
      {
        "<leader>de",
        function()
          require("dap.ui.widgets").hover(nil, { border = "single" })
        end,
        mode = { "n", "x" },
        desc = "Evaluate expression",
      },
    },
    config = function()
      local dap = require("dap")
      local signs = {
        DapBreakpoint = { text = "", texthl = "DiagnosticError" },
        DapBreakpointCondition = { text = "", texthl = "DiagnosticWarn" },
        DapBreakpointRejected = { text = "", texthl = "DiagnosticError" },
        DapLogPoint = { text = "󰰍", texthl = "DiagnosticInfo" },
        DapStopped = { text = "󰁕", texthl = "DiagnosticWarn", linehl = "Visual" },
      }
      for name, opts in pairs(signs) do
        vim.fn.sign_define(name, opts)
      end

      -- JS / TS / Node debugging via Mason's js-debug-adapter (pwa-node)
      local js_debug = vim.fn.stdpath("data") .. "/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js"
      dap.adapters["pwa-node"] = {
        type = "server",
        host = "127.0.0.1",
        port = "${port}",
        executable = {
          command = "node",
          args = { js_debug, "${port}", "127.0.0.1" },
        },
      }
      for _, lang in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
        dap.configurations[lang] = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Launch file",
            program = "${file}",
            cwd = "${workspaceFolder}",
          },
          {
            type = "pwa-node",
            request = "attach",
            name = "Attach to process",
            processId = function()
              return require("dap.utils").pick_process()
            end,
            cwd = "${workspaceFolder}",
          },
        }
      end

      -- C / C++ debugging via Mason's codelldb
      local codelldb = vim.fn.stdpath("data") .. "/mason/packages/codelldb/extension/adapter/codelldb"
      dap.adapters.codelldb = {
        type = "server",
        port = "${port}",
        executable = {
          command = codelldb,
          args = { "--port", "${port}" },
        },
      }
      local c_configs = {
        {
          name = "Launch executable",
          type = "codelldb",
          request = "launch",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
        {
          name = "Attach to process",
          type = "codelldb",
          request = "attach",
          pid = function()
            return require("dap.utils").pick_process()
          end,
          cwd = "${workspaceFolder}",
        },
      }
      dap.configurations.c = c_configs
      dap.configurations.cpp = c_configs
      dap.configurations.rust = dap.configurations.rust or {}
      table.insert(dap.configurations.rust, {
        name = "Attach to process (TUI/CLI)",
        type = "codelldb",
        request = "attach",
        pid = function()
          return require("dap.utils").pick_process()
        end,
        cwd = "${workspaceFolder}",
      })
    end,
  },

  {
    "mfussenegger/nvim-dap-python",
    ft = "python",
    dependencies = { "mfussenegger/nvim-dap" },
    config = function()
      local mason_debugpy = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
      local python_path = vim.fn.executable(mason_debugpy) == 1 and mason_debugpy or "python3"
      require("dap-python").setup(python_path)
    end,
  },

  {
    "leoluz/nvim-dap-go",
    ft = "go",
    dependencies = { "mfussenegger/nvim-dap" },
    opts = {},
  },
}
