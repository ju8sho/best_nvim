-- ─────────────────────────────────────────────────────────────────────
-- UI / ko'rinish: yumshoq va chiroyli Neovim uchun vizual yaxshilashlar.
-- Har bir plugin izoh bilan tushuntirilgan — nega kerakligi bilan.
-- ─────────────────────────────────────────────────────────────────────
return {
  -- ── Rangli qavslar ────────────────────────────────────────────────
  -- (), {}, [] lar turli rangda — chuqur ichma-ich kodni o'qish osonlashadi.
  {
    "HiPhish/rainbow-delimiters.nvim",
    event = { "BufReadPost", "BufNewFile" },
    main = "rainbow-delimiters.setup",
    opts = {
      strategy = {
        [""] = "rainbow-delimiters.strategy.global",
        vim = "rainbow-delimiters.strategy.local",
      },
      query = {
        [""] = "rainbow-delimiters",
        lua = "rainbow-parens",
        tsx = "rainbow-parens",
        jsx = "rainbow-parens",
      },
      -- Qizil rang ATAYLAB ishlatilmaydi: u LSP xato diagnostikasi bilan
      -- aralashib ketadi. Yumshoq Catppuccin palitrasi, 6 daraja.
      highlight = {
        "RainbowDelimiterCyan",
        "RainbowDelimiterYellow",
        "RainbowDelimiterViolet",
        "RainbowDelimiterOrange",
        "RainbowDelimiterGreen",
        "RainbowDelimiterBlue",
      },
    },
  },

  -- ── Funksiya konteksti yuqorida (sticky header) ──────────────────
  -- Uzun funksiya ichida aylanib yurganda, qaysi funksiya/impl ichida
  -- ekaningizni yuqorida ko'rsatib turadi. Rust uchun juda foydali.
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      max_lines = 3,
      multiline_threshold = 1,
      mode = "cursor",
      separator = "─",
    },
    keys = {
      {
        "[c",
        function()
          require("treesitter-context").go_to_context(vim.v.count1)
        end,
        desc = "Kontekstga o'tish",
      },
    },
  },

  -- ── Silliq kursor harakati ────────────────────────────────────────
  -- Kursor sakrab emas, yumshoq siljib boradi — ko'z charchamaydi.
  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    opts = {
      stiffness = 0.8,
      trailing_stiffness = 0.5,
      stiffness_insert_mode = 0.7,
      trailing_stiffness_insert_mode = 0.7,
      distance_stop_animating = 0.5,
      hide_target_hack = true,
    },
  },

  -- ── Oyna ochilishi/yopilishi animatsiyasi ────────────────────────
  -- Scroll animatsiyasi o'chirilgan: snacks.scroll allaqachon silliq.
  {
    "nvim-mini/mini.animate",
    event = "VeryLazy",
    opts = {
      scroll = { enable = false },
      cursor = { enable = false },
      resize = { enable = true },
      open = { enable = true },
      close = { enable = true },
    },
  },

  -- ── Rang kodlarini vizual ko'rsatish ────────────────────────────
  -- #ff0000, rgb(...), hsl(...) yonida rangli kvadratcha chiqadi.
  {
    "brenoprata10/nvim-highlight-colors",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      render = "virtual",
      virtual_symbol = "■",
      enable_hex = true,
      enable_short_hex = true,
      enable_rgb = true,
      enable_hsl = true,
      enable_ansi = true,
      enable_named_colors = true,
      enable_tailwind = true,
    },
  },

  -- ── Breadcrumbs (lualine ga ulanadi) ────────────────────────────
  -- Statusline da qaysi funksiya/struct ichida ekaningiz ko'rinadi.
  -- lazy=false: LspAttach autocmd'ini erta ro'yxatdan o'tkazish uchun
  -- (aks holda LSP attach eventini o'tkazib yuboradi).
  {
    "SmiteshP/nvim-navic",
    lazy = false,
    opts = {
      separator = " › ",
      highlight = true,
      depth_limit = 5,
      depth_limit_indicator = "..",
      lazy_update_context = true,
      -- LSP serverga avtomatik ulanish (default: false)
      lsp = { auto_attach = true },
    },
  },

  -- ── Yumshoqroq bufferline (tablar) ──────────────────────────────
  -- Slant burchaklar, underline indikator, kamroq shovqin.
  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        mode = "buffers",
        show_buffer_close_icons = true,
        show_close_icon = false,
        separator_style = "slant",
        indicator = { style = "underline" },
        buffer_close_icon = "󰅖",
        close_icon = "",
        modified_icon = "●",
        left_trunc_marker = "",
        right_trunc_marker = "",
        tab_size = 0,
        max_name_length = 20,
        color_icons = true,
        show_buffer_icons = true,
        diagnostics = "nvim_lsp",
        always_show_bufferline = false,
      },
    },
  },

  -- ── Chiroyliroq lualine + breadcrumbs ───────────────────────────
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      -- Tema "auto" — LazyVim default. Tema o'zgarganda lualine ham
      -- avtomatik moslashadi (<leader>uC bilan boshqa tema tanlansa ham).

      -- Breadcrumbs ni lualine_c ning boshiga qo'shamiz.
      -- pcall(require) — navic LspAttach da yuklanadi, hali yuklanmagan
      -- bo'lsa xato bermaydi va keyingi renderda ko'rinadi.
      table.insert(opts.sections.lualine_c, 1, {
        function()
          return require("nvim-navic").get_location()
        end,
        cond = function()
          local ok, navic = pcall(require, "nvim-navic")
          return ok and navic.is_available()
        end,
      })

      return opts
    end,
  },

  -- ── Chiroyli start ekrani ───────────────────────────────────────
  -- LazyVim'ning katta ASCII art o'rniga minimal, toza ramka.
  {
    "snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          header = {
            "",
            "        ╭─────────────────────────────╮",
            "        │                             │",
            "        │       󰈙  N E O V I M         │",
            "        │                             │",
            "        │     Rust  •  Lua  •  Git    │",
            "        │                             │",
            "        ╰─────────────────────────────╯",
            "",
          },
        },
      },
    },
  },
}
