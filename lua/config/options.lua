-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
--
-- Bu faylda faqat LazyVim ustiga qo'shimcha vizual sozlamalar.
-- LazyVim default'lari saqlanadi — ularni takrorlamaymiz.

local opt = vim.opt

-- ── Yumshoqroq ko'rinish ────────────────────────────────────────────

-- Kursor qatorini ham raqamda, ham matnda yoritish
opt.cursorlineopt = "both"

-- Chap ustunda doimiy bo'sh joy bo'lmasin:
-- sign faqat kerak bo'lganda ko'rinadi, fold ustuni yo'q.
opt.signcolumn = "auto"
opt.foldcolumn = "0"
opt.numberwidth = 4

-- Kursor atrofida ko'proq bo'sh joy — kod "nafas oladi"
opt.scrolloff = 8
opt.sidescrolloff = 8

-- Floating oynalar yumaloq burchak bilan (Neovim 0.11+)
opt.winborder = "rounded"

-- Popup menyu biroz kattaroq va shaffofroq
opt.pumheight = 12
opt.pumblend = 10

-- Buyruq qatori balandligi 0 — noice.nvim o'zi chiroyli ko'rsatadi
opt.cmdheight = 0

-- Uzun qatorlar uchun yumshoq belgi
opt.showbreak = "↳ "

-- Kod ustunligi chegarasi — Rust uchun 100 belgi
opt.colorcolumn = "100"

-- ── Chiroyli chegaralar ─────────────────────────────────────────────
-- Vertikal/horizontal split chiziqlari va boshqa belgilar.
opt.fillchars = {
  eob = " ", -- fayl oxiri (~) o'rniga bo'sh joy
  fold = " ",
  foldopen = "▾",
  foldclose = "▸",
  foldsep = " ",
  diff = "╱",
  msgsep = "‾",
  horiz = "─",
  horizup = "┴",
  horizdown = "┬",
  vert = "│",
  vertleft = "┤",
  vertright = "├",
  verthoriz = "┼",
}

-- Ko'rinmas belgilar: tab va qator oxiri
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- ── Qulaylik ────────────────────────────────────────────────────────
opt.whichwrap = "b,s,<,>,[,],h,l"
opt.jumpoptions = "view"
opt.wrap = false
