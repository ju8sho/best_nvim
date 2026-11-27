return {
  -- ── Asosiy tema: Catppuccin Mocha ────────────────────────────────
  -- Yumshoq pastel ranglar, ko'zni charchatmaydi.
  -- flavour: mocha (qorong'i), macchiato, frappe, latte (yorug')
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      -- "auto" — system dark/light rejimiga moslashadi:
      -- dark -> mocha, light -> latte. (config/theme.lua background ni o'rnatadi)
      flavour = "auto",
      background = { light = "latte", dark = "mocha" },
      transparent_background = false,
      term_colors = true,

      -- Faol bo'lmagan oynalarni biroz xiralashtirish — diqqat faol oynada
      dim_inactive = {
        enabled = true,
        shade = "dark",
        percentage = 0.15,
      },

      -- Sintaksis uslublari: izohlar va kalit so'zlar italic,
      -- funksiyalar bold — kod tuzilishi tezroq ko'zga tashlanadi.
      styles = {
        comments = { "italic" },
        conditionals = { "italic" },
        loops = { "italic" },
        functions = { "bold" },
        keywords = { "italic" },
        strings = {},
        variables = {},
        numbers = {},
        booleans = { "italic" },
        properties = {},
        types = {},
        operators = {},
      },

      -- LSP xatoliklari: to'lqinsimon chiziq (undercurl) — yumshoqroq
      lsp_styles = {
        virtual_text = {
          errors = { "italic" },
          hints = { "italic" },
          warnings = { "italic" },
          information = { "italic" },
        },
        underlines = {
          errors = { "undercurl" },
          hints = { "undercurl" },
          warnings = { "undercurl" },
          information = { "undercurl" },
        },
        inlay_hints = { background = true },
      },

      -- Plugin integratsiyalari (auto_integrations ham yoqilgan)
      integrations = {
        blink_cmp = { style = "bordered" },
        dashboard = true,
        flash = true,
        gitsigns = true,
        illuminate = { lsp = false },
        indent_blankline = { scope_color = "", colored_indent_levels = false },
        lsp_trouble = true,
        mason = true,
        mini = { enabled = true, indentscope_color = "" },
        navic = { custom_bg = "NONE" },
        neotest = true,
        noice = true,
        notify = true,
        rainbow_delimiters = true,
        snacks = { enabled = true },
        treesitter = true,
        treesitter_context = true,
        which_key = true,
      },
    },
  },

  -- ── Qo'shimcha temalar: <leader>uC picker'da ko'rinadi ───────────
  -- Hammasi lazy — faqat tanlanganda yuklanadi.
  { "Mofiqul/vscode.nvim", lazy = true },
  { "ellisonleao/gruvbox.nvim", lazy = true },
  { "rebelot/kanagawa.nvim", lazy = true },
  { "rose-pine/neovim", name = "rose-pine", lazy = true },
  { "EdenEast/nightfox.nvim", lazy = true },
  {
    "nickkadutskyi/jb.nvim",
    lazy = true,
    opts = {
      transparent = false,
      disable_hl_args = { bold = false, italic = false },
      snacks = { explorer = { enabled = true } },
      telescope = { enabled = true },
    },
    config = function(_, opts)
      require("jb").setup(opts)
      -- Highlights are now handled by config.theme.tweak_jb() for both dark/light
    end,
  },
  { "folke/tokyonight.nvim", lazy = true },

  -- ── Oxirgi tanlangan temani tiklash (config/theme.lua) ──────────
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        require("config.theme").apply()
      end,
    },
  },
}
