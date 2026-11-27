-- ─────────────────────────────────────────────────────────────────────
-- Rust: LazyVim rust extra ustiga qo'shimcha sozlamalar.
-- Asosiy LSP — rust-analyzer (rustaceanvim orqali).
-- ─────────────────────────────────────────────────────────────────────
return {
  -- ── rust-analyzer sozlamalari ────────────────────────────────────
  {
    "mrcjkb/rustaceanvim",
    opts = {
      server = {
        default_settings = {
          ["rust-analyzer"] = {
            -- Saqlashda clippy tekshiruvi (rust-analyzer diagnostikasi)
            check = {
              command = "clippy",
              extraArgs = { "--no-deps" },
            },

            -- Inlay hints: tur va parametr nomlarini ko'rsatadi.
            -- Catppuccin ularni yumshoq fon bilan chiqaradi.
            inlayHints = {
              bindingModeHints = { enable = false },
              chainingHints = { enable = true },
              closingBraceHints = { enable = true, minLines = 25 },
              closureReturnTypeHints = { enable = "never" },
              lifetimeElisionHints = { enable = "never", useParameterNames = false },
              maxLength = 25,
              parameterHints = { enable = true },
              reborrowHints = { enable = "never" },
              renderColons = true,
              typeHints = {
                enable = true,
                hideClosureInitialization = false,
                hideNamedConstructor = false,
              },
            },

            -- Hover oynasida "Run", "Debug" kabi tugmalar
            hover = {
              actions = {
                enable = true,
                debug = { enable = true },
              },
            },

            -- "Run test" / "Debug" lenslari funksiya tepasida
            lens = { enable = true },

            -- Import'larni birlashtirish uslubi
            imports = {
              granularity = { group = "module" },
              prefix = "self",
            },
          },
        },
      },
    },

    -- Rust uchun qulay keymap'lar: <leader>R guruhi
    keys = {
      { "<leader>R", "", desc = "+Rust", ft = "rust" },
      { "<leader>Rr", "<cmd>RustLsp runnables<cr>", desc = "Runnables", ft = "rust" },
      { "<leader>Rt", "<cmd>RustLsp testables<cr>", desc = "Testables", ft = "rust" },
      { "<leader>Rd", "<cmd>RustLsp debuggables<cr>", desc = "Debuggables", ft = "rust" },
      { "<leader>Re", "<cmd>RustLsp expandMacro<cr>", desc = "Expand Macro", ft = "rust" },
      { "<leader>Rc", "<cmd>RustLsp openCargo<cr>", desc = "Open Cargo.toml", ft = "rust" },
      { "<leader>Rp", "<cmd>RustLsp parentModule<cr>", desc = "Parent Module", ft = "rust" },
      { "<leader>Rm", "<cmd>RustLsp explainError<cr>", desc = "Explain Error", ft = "rust" },
      { "<leader>RR", "<cmd>RustLsp reloadWorkspace<cr>", desc = "Reload Workspace", ft = "rust" },
      { "<leader>Rj", "<cmd>RustLsp joinLines<cr>", desc = "Join Lines", ft = "rust" },
      { "<leader>Rh", "<cmd>RustLsp hover actions<cr>", desc = "Hover Actions", ft = "rust" },
      { "<leader>Rf", "<cmd>RustLsp flyCheck<cr>", desc = "Fly Check", ft = "rust" },
    },
  },
}
