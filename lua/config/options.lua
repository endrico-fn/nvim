local opt = vim.opt

-- UI & Neovim 0.12+/0.13 sharp single border
vim.o.winborder = "single"
vim.o.pumborder = "single"
opt.signcolumn = "yes"
opt.cursorline = true
opt.laststatus = 3
opt.showmode = false
opt.pumheight = 12
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen"
opt.scrolloff = 8
opt.scrolloffpad = 1
opt.sidescrolloff = 8
opt.smoothscroll = true
opt.switchbuf = "useopen,uselast"
opt.jumpoptions = "stack,view"
opt.diffopt:append("algorithm:histogram")
opt.mouse = "a"
opt.confirm = true
opt.fillchars = {
  foldopen = "",
  foldclose = "",
  fold = " ",
  foldsep = " ",
  diff = "╱",
  eob = " ",
  horiz = "─",
  horizup = "┴",
  horizdown = "┬",
  vert = "│",
  vertleft = "┤",
  vertright = "├",
  verthoriz = "┼",
}

-- Editing & indentation (treesitter/LSP indentexpr handles indentation per buffer)
opt.number = true
opt.relativenumber = true
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftround = true
opt.wrap = false
opt.linebreak = true
opt.breakindent = true
opt.undofile = true
opt.undolevels = 10000
opt.swapfile = false
opt.updatetime = 200
opt.timeoutlen = 300
opt.clipboard = vim.env.SSH_TTY and "" or "unnamedplus"
opt.virtualedit = "block"
opt.exrc = true
opt.shortmess:append({ W = true, I = true, c = true, C = true, u = true })

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.grepprg = "rg --vimgrep"

-- Folding (treesitter or LSP foldexpr is enabled per buffer)
opt.foldlevel = 99
opt.foldlevelstart = 99
vim.o.foldtext = "v:lua.require'utils.fold'.foldtext()"

-- Completion
opt.completeopt = { "menu", "menuone", "noselect", "popup" }

-- Custom filetypes (safe dotenv + docker-compose detection)
vim.filetype.add({
  filename = {
    [".env"] = "dotenv",
    ["compose.yml"] = "yaml.docker-compose",
    ["compose.yaml"] = "yaml.docker-compose",
    ["docker-compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
  },
  pattern = {
    ["%.env%.[%w_.-]+"] = "dotenv",
    ["docker%-compose%.[%w_.-]+%.ya?ml"] = "yaml.docker-compose",
    ["compose%.[%w_.-]+%.ya?ml"] = "yaml.docker-compose",
  },
})

-- Diagnostics (sharp single border inherited from winborder + nerd font signs)
vim.diagnostic.config({
  severity_sort = true,
  virtual_text = {
    spacing = 2,
    source = "if_many",
    prefix = "●",
  },
  float = {
    source = "if_many",
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.HINT] = " ",
      [vim.diagnostic.severity.INFO] = " ",
    },
  },
})

-- Disable unused providers for faster startup
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
