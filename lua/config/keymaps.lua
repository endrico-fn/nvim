local map = vim.keymap.set

-- Better up/down movement on wrapped lines
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })

-- Clear search highlights (and native Neovim 0.13 multicursors in Normal mode)
map("i", "<Esc>", "<cmd>noh<cr><esc>", { desc = "Escape and clear hlsearch" })
map("n", "<Esc>", function()
  local ns = vim.api.nvim_create_namespace("nvim.multicursor")
  vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
  vim.cmd("noh")
end, { desc = "Clear search and multicursors" })

-- Better window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Resize windows with Ctrl+Arrow
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

-- Window splits & management
map("n", "<leader>ww", "<C-W>w", { desc = "Cycle window" })
map("n", "<leader>wd", "<C-W>c", { desc = "Close window" })
map("n", "<leader>ws", "<C-W>s", { desc = "Split below" })
map("n", "<leader>wv", "<C-W>v", { desc = "Split right" })
map("n", "<leader>w=", "<C-W>=", { desc = "Equalize windows" })
map("n", "<leader>-", "<C-W>s", { desc = "Split below" })
map("n", "<leader>|", "<C-W>v", { desc = "Split right" })

-- Buffer navigation & cleanup ([b/]b and [q/]q are native since Neovim 0.11)
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Alternate buffer" })
map("n", "<leader>bh", function()
  require("utils.editor").delete_hidden_buffers()
end, { desc = "Delete hidden buffers" })
map("n", "zK", function()
  require("utils.fold").peek_fold()
end, { desc = "Peek fold or hover" })

-- Yank helpers (path / Markdown codeblock)
map("n", "<leader>yf", function()
  require("utils.editor").yank_relative_path_with_line()
end, { desc = "Relative path with line" })
map("n", "<leader>yp", function()
  require("utils.editor").yank_absolute_path_with_line()
end, { desc = "Absolute path with line" })
map("x", "<leader>yc", function()
  require("utils.editor").copy_as_codeblock()
end, { desc = "Selection as Markdown codeblock" })

-- Better indenting (Visual-only so Select/snippet mode is untouched)
map("x", "<", "<gv", { desc = "Indent left" })
map("x", ">", ">gv", { desc = "Indent right" })

-- Move lines up/down (Visual-only so Select/snippet mode is untouched)
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move line up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
map("x", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move selection down" })
map("x", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move selection up" })

-- Save, new file, quit, Lazy
map({ "i", "x", "n" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save file" })
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New file" })
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit all" })
map("n", "<leader>l", "<cmd>Lazy<cr>", { desc = "Lazy plugin manager" })

-- Diagnostics, LSP health & native UI toggles
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>cL", "<cmd>checkhealth vim.lsp<cr>", { desc = "LSP health" })
map("n", "<leader>uu", function()
  pcall(vim.cmd.packadd, "nvim.undotree")
  vim.cmd.Undotree()
end, { desc = "Toggle native Undotree" })
map("n", "<leader>uD", function()
  local cur = vim.diagnostic.config().virtual_lines
  local enable = not cur
  vim.diagnostic.config({
    virtual_lines = enable and { current_line = true } or false,
    virtual_text = enable and false or { spacing = 2, source = "if_many", prefix = "●" },
  })
end, { desc = "Toggle diagnostic virtual lines" })

-- Keep cursor centered on half-page jumps and search
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down centered" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up centered" })
map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next search result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev search result" })

-- Better terminal escape & window navigation
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
map("t", "<C-h>", "<C-\\><C-n><C-w>h", { desc = "Go to left window" })
map("t", "<C-j>", "<C-\\><C-n><C-w>j", { desc = "Go to lower window" })
map("t", "<C-k>", "<C-\\><C-n><C-w>k", { desc = "Go to upper window" })
map("t", "<C-l>", "<C-\\><C-n><C-w>l", { desc = "Go to right window" })
