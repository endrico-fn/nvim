local function augroup(name)
  return vim.api.nvim_create_augroup("nvim_cfg_" .. name, { clear = true })
end

-- Highlight yanked / put text (Neovim 0.13 API)
vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
  group = augroup("highlight_op"),
  callback = function()
    vim.hl.hl_op({ timeout = 150 })
  end,
})

-- Auto-equalize splits when terminal window resizes
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup("resize_splits"),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- Reload buffers changed externally when regaining focus or leaving terminal
local checktime_group = augroup("checktime")
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = checktime_group,
  callback = function()
    if vim.bo.buftype ~= "nofile" then
      vim.cmd.checktime()
    end
  end,
})
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = checktime_group,
  callback = function()
    vim.notify("File changed on disk. Buffer reloaded.", vim.log.levels.INFO, { title = "Reload" })
  end,
})

-- Highlight cursorline only in the active normal (non-floating) split
local cursorline_group = augroup("cursorline")
local function is_normal_split(buf)
  return vim.bo[buf].buftype == "" and vim.api.nvim_win_get_config(0).relative == ""
end
vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter" }, {
  group = cursorline_group,
  callback = function(event)
    if is_normal_split(event.buf) then
      vim.wo.cursorline = true
    end
  end,
})
vim.api.nvim_create_autocmd("WinLeave", {
  group = cursorline_group,
  callback = function(event)
    if is_normal_split(event.buf) then
      vim.wo.cursorline = false
    end
  end,
})

-- Restore last cursor position when reopening a buffer
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("last_loc"),
  callback = function(event)
    local exclude = { "gitcommit", "gitrebase" }
    local buf = event.buf
    if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].last_loc_done then
      return
    end
    vim.b[buf].last_loc_done = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close utility windows with <q>
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = {
    "checkhealth",
    "dap-float",
    "help",
    "man",
    "qf",
    "startuptime",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(event.buf) then
        return
      end
      vim.keymap.set("n", "q", function()
        pcall(vim.api.nvim_win_close, 0, false)
        pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
      end, { buffer = event.buf, silent = true, desc = "Quit buffer" })
    end)
  end,
})

-- Wrap and spellcheck for prose filetypes
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("wrap_spell"),
  pattern = { "gitcommit", "markdown", "text" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Idiomatic Go indentation (tabs, width 4)
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("go_indent"),
  pattern = "go",
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
  end,
})

-- Auto-create parent directories on save
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup("auto_create_dir"),
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- Buffer-local cwd to nearest sub-package root (Neovim 0.13 :bcd, ideal for monorepos)
vim.api.nvim_create_user_command("BcdRoot", function()
  local root = vim.fs.root(0, {
    { "Cargo.toml", "package.json", "pyproject.toml", "go.mod" },
    { ".git" },
  })
  if not root then
    vim.notify("No package or project root found for current buffer", vim.log.levels.WARN, { title = "BcdRoot" })
    return
  end
  vim.cmd({ cmd = "bcd", args = { root } })
  vim.notify("Buffer cwd: " .. vim.fn.fnamemodify(root, ":~"), vim.log.levels.INFO, { title = "BcdRoot" })
end, { desc = "Set buffer-local cwd to nearest package root" })

-- Native LspAttach configuration (Neovim 0.11+ / 0.12+ / 0.13)
vim.api.nvim_create_autocmd("LspAttach", {
  group = augroup("lsp_attach"),
  callback = function(event)
    local bufnr = event.buf
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then
      return
    end

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
    end

    -- Navigation (use Snacks picker when available, fallback to builtin)
    local has_snacks = pcall(require, "snacks")
    map("n", "gd", function()
      if has_snacks then
        Snacks.picker.lsp_definitions()
      else
        vim.lsp.buf.definition()
      end
    end, "Goto definition")
    map("n", "gD", vim.lsp.buf.declaration, "Goto declaration")
    -- Override built-in `grr` (not `gr`) so `grn`/`gra`/`gri`/`grt`/`grx` have 0ms delay.
    map("n", "grr", function()
      if has_snacks then
        Snacks.picker.lsp_references()
      else
        vim.lsp.buf.references()
      end
    end, "References")
    map("n", "gI", function()
      if has_snacks then
        Snacks.picker.lsp_implementations()
      else
        vim.lsp.buf.implementation()
      end
    end, "Goto implementation")
    map("n", "gy", function()
      if has_snacks then
        Snacks.picker.lsp_type_definitions()
      else
        vim.lsp.buf.type_definition()
      end
    end, "Goto type definition")

    -- Actions (skip overriding K/ca in rust buffers where rustaceanvim sets richer handlers)
    if vim.bo[bufnr].filetype ~= "rust" then
      if client:supports_method("textDocument/hover") then
        map("n", "K", vim.lsp.buf.hover, "Hover docs")
      end
      map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
    end
    map("n", "gK", vim.lsp.buf.signature_help, "Signature help")

    local has_lazy_cfg, lazy_cfg = pcall(require, "lazy.core.config")
    local has_inc_rename = has_lazy_cfg and lazy_cfg.plugins["inc-rename.nvim"] ~= nil
    if has_inc_rename then
      vim.keymap.set("n", "<leader>cr", function()
        return ":IncRename " .. vim.fn.expand("<cword>")
      end, { buffer = bufnr, expr = true, desc = "Rename symbol (live)" })
    else
      map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
    end

    if client.name == "clangd" then
      map("n", "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", "Switch header/source")
    end

    -- Skip expensive live decorations on large/generated buffers (still manually toggleable via <leader>uh)
    local bufname = vim.api.nvim_buf_get_name(bufnr)
    local stat = bufname ~= "" and vim.uv.fs_stat(bufname) or nil
    local is_large = vim.api.nvim_buf_line_count(bufnr) > 5000 or (stat and stat.size > 512 * 1024) or false

    -- Enable inlay hints automatically when supported
    if not is_large and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
    end

    -- Enable LSP CodeLens when supported (run with native `grx`)
    if not is_large and client:supports_method("textDocument/codeLens") then
      pcall(vim.lsp.codelens.enable, true, { bufnr = bufnr })
    end

    -- Fallback to native LSP folding when Treesitter is inactive (keeps utils.fold.foldtext)
    if not vim.treesitter.highlighter.active[bufnr] and client:supports_method("textDocument/foldingRange") then
      vim.api.nvim_buf_call(bufnr, function()
        vim.wo[0][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
        vim.wo[0][0].foldmethod = "expr"
      end)
    end
  end,
})
