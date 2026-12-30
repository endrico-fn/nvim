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

--- Jump to an existing window/tab showing the selected buffer, or open it here.
---@param picker snacks.Picker
---@param item snacks.picker.Item|nil
function M.smart_buffer_jump(picker, item)
  picker:close()
  if not item then
    return
  end
  vim.schedule(function()
    for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
        if vim.api.nvim_win_get_buf(win) == item.buf then
          vim.api.nvim_set_current_tabpage(tab)
          vim.api.nvim_set_current_win(win)
          return
        end
      end
    end
    vim.api.nvim_set_current_buf(item.buf)
  end)
end

--- Toggle Snacks explorer in either "float" (default + preview) or "sidebar" mode.
---@param mode "float"|"sidebar"
function M.toggle_explorer(mode)
  local want_float = mode == "float"
  local existing = Snacks.picker.get({ source = "explorer" })
  local was_same = false
  for _, p in ipairs(existing) do
    local is_float = p.opts and p.opts.auto_close == true
    if is_float == want_float then
      was_same = true
    end
    p:close()
  end
  if not was_same then
    if want_float then
      Snacks.explorer({
        auto_close = true,
        jump = { close = true },
        layout = {
          preset = "default",
          preview = true,
        },
      })
    else
      Snacks.explorer({
        auto_close = false,
        jump = { close = false },
        layout = {
          preset = "sidebar",
          preview = false,
        },
      })
    end
  end
end

--- Open the highlighted explorer item on its Git remote in the default browser.
---@param _ snacks.Picker
---@param item snacks.picker.Item|nil
function M.explorer_gitbrowse(_, item)
  if not item or not item.file then
    return
  end
  local path = vim.fs.normalize(item.file)
  local is_dir = (vim.uv.fs_stat(path) or {}).type == "directory"
  local cwd = is_dir and path or vim.fn.fnamemodify(path, ":h")
  local root = Snacks.git.get_root(cwd)
  if not root then
    Snacks.notify.warn("Not inside a Git repository", { title = "Git Browse" })
    return
  end
  local rel = path:sub(#root + 2)
  local branch = vim.trim(vim.fn.system({ "git", "-C", root, "rev-parse", "--abbrev-ref", "HEAD" }))
  local remote_raw = vim.trim(vim.fn.system({ "git", "-C", root, "remote", "get-url", "origin" }))
  if vim.v.shell_error ~= 0 or remote_raw == "" then
    local remotes = vim.split(vim.trim(vim.fn.system({ "git", "-C", root, "remote" })), "\n", { trimempty = true })
    if remotes[1] then
      remote_raw = vim.trim(vim.fn.system({ "git", "-C", root, "remote", "get-url", remotes[1] }))
    end
  end
  if remote_raw == "" then
    Snacks.notify.error("No git remote found", { title = "Git Browse" })
    return
  end
  local repo = Snacks.gitbrowse.get_repo(remote_raw)
  local url = rel == "" and (repo .. "/tree/" .. branch)
    or is_dir and (repo .. "/tree/" .. branch .. "/" .. rel)
    or (repo .. "/blob/" .. branch .. "/" .. rel)
  Snacks.notify(("Opening %s"):format(url), { title = "Git Browse" })
  vim.ui.open(url)
end

return M
