local M = {}

--- Syntax-highlighted foldtext showing the opening line and folded line count.
---@return (string|string[])[]
function M.foldtext()
  local lnum = vim.v.foldstart
  local line_count = vim.v.foldend - lnum + 1
  local ok, result = pcall(vim.treesitter.foldtext)
  local chunks = {}

  if ok and type(result) == "table" and #result > 0 then
    vim.list_extend(chunks, result)
  else
    local text = vim.fn.getline(lnum):gsub("\t", string.rep(" ", vim.bo.tabstop))
    table.insert(chunks, { text, "Folded" })
  end

  table.insert(chunks, { ("  󰁂 %d lines"):format(line_count), "Comment" })
  return chunks
end

--- Preview a closed fold in a single-bordered floating window, or fall back to LSP hover.
function M.peek_fold()
  local lnum = vim.fn.line(".")
  local fold_start = vim.fn.foldclosed(lnum)
  if fold_start == -1 then
    vim.lsp.buf.hover()
    return
  end

  local fold_end = vim.fn.foldclosedend(lnum)
  local lines = vim.api.nvim_buf_get_lines(0, fold_start - 1, fold_end, false)
  local max_height = math.max(1, math.floor(vim.o.lines * 0.6))
  local max_width = math.max(40, math.floor(vim.o.columns * 0.8))

  local width = 20
  for _, line in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(line))
  end
  width = math.min(width + 2, max_width)
  local height = math.min(#lines, max_height)

  local ft = vim.bo.filetype
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].modifiable = false
  if ft ~= "" then
    vim.bo[buf].filetype = ft
  end

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "cursor",
    row = 1,
    col = 0,
    width = width,
    height = height,
    style = "minimal",
    border = "single",
    title = (" Lines %d-%d "):format(fold_start, fold_end),
    title_pos = "left",
  })
  vim.wo[win].wrap = false
  vim.wo[win].cursorline = false

  local function close()
    if vim.api.nvim_win_is_valid(win) then
      pcall(vim.api.nvim_win_close, win, true)
    end
  end

  vim.keymap.set("n", "q", close, { buffer = buf, silent = true, desc = "Close fold preview" })
  vim.keymap.set("n", "<Esc>", close, { buffer = buf, silent = true, desc = "Close fold preview" })
end

return M
