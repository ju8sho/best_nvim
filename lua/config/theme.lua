-- Tema tanlovi va system dark/light rejimi.
--
-- Maqsad:
--   * Tanlangan tema oilasi (catppuccin, tokyonight, ...) saqlanadi.
--   * "system" rejimda tizim dark/light bo'lishiga qarab shu oilaning
--     dark yoki light varianti qo'llanadi (Noctalia/portal bilan sinxron).
--   * Foydalanuvchi aniq variant tanlasa (masalan catppuccin-latte yoki
--     tokyonight-moon), u "qo'lda" rejim sifatida saqlanadi va tizim
--     o'zgarsa ham o'zgarmaydi.
--
-- State fayli: ~/.local/state/nvim/colorscheme (XDG_STATE_HOME hurmat qilinadi)
--   Fayl yo'q bo'lsa — jb / system (yangi mashina uchun standart).
--   1-qator — tema oilasi
--   2-qator — rejim: system | dark | light
--   3-qator — aniq variant (faqat qo'lda rejimda, ixtiyoriy)
--
-- Eski bitta qatorli format ham o'qiladi (auto -> system sifatida o'qiladi).

local M = {}

local state = vim.fn.stdpath("state") .. "/colorscheme"

-- Tema oilalari va ularning dark/light variantlari.
-- Ba'zi temalar (gruvbox, vscode, jb) bitta nom bilan ishlaydi va
-- vim.o.background ga qarab o'zini moslaydi.
local families = {
  catppuccin = { dark = "catppuccin-mocha", light = "catppuccin-latte" },
  tokyonight = { dark = "tokyonight-night", light = "tokyonight-day" },
  kanagawa = { dark = "kanagawa-wave", light = "kanagawa-lotus" },
  ["rose-pine"] = { dark = "rose-pine", light = "rose-pine-dawn" },
  nightfox = { dark = "nightfox", light = "dayfox" },
  gruvbox = { dark = "gruvbox", light = "gruvbox" },
  vscode = { dark = "vscode", light = "vscode" },
  jb = { dark = "jb", light = "jb" },
}

-- Picker'da oilalarning ko'rinish tartibi (pairs tartibi tasodifiy).
local family_order = {
  "catppuccin",
  "tokyonight",
  "kanagawa",
  "nightfox",
  "rose-pine",
  "gruvbox",
  "vscode",
  "jb",
}

local family_rank = {}
for i, family in ipairs(family_order) do
  family_rank[family] = i
end

-- Oilaga tegishli qo'shimcha variantlar (frappe, storm, moon, ...).
local extras = {
  ["catppuccin-frappe"] = { "catppuccin", "dark" },
  ["catppuccin-macchiato"] = { "catppuccin", "dark" },
  ["tokyonight-storm"] = { "tokyonight", "dark" },
  ["tokyonight-moon"] = { "tokyonight", "dark" },
  ["kanagawa-dragon"] = { "kanagawa", "dark" },
  ["rose-pine-main"] = { "rose-pine", "dark" },
  ["rose-pine-moon"] = { "rose-pine", "dark" },
  ["dawnfox"] = { "nightfox", "light" },
  ["duskfox"] = { "nightfox", "dark" },
  ["nordfox"] = { "nightfox", "dark" },
  ["terafox"] = { "nightfox", "dark" },
  ["carbonfox"] = { "nightfox", "dark" },
}

-- Ikkala funksiya bir-birini chaqiradi: eski state formati `resolve` ga,
-- `resolve("system")` esa joriy oilani olish uchun `parse_state` ga murojaat qiladi.
-- Shuning uchun ularni oldindan e'lon qilamiz — aks holda Lua ularni global deb
-- o'qib, eski faylda "attempt to call global 'resolve'" xatosini beradi.
local parse_state, resolve

---State faylini o'qish (eski format bilan mos: auto -> system).
---@return string family, "system"|"dark"|"light" mode, string variant
parse_state = function()
  local ok, lines = pcall(vim.fn.readfile, state)
  if not ok or type(lines) ~= "table" or not lines[1] or lines[1] == "" then
    return "jb", "system", ""
  end

  local mode = lines[2]
  -- Eski "auto" ni "system" sifatida o'qiymiz.
  if mode == "auto" then
    mode = "system"
  end
  if mode == "system" or mode == "dark" or mode == "light" then
    return lines[1], mode, lines[3] or ""
  end

  -- Eski bitta qatorli format.
  local family, mode2, variant = resolve(lines[1])
  return family, mode2, variant
