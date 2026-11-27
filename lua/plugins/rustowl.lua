-- RustOwl: ownership/lifetime vizualizatsiyasi.
--
-- MUHIM: auto_attach = false. Sabab — rustowl lazy=false bo'lib, o'zining
-- ftplugin/rust.lua orqali rust-analyzer'dan OLDIN LSP ishga tushirardi va
-- rustaceanvim'ning ftplugin'i ishlamay qolardi (did_ftplugin allaqachon 1).
-- Endi rust-analyzer attach bo'lgandan keyin RustOwl LSP ni o'zimiz ishga
-- tushiramiz — tartib kafolatlangan.
return {
  {
    "cordx56/rustowl",
    version = "*",
    build = "cargo install rustowl",
    lazy = false,
    -- Portativlik: Ubuntu/Fedora'da Rust hali o'rnatilmagan bo'lsa,
    -- `cargo install rustowl` build bosqichida xato beradi. Faqat cargo
    -- mavjud bo'lganda yoqamiz; qolgan sozlama o'zgarishsiz ishlaydi.
    enabled = function()
      return vim.fn.executable("cargo") == 1
    end,
    opts = {
      auto_attach = false, -- rust-analyzer attach bo'lgandan keyin ishga tushadi
      auto_enable = true, -- hover qilganda o'zi yoqiladi
      idle_time = 500, -- kursorni ushlab turish vaqti (ms)
    },
    config = function(_, opts)
      require("rustowl").setup(opts)

      -- RustOwl LSP ni faqat rust-analyzer tayyor bo'lgandan keyin ishga tushirish.
      -- Bu rustaceanvim ftplugin bilan to'qnashuvni oldini oladi.
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("RustOwlAfterRA", { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client.name == "rust-analyzer" then
            vim.schedule(function()
              require("rustowl.lsp").start()
            end)
          end
        end,
      })
    end,
    keys = {
      {
        "<leader>ro",
        function()
          require("rustowl").toggle()
        end,
        desc = "RustOwl toggle",
      },
    },
  },
}
