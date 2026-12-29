# nvim

Konfigurasi Neovim **0.12+ / 0.13** yang modular dan santai buat dipakai ngoding harian — mulai dari backend, systems, sampai frontend fullstack.

Target bahasa & stack utama: **Rust / Tauri**, **Go**, **C / C++**, **Python**, **JS / TS / React / Svelte / Astro**, **Tailwind CSS**, **HTML / CSS**, **Bash**, **SQL**, **Docker**, **TOML / YAML / JSON**, dan **Markdown**.

## Struktur Folder

```text
.
├── init.lua                # Entry point
├── lsp/                    # Override native vim.lsp.config per server
├── colors/                 # Entry colorscheme cryptnight-neutral
├── stylua.toml             # Format config Lua
└── lua/
    ├── config/             # Options, keymaps, autocmds, bootstrap lazy.nvim
    ├── plugins/            # Spec plugin dipisah per kategori fungsi
    ├── theme/cryptnight/   # Tema kustom datar (border tajam, split #2a4140)
    ├── utils/              # Helper kecil (foldtext/peek, yank path, buffer)
    └── overseer/           # Task runner template (tauri, go, pytest, pnpm)
```

## Isi Utama

- **Plugin Manager:** `lazy.nvim` dengan `defaults.lazy = true` supaya startup tetap ringan.
- **UI & Navigasi:** `snacks.nvim` (dashboard, picker transparan, explorer float & sidebar, notifier, terminal, zen/zoom, git & GitHub), `lualine.nvim` tema datar, `dropbar.nvim`, `which-key.nvim`, `flash.nvim`, `harpoon` (`harpoon2`).
- **Syntax & Editing:** `nvim-treesitter` (`main` branch, auto-install on-demand saat buka file), `nvim-treesitter-textobjects`, `mini.ai` / `mini.pairs` / `mini.surround` (`gs*`), `treesj`, `dial.nvim`, `guess-indent.nvim`, `grug-far.nvim`.
- **Completion & Snippets:** `blink.cmp` (termasuk cmdline autocomplete & sumber SQL `dadbod`) + `friendly-snippets` + `lazydev.nvim`.
- **LSP, Format & Lint:** API native `vim.lsp.config`, `mason.nvim` + `mason-lspconfig` + `mason-tool-installer`, `conform.nvim` (`timeout_ms = 3000`), `nvim-lint`, `rustaceanvim` & `crates.nvim`, `render-markdown.nvim`.
- **Warna CSS & Tailwind:** hybrid `catgoose/nvim-colorizer.lua` (`@theme`, `#RRGGBBAA`, `rgba()`, `oklch()`, `var(--*)`, class standar Tailwind) + native `vim.lsp.document_color` (`tailwindcss-language-server`), tampil langsung di dalam teks warna, lengkap dengan color picker `ccc.nvim`.
- **Debug & Test:** `nvim-dap`, `nvim-dap-view`, `nvim-dap-python`, `nvim-dap-go`, `codelldb` / `js-debug-adapter`, dan `neotest`.
- **Git & GitHub:** `gitsigns.nvim`, `codediff.nvim`, `lazygit` & `snacks.gh` (PR, Issues, diff, CI runs, browse).
- **Tema:** `cryptnight-neutral` (minimalis, border `single` tajam, garis split `#2a4140` nyambung penuh).

## Kebutuhan Sistem

Pastikan tool dasar ini sudah ada di OS:

- `neovim` >= 0.12 (direkomendasikan 0.13+)
- `git`, `ripgrep`, `fd`
- `tree-sitter-cli` (untuk auto-install parser Treesitter)
- `lazygit` dan `gh` (opsional, buat Git & GitHub workflow; jalankan `gh auth login`)
- Nerd Font (supaya ikon tampil rapi)

## Cara Pakai

Backup konfigurasi lama kalau perlu, lalu clone ke `~/.config/nvim`:

```bash
git clone https://github.com/endrico-fn/nvim.git ~/.config/nvim
nvim
```

Saat pertama kali dibuka, `lazy.nvim` dan Mason akan otomatis memasang plugin serta LSP/formatter/linter yang dibutuhkan.

## Keymap Harian

| Keymap | Fungsi |
| :--- | :--- |
| `<leader><space>` | Smart find files |
| `<leader>/` | Live grep |
| `<leader>,` | Switch buffer (smart jump) |
| `<leader>e` / `<leader>E` | File explorer float (dengan preview) / sidebar |
| `G` *(di explorer)* | Buka file atau folder terpilih di GitHub |
| `<leader>-` / `<leader>ws` | Split horizontal (bawah) |
| `<leader>\|` / `<leader>wv` | Split vertikal (kanan) |
| `<leader>wm` | Zoom / unzoom window |
| `<leader>ca` / `<leader>cr` | Code action / rename symbol |
| `<leader>cf` / `<leader>cF` | Format buffer / toggle format on save |
| `<leader>cP` / `<leader>cT` | Color picker / convert format warna |
| `<leader>gg` | Buka LazyGit |
| `<leader>gi` / `<leader>gp` | GitHub Issues / Pull Requests |
| `<leader>gB` | Buka file/baris aktif di browser |
| `<leader>dc` / `<leader>du` | Debug start-continue / toggle DAP view |
| `<leader>tt` | Jalankan test (neotest) |
| `zK` | Peek fold (atau fallback hover LSP) |
| `s` / `S` | Flash jump / Flash treesitter |
| `<leader>h` + `1..5` | Harpoon menu & lompat cepat |

Tekan `<Space>` dan diam sebentar kapan saja untuk lihat daftar keymap lengkap di `which-key`.