end

---@param family string
---@param mode "system"|"dark"|"light"
---@param variant string
local function write_state(family, mode, variant)
  local lines = { family, mode }
  if variant and variant ~= "" then
    lines[3] = variant
  end
  pcall(vim.fn.writefile, lines, state)
  -- Statusline indikatori faylni har renderda qayta o'qimaslik uchun keshlanadi.
  M._status = family .. " · " .. mode
end

---Ismni oila + rejim + aniq variantga ajratish.
---@param name string
---@return string family, "system"|"dark"|"light" mode, string variant
resolve = function(name)
  if not name or name == "" then
    return "jb", "system", ""
  end

  -- "system" tanlanganda: oxirgi saqlangan oila bilan system rejimi.
  if name == "system" then
    local family, _, _ = parse_state()
    return family, "system", ""
  end

  local extra = extras[name]
  if extra then
    return extra[1], extra[2], name
  end

  if families[name] then
    return name, "system", ""
  end

  for family, v in pairs(families) do
    if v.dark == name then
      return family, "dark", name
    end
    if v.light == name and v.light ~= v.dark then
      return family, "light", name
    end
  end

  -- Noma'lum tema: o'z nomi bilan, systemga ergashmaydi.
  return name, "system", ""
end

---System dark/light rejimini aniqlash.
---Avval XDG desktop portal (Noctalia/GNOME shu yerga yozadi),
---keyin gsettings fallback. Hech biri ishlamasa — dark.
---@return "dark"|"light"
function M.system_background()
  local ok, out = pcall(vim.fn.system, {
    "gdbus",
    "call",
    "--session",
    "--dest",
    "org.freedesktop.portal.Desktop",
    "--object-path",
    "/org/freedesktop/portal/desktop",
    "--method",
    "org.freedesktop.portal.Settings.Read",
    "org.freedesktop.appearance",
    "color-scheme",
  })
  local bg
  if ok and type(out) == "string" then
    if out:find("uint32 1", 1, true) then
      bg = "dark"
    elseif out:find("uint32 2", 1, true) then
      bg = "light"
    end
  end

  if not bg then
    local ok2, out2 = pcall(vim.fn.system, {
      "gsettings",
      "get",
      "org.gnome.desktop.interface",
      "color-scheme",
    })
    if ok2 and type(out2) == "string" and out2:find("prefer-light", 1, true) then
      bg = "light"
    end
  end

  -- Picker preview'i uchun oxirgi ma'lum fonni keshlaymiz: har hoverda
  -- gdbus chaqirmaslik uchun. Watch/poll baribir yangilab turadi.
  bg = bg or "dark"
  M._last_bg = bg
  return bg
end

---Joriy tanlovni o'qish.
---@return string family, "system"|"dark"|"light" mode, string variant
function M.current()
  return parse_state()
end

---Statusline uchun qisqa indikator: `jb · system`.
---Fayl o'qish har renderda sodir bo'lmasligi uchun kesh ishlatiladi.
---@return string
function M.status()
  return M._status or "jb · system"
end

