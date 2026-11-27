-- Yuqori breadcrumbs: IntelliJ/RustRover da "kod ustidagi yo'l" shu yerda turadi.
-- Eski sozlama uni statusline ga qo'yardi — bu vizual jihatdan noto'g'ri edi.
local M = {}

-- Bu oynalarda breadcrumbs kerak emas (faqat haqiqiy kod faylida ko'rinadi).
local skip_ft = {
  dashboard = true,
  help = true,
  noice = true,
  notify = true,
  trouble = true,
  qf = true,
  terminal = true,
  snacks_terminal = true,
  snacks_picker_input = true,
  snacks_picker_list = true,
  snacks_picker_preview = true,
}

---winbar uchun matn. Xato bermasligi kerak: navic LSP ulanishidan oldin
---ham chaqiriladi, shuning uchun pcall va bo'sh satr qaytarish himoyasi bor.
---@return string
function M.get()
  if vim.wo.diff or vim.bo.buftype ~= "" or skip_ft[vim.bo.filetype] then
    return ""
  end

  local ok, navic = pcall(require, "nvim-navic")
  if not ok or not navic.is_available() then
    return ""
  end

  local location = navic.get_location()
  if type(location) ~= "string" or location == "" then
    return ""
  end

  -- Kichik chap boshiqlik: breadcrumbs kod matni bilan yopishib ketmasin.
  return "  " .. location
end

return M
