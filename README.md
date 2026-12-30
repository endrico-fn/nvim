# nvim

Konfigurasi Neovim **0.12+ / 0.13** yang modular dan santai buat dipakai ngoding harian — mulai dari backend, systems, TUI/CLI, GUI, sampai frontend fullstack.

Target bahasa & stack utama: **Rust / Tauri**, **Go**, **C / C++**, **Python**, **JS / TS / React / Svelte / Astro**, **Tailwind CSS**, **HTML / CSS**, **Bash**, **SQL**, **Docker**, **TOML / YAML / JSON**, dan **Markdown**.

## Struktur Folder

```text
.
├── init.lua                # Entry point
├── lsp/                    # Override native vim.lsp.config per server (prioritas #1)
├── colors/                 # Entry colorscheme cryptnight-neutral
├── stylua.toml             # Format config Lua (2 spasi)
├── .styluaignore           # Abaikan folder tema 4-spasi
└── lua/
    ├── config/             # Options, keymaps, autocmds, bootstrap lazy.nvim, Neovide
    ├── plugins/            # Spec plugin dipisah per kategori fungsi
    │   └── ui/             # snacks, lualine, dropbar, colors (colorizer + ccc)
    ├── theme/cryptnight/   # Tema kustom datar (border tajam, split #2a4140)
    ├── utils/              # Helper kecil (foldtext/peek, buffer, explorer, gitbrowse)
    └── overseer/           # Task runner template (tauri, cargo_test, go, pytest, pnpm)
```

## Isi Utama

- **Plugin Manager:** `lazy.nvim` dengan `defaults.lazy = true` supaya startup tetap ringan.
- **UI & Navigasi:** `snacks.nvim` (dashboard bersih, picker transparan, explorer float & sidebar, notifier, terminal float & split, zen/zoom, git & GitHub), `lualine.nvim` tema datar, `dropbar.nvim`, `which-key.nvim`, `smart-splits.nvim` (seamless Kitty ↔ Neovim), `flash.nvim`, `harpoon` (`harpoon2`).
- **Syntax & Editing:** `nvim-treesitter` (`main` branch, auto-install on-demand saat buka file), `nvim-treesitter-textobjects`, `mini.ai` / `mini.pairs` / `mini.surround` (`gs*`), `treesj`, `dial.nvim`, `guess-indent.nvim`, `grug-far.nvim`, `inc-rename.nvim`.
- **Completion & Snippets:** `blink.cmp` (termasuk cmdline autocomplete & sumber SQL `dadbod`) + `friendly-snippets` + `lazydev.nvim`.
- **LSP, Format & Lint:** API native `vim.lsp.config` (didaftarkan eksplisit agar override lokal selalu menang), `mason.nvim` + `mason-lspconfig` + `mason-tool-installer`, `conform.nvim` (`biome-check` & `prettierd` dipisah per filetype, `timeout_ms = 3000`), `nvim-lint`, `rustaceanvim` (`targetDir = true`) & `crates.nvim`, `render-markdown.nvim`.
- **Warna CSS & Tailwind:** hybrid `catgoose/nvim-colorizer.lua` (`@theme`, `#RRGGBBAA`, `rgba()`, `oklch()`, `var(--*)`, class standar Tailwind) + native `vim.lsp.document_color` (`tailwindcss-language-server`), tampil langsung di dalam teks warna, lengkap dengan color picker `ccc.nvim`.
- **Debug & Test:** `nvim-dap`, `nvim-dap-view`, `nvim-dap-python`, `nvim-dap-go`, `codelldb` (termasuk attach TUI/CLI Rust) / `js-debug-adapter`, dan `neotest`.
- **Git & GitHub:** `gitsigns.nvim`, `codediff.nvim` (diff, history, 3-way merge), `lazygit` & `snacks.gh` (PR, Issues, diff, CI runs, browse).
- **Tema & GUI:** `cryptnight-neutral` (minimalis, border `single` tajam, garis split `#2a4140` nyambung penuh, `MCursor` jelas) + integrasi **Neovide 0.17+** (`wireframe` cursor trail).

## Kebutuhan Sistem

Pastikan tool dasar ini sudah ada di OS:

- `neovim` >= 0.12 (direkomendasikan 0.13+)
- `git`, `ripgrep`, `fd`
- `tree-sitter-cli` (untuk auto-install parser Treesitter)
- `lazygit` dan `gh` (opsional, buat Git & GitHub workflow; jalankan `gh auth login`)
- `cargo-nextest` (opsional, mempercepat template `cargo_test` & `neotest` Rust)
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
| `<leader>ws` / `<leader>wv` | Split horizontal (bawah) / vertikal (kanan) |
| `<C-h/j/k/l>` / `<C-Arrows>` | Pindah & resize panel (seamless Neovim ↔ Kitty) |
| `<leader>wt` / `<leader>wT` / `<leader>wV` | Terminal float / split bawah / split kanan |
| `<leader>wm` | Zoom / unzoom window |
| `<leader>ca` / `<leader>cr` | Code action / rename symbol (live preview) |
| `<leader>cf` / `<leader>cF` | Format buffer / toggle format on save |
| `<leader>cP` / `<leader>cT` | Color picker / convert format warna |
| `<leader>cD` / `<leader>ck` | Rust render diagnostic / related diagnostics |
| `<leader>ch` | C/C++ switch header/source |
| `<leader>gg` / `<leader>gm` | LazyGit / resolve merge conflicts (`CodeDiff`) |
| `<leader>gi` / `<leader>gp` | GitHub Issues / Pull Requests |
| `<leader>gB` | Buka file/baris aktif di browser |
| `<leader>dc` / `<leader>du` | Debug start-continue / toggle DAP view |
| `<leader>tt` | Jalankan test (neotest) |
| `zK` | Peek fold (atau fallback hover LSP) |
| `s` / `S` | Flash jump / Flash treesitter |
| `Q` / `zq*gvc` | Native multi-cursor Neovim 0.13 |
| `<leader>h` + `1..5` | Harpoon menu & lompat cepat |

Tekan `<Space>` dan diam sebentar kapan saja untuk lihat daftar keymap lengkap di `which-key`.