---Picker uchun qisqartirilgan variant nomi: `catppuccin-mocha` -> `mocha`.
---@param family string
---@param name string
---@return string
local function short_variant(family, name)
  local prefix = family .. "-"
  if name:sub(1, #prefix) == prefix then
    return name:sub(#prefix + 1)
  end
  return name
end

---Colorscheme picker uchun curated ro'yxat.
---439 ta base16/builtin tema o'rniga faqat o'rnatilgan oilalar va
---ularning variantlari ko'rsatiladi. Har bir item:
---  * text  — qidiruv va ko'rinish uchun satr
---  * name  — formatlashda ajratib ko'rsatiladigan nom
---  * value — tanlanganda saqlanadigan nom
---@return table[]
function M.picker_items()
  local saved_family, saved_mode, saved_variant = parse_state()
  local items = {}

  ---Item qo'shish: matn prefiksi (joriy belgisi) bilan quriladi, shunda
  ---Snacks'ning match highlight pozitsiyalari formatlangan qatorga mos tushadi.
  ---@param item { name: string, desc: string, value: string, is_family: boolean, current: boolean }
  local function add(item)
    local prefix = item.current and "● " or "  "
    item.text = prefix .. item.name .. "  ·  " .. item.desc
    item.name_start = #prefix + 1
    item.name_end = #prefix + #item.name
    item.idx = #items + 1
    items[#items + 1] = item
  end

  -- "system" — tizim dark/light ga ergashadi (Noctalia/portal bilan sinxron).
  add({
    name = "system",
    desc = "tizim dark/light ga ergashadi",
    value = "system",
    is_family = false,
    current = saved_mode == "system",
  })

  for _, family in ipairs(family_order) do
    local v = families[family]
    local desc
    if v.dark == v.light then
      desc = "system · dark / light"
    else
      desc = "system · " .. short_variant(family, v.dark) .. " / " .. short_variant(family, v.light)
    end

    add({
      name = family,
      desc = desc,
      value = family,
      is_family = true,
      current = saved_family == family and saved_mode == "system",
    })
  end

  -- Qo'shimcha variantlar, oila tartibida.
  local names = vim.tbl_keys(extras)
  table.sort(names, function(a, b)
    local ra = family_rank[extras[a][1]] or 99
    local rb = family_rank[extras[b][1]] or 99
    if ra ~= rb then
      return ra < rb
    end
    return a < b
  end)

  for _, name in ipairs(names) do
    local mode = extras[name][2]
    add({
      name = name,
      desc = (mode == "light" and "light" or "dark") .. " · qo'lda",
      value = name,
      is_family = false,
      current = saved_mode ~= "system" and saved_variant == name,
    })
  end

  return items
end

---Mavjud highlight guruhini saqlab, faqat berilgan maydonlarni yangilash.
---@param name string
---@param opts table
local function patch_hl(name, opts)
  local ok, cur = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  if ok and cur then
    opts = vim.tbl_extend("force", cur, opts)
  end
  pcall(vim.api.nvim_set_hl, 0, name, opts)
end

---jb (JetBrains New UI) temasini RustRover/IntelliJ uslubida tekislash.
---Muammo: jb'da explorer/panel foni (#2B2D30) editor fonidan (#191A1C)
---farq qiladi va picker input ramkasi fon rangi bilan bo'yalgani uchun
---chetlari ko'rinmaydi. Bu funksiya panellarni birlashtiradi va
---ramkalarni ko'rinadigan qiladi.
---@param bg "dark"|"light"
local function tweak_jb(bg)
  local dark = bg ~= "light"
  local editor_bg = dark and "#191A1C" or "#FFFFFF"
  local border = dark and "#43454A" or "#D4D4D4"
  local border_soft = dark and "#393B40" or "#C9CCD6"
  local title_fg = dark and "#DFE1E5" or "#1D1D1D"
  local muted_fg = dark and "#7A7E85" or "#8C8C8C"

  -- IntelliJ/RustRover Rust semantic token ranglari (palettadan).
  local rust_type      = dark and "#86985D" or "#4A6B3D"  -- Struct/Enum/Trait/TypeAlias
  local rust_enum_var  = dark and "#6DA1AB" or "#3D6B7D"  -- EnumVariant
  local rust_func      = dark and "#56A8F5" or "#1A75D1"  -- FunctionCall/MethodCall
  local rust_macro     = dark and "#4EADE5" or "#1A75D1"  -- Macro
  local rust_lifetime  = dark and "#20999D" or "#006B7D"  -- Lifetime
  local rust_self      = dark and "#D98EB3" or "#A84D7D"  -- SelfParameter
  local rust_crate     = dark and "#8D91DC" or "#5D5FA8"  -- Crate/Module
  local rust_const     = dark and "#C1805B" or "#8B5E3B"  -- Constant/Static
  local rust_field     = dark and "#C77DBB" or "#8B4D7D"  -- InstanceField
  local rust_mut_param = dark and "#A9B7C6" or "#6D7580"  -- MutableParameter underline
  local rust_unsafe_bg = dark and "#462C24" or "#F5D6D6"  -- UnsafeCode background
  local rust_punct_fg = dark and "#A0A3AB" or "#6D7580"  -- Operator/punctuation
  local tab_selected_bg = dark and "#243656" or "#E4EBFC"  -- Faol tab (TabLineSel)

  -- Explorer va boshqa panellar foni — editor bilan bir xil.
  patch_hl("SnacksPickerList", { bg = editor_bg })
  patch_hl("SnacksPickerInput", { bg = editor_bg })
  patch_hl("SnacksPickerInputBorder", { fg = border, bg = editor_bg, sp = border })
  patch_hl("SnacksPickerBorder", { fg = border_soft })
  patch_hl("SnacksPickerInputTitle", { bg = editor_bg, fg = title_fg })
  patch_hl("SnacksPickerListTitle", { bg = editor_bg, fg = title_fg })
  patch_hl("SnacksPickerPreviewTitle", { bg = editor_bg, fg = title_fg })
  patch_hl("SnacksPickerPrompt", { fg = muted_fg })
  patch_hl("SnacksPickerSpinner", { fg = muted_fg })
  patch_hl("SnacksPickerTotals", { fg = muted_fg })
  patch_hl("TroubleNormal", { bg = editor_bg })

  -- Split va float chegaralari ko'rinadigan bo'lsin.
  patch_hl("WinSeparator", { fg = border_soft })
  patch_hl("FloatBorder", { fg = border })

  -- Yuqori breadcrumbs (winbar): IntelliJ dagi kabi xira, fon editor bilan bir xil.
  patch_hl("WinBar", { fg = muted_fg, bg = editor_bg })
  patch_hl("WinBarNC", { fg = dark and "#5B6068" or "#A0A3AB", bg = editor_bg })

  -- Inlay hints (tip ko'rsatgichlari) — fon yo'q, faqat matn rangi.
  -- IntelliJ da "TextWithoutBackground" ishlatiladi.
  local inlay_fg = dark and "#727782" or "#828593"  -- TextWithoutBackground
  patch_hl("LspInlayHint", { fg = inlay_fg, bg = editor_bg })
  patch_hl("LspInlayHintParameter", { fg = inlay_fg, bg = editor_bg })
  patch_hl("LspInlayHintType", { fg = inlay_fg, bg = editor_bg })
  -- Kursor ustiga kelganda ham ramka yo'q, faqat biroz yorqinroq matn.
  patch_hl("LspInlayHintReverse", { fg = dark and "#A9ADB5" or "#5C6068", bg = editor_bg })

  -- Bufferline: kvadrat tablar, fon editor bilan bir xil, faol tab ajralib turadi.
  patch_hl("BufferLineFill", { bg = editor_bg })
  patch_hl("BufferLineBackground", { fg = muted_fg, bg = editor_bg })
  patch_hl("BufferLineBufferVisible", { fg = muted_fg, bg = editor_bg })
  patch_hl("BufferLineBufferSelected", { fg = title_fg, bg = tab_selected_bg })
  patch_hl("BufferLineSeparator", { fg = border_soft, bg = editor_bg })
  patch_hl("BufferLineSeparatorVisible", { fg = border_soft, bg = editor_bg })
  patch_hl("BufferLineSeparatorSelected", { fg = border_soft, bg = tab_selected_bg })

  -- Har bir buffer tabida 'x' tugmasi: oddiy holatda xira, tanlanganda qizil.
  local close_fg = dark and "#7A7E85" or "#8C8C8C"  -- muted
  local close_fg_hover = dark and "#FA6675" or "#DB3B4B"  -- red/error
  local close_bg_hover = dark and "#3A2A2A" or "#F5D6D6"
  patch_hl("BufferLineCloseButton", { fg = close_fg, bg = editor_bg })
  patch_hl("BufferLineCloseButtonVisible", { fg = close_fg, bg = editor_bg })
  patch_hl("BufferLineCloseButtonSelected", { fg = close_fg_hover, bg = close_bg_hover, bold = true })

  -- Rust semantic token override'lari (jb generic @type/@variable ni farqlaydi).
  -- Types: struct, enum, trait, type alias
  patch_hl("@type.rust", { fg = rust_type, italic = true })
  patch_hl("@type.builtin.rust", { fg = rust_type, italic = true })
  patch_hl("@lsp.type.struct.rust", { fg = rust_type, italic = true })
  patch_hl("@lsp.type.enum.rust", { fg = rust_type, italic = true })
  patch_hl("@lsp.type.trait.rust", { fg = rust_type, italic = true })
  patch_hl("@lsp.type.typeParameter.rust", { fg = rust_type, italic = true })
  patch_hl("@lsp.type.interface.rust", { fg = rust_type, italic = true })

  -- Enum variants
  patch_hl("@constant.builtin.rust", { fg = rust_enum_var, italic = true })
  patch_hl("@lsp.type.enumMember.rust", { fg = rust_enum_var, italic = true })

  -- Functions & methods
  patch_hl("@function.rust", { fg = rust_func })
  patch_hl("@function.call.rust", { fg = rust_func })
  patch_hl("@function.method.rust", { fg = rust_func })
  patch_hl("@function.method.call.rust", { fg = rust_func })
  patch_hl("@lsp.type.function.rust", { fg = rust_func })
  patch_hl("@lsp.type.method.rust", { fg = rust_func })

  -- Macros
  patch_hl("@function.macro.rust", { fg = rust_macro })

  -- Lifetimes
  patch_hl("@type.parameter_lifetime.rust", { fg = rust_lifetime, italic = true })
  patch_hl("@lsp.type.lifetime.rust", { fg = rust_lifetime, italic = true })

  -- Self parameter: Treesitter `self` ni @variable.builtin deb oladi,
  -- oddiy parametrlar esa @variable.parameter. Faqat self pushti bo'lishi kerak —
  -- barcha parametrlarni pushti qilish IntelliJ uslubiga zid edi.
  patch_hl("@variable.builtin.rust", { fg = rust_self })

  -- Module/Crate
  patch_hl("@module.rust", { fg = rust_crate })
  patch_hl("@lsp.type.namespace.rust", { fg = rust_crate })

  -- Constants & statics
  patch_hl("@constant.rust", { fg = rust_const, italic = true })
  patch_hl("@variable.mutable_static.rust", { fg = rust_const, italic = true })

  -- Fields
  patch_hl("@variable.member.rust", { fg = rust_field })

  -- Mutable parameter (underline)
  patch_hl("@variable.mutable.rust", { sp = rust_mut_param, underline = true })

  -- Reassigned local variables / parameters (underline like IntelliJ)
  patch_hl("@variable.parameter.mutable.rust", { sp = rust_mut_param, underline = true })
  patch_hl("@variable.mutable.rust", { sp = rust_mut_param, underline = true })

  -- Unsafe code
  patch_hl("@unsafe.rust", { bg = rust_unsafe_bg })

  -- Operator & punctuation - matndan biroz xira, lekin endi rejimga qarab.
  patch_hl("@operator.rust", { fg = rust_punct_fg })
  patch_hl("@punctuation.bracket.rust", { fg = rust_punct_fg })
  patch_hl("@punctuation.delimiter.rust", { fg = rust_punct_fg })

  -- Terminal colors (Rider/RustRover ANSI palette) so :terminal matches editor
  local term_colors = dark and {
    "#000000", -- 0 Black
    "#FF5647", -- 1 Red
    "#85C46C", -- 2 Green
    "#D9B72B", -- 3 Yellow
    "#6C95EB", -- 4 Blue
    "#D688D4", -- 5 Magenta
    "#39CC9B", -- 6 Cyan
    "#BDBDBD", -- 7 WhiteGray
    "#666666", -- 8 BrightBlack
    "#FF8870", -- 9 BrightRed
    "#ADEB96", -- 10 BrightGreen
    "#F5D86A", -- 11 BrightYellow
    "#ADD3FF", -- 12 BrightBlue
    "#FFBFFE", -- 13 BrightMagenta
    "#7DF0C0", -- 14 BrightCyan
    "#F0F0F0", -- 15 BrightWhite
  } or {
    "#000000", -- 0 Black (light mode adjusted)
    "#DB3B4B", -- 1 Red
    "#348734", -- 2 Green
    "#A68A0D", -- 3 Yellow
    "#4682FA", -- 4 Blue
    "#A771BF", -- 5 Magenta
    "#00A3A3", -- 6 Cyan
    "#808080", -- 7 WhiteGray
    "#595959", -- 8 BrightBlack
    "#FF4050", -- 9 BrightRed
    "#4FC414", -- 10 BrightGreen
    "#E5BF00", -- 11 BrightYellow
    "#1FB0FF", -- 12 BrightBlue
    "#ED7EED", -- 13 BrightMagenta
    "#00E5E5", -- 14 BrightCyan
    "#FFFFFF", -- 15 BrightWhite
  }
  for i, c in ipairs(term_colors) do
    vim.g["terminal_color_" .. (i - 1)] = c
    vim.g["terminal_ansi_" .. (i - 1)] = c
  end
end

---Picker'da hover paytida temani vaqtincha qo'llash.
---State fayliga yozilmaydi va ColorScheme avtomatini ishga tushirmaydi.
---@param name string
function M.preview(name)
  if not name or name == "" then
    return
  end

  local family, mode = resolve(name)
  local bg
  if mode == "system" then
    bg = M._last_bg or M.system_background()
  else
    bg = mode
  end

  -- "system" — bu tema nomi emas, rejim. Joriy oilaning mos variantini olamiz.
  local target
  if name == "system" then
    target = families[family] and families[family][bg] or family
  elseif families[name] then
    target = families[name][bg] or name
  else
    target = name
  end

  M.previewing = true
  M.applying = true
  vim.cmd("noautocmd set background=" .. bg)
  local ok = pcall(vim.cmd.colorscheme, target)
  M.applying = false

  if not ok then
    M.previewing = false
    vim.notify("Preview yuklanmadi: " .. tostring(target), vim.log.levels.WARN)
  else
    if target == "jb" then
      tweak_jb(bg)
    end
    -- Ensure UI updates immediately
    vim.cmd("redraw")
  end
end

---Picker yopilganda (tanlovsiz) saqlangan temani qaytarish.
function M.cancel_preview()
  if not M.previewing then
    return
  end
  M.previewing = false
  M.apply()
  vim.cmd("redraw")
end

---Temani qo'llash. bg_override — portal signalidan kelgan yangi fon.
---@param bg_override? "dark"|"light"
function M.apply(bg_override)
  local family, mode, variant = parse_state()

  local bg
  if mode == "system" then
    bg = bg_override or M.system_background()
  else
    bg = mode
  end

  local target
  if mode == "system" then
    target = families[family] and families[family][bg] or family
  else
    target = (variant ~= "" and variant)
      or (families[family] and families[family][bg])
      or family
  end

  -- Portal ba'zan bir o'zgarish uchun bir nechta signal yuboradi.
  -- Agar tema va fon allaqachon shu holatda bo'lsa, qayta qo'llamaymiz.
  if vim.g.colors_name == target and vim.o.background == bg then
    M.ready = true
    return true
  end

  M.applying = true
  -- `set background` o'zi ham ColorScheme hodisasini beradi; biz temani
  -- pastda aniq qo'llaymiz, shuning uchun ortiqcha reload kerak emas.
  vim.cmd("noautocmd set background=" .. bg)
  local ok, err = pcall(vim.cmd.colorscheme, target)
  M.applying = false
  M.ready = true

  if not ok then
    M.applying = true
    vim.o.background = "dark"
    pcall(vim.cmd.colorscheme, "catppuccin")
    M.applying = false
    vim.notify(
      "Tema yuklanmadi: " .. tostring(target) .. "\n" .. tostring(err),
      vim.log.levels.WARN
    )
  elseif target == "jb" then
    tweak_jb(bg)
  end

  return ok
end

---Picker yoki :colorscheme orqali tanlangan temani saqlash.
---@param name string
function M.select(name)
  if not name or name == "" then
    return
  end
  local family, mode, variant = resolve(name)
  write_state(family, mode, variant)
  M.apply()
end

---Rejimni qo'lda o'zgartirish: system | dark | light.
---@param mode "system"|"dark"|"light"
function M.set_mode(mode)
  if mode ~= "system" and mode ~= "dark" and mode ~= "light" then
    return
  end

  local family, _, variant = parse_state()

  if mode == "system" then
    write_state(family, "system", "")
  else
    local target = variant
    if target == "" then
      target = families[family] and families[family][mode] or family
    else
      local vfamily, vmode = resolve(target)
      if vfamily ~= family or vmode ~= mode then
        target = families[family] and families[family][mode] or family
      end
    end
    write_state(family, mode, target)
  end

  M.apply()
end

---Portal signalida fon o'zgarganini qayta ishlash.
---@param bg "dark"|"light"
function M._on_portal_change(bg)
  if not M.ready then
    return
  end
  local _, mode = parse_state()
  if mode ~= "system" then
    return
  end

  M._pending_bg = bg
  if M._pending then
    return
  end

  M._pending = true
  vim.defer_fn(function()
    M._pending = false
    local new_bg = M._pending_bg
    M._pending_bg = nil
    if new_bg then
      M.apply(new_bg)
    end
  end, 100)
end

---gdbus monitor ishlamasa — har 5 sekundda portalni so'rab tekshirish.
function M._start_poll()
  if M._timer or M._stopping then
    return
  end

  local last = M.system_background()
  local timer = vim.uv.new_timer()
  M._timer = timer
  timer:start(0, 5000, vim.schedule_wrap(function()
    if M._stopping then
      return
    end
    local bg = M.system_background()
    if bg ~= last then
      last = bg
      M._on_portal_change(bg)
    end
  end))
end

---System tema o'zgarishlarini tinglash.
function M.watch_system()
  M.stop()
  M._stopping = false

  local buf = ""
  local job = vim.fn.jobstart({
    "gdbus",
    "monitor",
    "--session",
    "--dest",
    "org.freedesktop.portal.Desktop",
    "--object-path",
    "/org/freedesktop/portal/desktop",
  }, {
    stdout_buffered = false,
    on_stdout = function(_, data)
      if not data then
        return
      end

      buf = buf .. table.concat(data, "\n")
      local lines = vim.split(buf, "\n", { plain = true })
      buf = table.remove(lines) or ""

      for _, line in ipairs(lines) do
        if
          line:find("org.freedesktop.appearance", 1, true)
          and line:find("color-scheme", 1, true)
        then
          if line:find("uint32 1", 1, true) then
            M._on_portal_change("dark")
          elseif line:find("uint32 2", 1, true) then
            M._on_portal_change("light")
          end
        end
      end
    end,
    on_exit = function()
      M._job = nil
      if not M._stopping then
        M._start_poll()
      end
    end,
  })

  if job > 0 then
    M._job = job
  else
    M._start_poll()
  end
end

---Job/timerni to'xtatish (VimLeavePre).
function M.stop()
  M._stopping = true
  if M._job then
    pcall(vim.fn.jobstop, M._job)
    M._job = nil
  end
  if M._timer then
    M._timer:stop()
    M._timer:close()
    M._timer = nil
  end
end

---Startup sozlamalari.
function M.setup()
  -- LazyVim temani qo'llaguncha faqat fon rejimini tayyorlaymiz.
  vim.o.background = M.system_background()

  local family, mode = parse_state()
  M._status = family .. " · " .. mode

  local group = vim.api.nvim_create_augroup("PersistColorscheme", { clear = true })

  -- Qo'lda `:colorscheme ...` tanlovini saqlash. `ColorSchemePre` dan
  -- so'ralgan nomni olamiz: `:colorscheme catppuccin` aslida
  -- `catppuccin-mocha` ni o'rnatadi, lekin bizga oila nomi kerak.
  -- M.apply ichida M.applying = true bo'ladi, shuning uchun ichki
  -- qo'llash state'ni yozib yubormaydi.
  vim.api.nvim_create_autocmd("ColorSchemePre", {
    group = group,
    callback = function(args)
      M._requested = args.match
    end,
  })

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      if M.applying then
        M._requested = nil
        return
      end
      local name = M._requested or vim.g.colors_name
      M._requested = nil
      if not name then
        return
      end
      local family, mode, variant = resolve(name)
      write_state(family, mode, variant)
      -- Fon rejimini ham moslashtiramiz: masalan, qo'lda light variant
      -- tanlansa, vim.o.background ham light bo'lishi kerak.
      vim.schedule(function()
        M.apply()
      end)
    end,
  })

  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function()
      M.stop()
    end,
  })

  M.watch_system()

  local function user_command(name, fn, desc)
    pcall(vim.api.nvim_del_user_command, name)
    vim.api.nvim_create_user_command(name, fn, { desc = desc })
  end

  user_command("ThemeSystem", function()
    M.set_mode("system")
  end, "Tema system dark/light ga ergashsin (Noctalia/portal bilan sinxron)")

  user_command("ThemeDark", function()
    M.set_mode("dark")
  end, "Temaning dark variantini qotirish")

  user_command("ThemeLight", function()
    M.set_mode("light")
  end, "Temaning light variantini qotirish")
end

return M
