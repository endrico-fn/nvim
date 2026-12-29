local M = {}

local function get_root()
  return vim.fs.root(0, { ".git", "package.json", "Cargo.toml", "go.mod", "pyproject.toml" }) or vim.fn.getcwd()
end

--- Yank relative file path with current line number (`path/to/file#L42`).
function M.yank_relative_path_with_line()
  local path = vim.fn.expand("%:.") .. "#L" .. vim.fn.line(".")
  vim.fn.setreg("+", path)
  vim.notify("Yanked: " .. path, vim.log.levels.INFO)
end

--- Yank absolute file path with current line number (`/abs/path#L42`).
function M.yank_absolute_path_with_line()
  local path = vim.fn.expand("%:p") .. "#L" .. vim.fn.line(".")
  vim.fn.setreg("+", path)
  vim.notify("Yanked: " .. path, vim.log.levels.INFO)
end

--- Copy the current visual selection as a fenced Markdown code block
--- annotated with relative filename and starting line number.
function M.copy_as_codeblock()
  local filepath = vim.api.nvim_buf_get_name(0)
  if filepath == "" then
    vim.notify("Buffer has no file name", vim.log.levels.WARN)
    return
  end

  local vpos = vim.fn.getpos("v")[2]
  local cpos = vim.fn.line(".")
  local start_line = math.min(vpos, cpos)
  local end_line = math.max(vpos, cpos)
  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

  local root = get_root()
  local relative = filepath:sub(1, #root) == root and filepath:sub(#root + 2) or vim.fn.expand("%:.")
  local ft_to_lang = {
    typescriptreact = "tsx",
    javascriptreact = "jsx",
    typescript = "ts",
    javascript = "js",
  }
  local lang = ft_to_lang[vim.bo.filetype] or vim.bo.filetype

  local out = { "```" .. lang .. ' filename="' .. relative .. '" line=' .. start_line }
  vim.list_extend(out, lines)
  table.insert(out, "```")

  vim.fn.setreg("+", table.concat(out, "\n"))
  vim.notify("Copied " .. #lines .. " lines as codeblock", vim.log.levels.INFO)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
end

--- Delete all listed buffers not currently displayed in any window (skips modified buffers).
function M.delete_hidden_buffers()
  local visible = {}
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    visible[vim.api.nvim_win_get_buf(win)] = true
  end

  local deleted, skipped = 0, 0
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted and not visible[buf] then
      if vim.bo[buf].modified then
        skipped = skipped + 1
      else
        vim.api.nvim_buf_delete(buf, {})
        deleted = deleted + 1
      end
    end
  end

  local msg = "Deleted " .. deleted .. " hidden buffer" .. (deleted == 1 and "" or "s")
  if skipped > 0 then
    msg = msg .. " (" .. skipped .. " skipped, unsaved changes)"
  end
  vim.notify(msg, vim.log.levels.INFO)
end

return M
