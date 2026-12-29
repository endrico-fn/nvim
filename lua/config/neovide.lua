-- Neovide GUI settings (ref: https://neovide.dev/configuration.html)
-- Font & layout matching Kitty (JetBrainsMono Nerd Font Mono, size 9.0, padding 6)
vim.o.guifont = "JetBrainsMono Nerd Font Mono:h9"
vim.opt.linespace = 0 -- Avoid vertical gaps in box-drawing split lines & single borders

vim.g.neovide_scale_factor = 1.0
vim.g.neovide_padding_top = 6
vim.g.neovide_padding_bottom = 6
vim.g.neovide_padding_right = 6
vim.g.neovide_padding_left = 6
vim.g.neovide_fill_bottom_background = false -- Neovide 0.17.2+: keep statusline bg within grid
vim.g.neovide_theme = "dark" -- Dark CSD titlebar on Wayland
vim.g.neovide_remember_window_size = true

-- Flat, sharp floating windows matching cryptnight-neutral single borders
vim.g.neovide_floating_shadow = false
vim.g.neovide_floating_corner_radius = 0.0
vim.g.neovide_floating_blur_amount_x = 0.0
vim.g.neovide_floating_blur_amount_y = 0.0

-- Animations, UX & progress bar
vim.g.neovide_position_animation_length = 0.12
vim.g.neovide_scroll_animation_length = 0.15
vim.g.neovide_scroll_animation_far_lines = 1
vim.g.neovide_hide_mouse_when_typing = true
vim.g.neovide_progress_bar_enabled = true
vim.g.neovide_progress_bar_height = 3.0

-- Cursor animation & wireframe VFX
vim.g.neovide_cursor_animation_length = 0.08
vim.g.neovide_cursor_short_animation_length = 0.04
vim.g.neovide_cursor_trail_size = 0.8
vim.g.neovide_cursor_animate_in_insert_mode = false
vim.g.neovide_cursor_animate_command_line = false
vim.g.neovide_cursor_vfx_mode = "wireframe"
vim.g.neovide_cursor_vfx_opacity = 200.0
vim.g.neovide_cursor_vfx_particle_highlight_lifetime = 0.25

local map = vim.keymap.set

local function change_scale_factor(delta)
  vim.g.neovide_scale_factor = math.max(0.5, (vim.g.neovide_scale_factor or 1.0) + delta)
end

-- Zoom & fullscreen
map("n", "<C-=>", function()
  change_scale_factor(0.1)
end, { desc = "Neovide zoom in" })
map("n", "<C-+>", function()
  change_scale_factor(0.1)
end, { desc = "Neovide zoom in" })
map("n", "<C-->", function()
  change_scale_factor(-0.1)
end, { desc = "Neovide zoom out" })
map("n", "<C-0>", function()
  vim.g.neovide_scale_factor = 1.0
end, { desc = "Neovide reset zoom" })
map("n", "<F11>", function()
  vim.g.neovide_fullscreen = not vim.g.neovide_fullscreen
end, { desc = "Neovide toggle fullscreen" })

-- Standard GUI clipboard shortcuts
map("x", "<C-S-c>", '"+y', { desc = "Copy to clipboard" })
map("n", "<C-S-v>", '"+p', { desc = "Paste from clipboard" })
map("i", "<C-S-v>", "<C-r>+", { desc = "Paste from clipboard" })
map("c", "<C-S-v>", "<C-r>+", { desc = "Paste from clipboard" })
map("t", "<C-S-v>", '<C-\\><C-n>"+pi', { desc = "Paste from clipboard" })
