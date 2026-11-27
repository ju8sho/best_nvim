-- Tabbed terminal panel with clickable tabs and a "+" button in the terminal bar.
-- The "+" lives in the terminal window (winbar), not in the top bufferline.
local M = {}

local MIN_HEIGHT = 5
local STEP = 5

local last_term
local registered = {}

local function snacks()
  return require("snacks")
end

local function root()
  local ok, lazyvim = pcall(require, "lazyvim.util")
  if ok and lazyvim.root then
    return lazyvim.root()
  end
  return vim.fn.getcwd()
end

local function editor_height()
  return math.max(MIN_HEIGHT + 1, vim.o.lines - vim.o.cmdheight)
end

-- Terminal tab bar colors
vim.api.nvim_set_hl(0, "TermTab", { link = "TabLine" })
vim.api.nvim_set_hl(0, "TermTabActive", { link = "TabLineSel" })
vim.api.nvim_set_hl(0, "TermTabAdd", { link = "Function" })
vim.api.nvim_set_hl(0, "TermTabClose", { link = "DiagnosticError" })

local function term_info(term)
  if not term or not term.buf or not vim.api.nvim_buf_is_valid(term.buf) then
    return nil
  end
  return vim.b[term.buf].snacks_terminal
end

local function all_terms()
  local terms = snacks().terminal.list()
  table.sort(terms, function(a, b)
    local ai = term_info(a)
    local bi = term_info(b)
    return (ai and ai.id or 0) < (bi and bi.id or 0)
  end)
  return terms
end

local function find_by_buf(buf)
  for _, term in ipairs(snacks().terminal.list()) do
    if term.buf == buf then
      return term
    end
  end
end

local function sync_zoom(term)
  if term._zoomed and not (term._zoom_win and vim.api.nvim_win_is_valid(term._zoom_win)) then
    term._zoomed = false
    term._zoom_win = nil
  end
end

---Terminal whose split window or zoom window is currently focused.
local function current_term()
  local win = vim.api.nvim_get_current_win()
  for _, term in ipairs(all_terms()) do
    sync_zoom(term)
    if term.win == win or term._zoom_win == win then
      return term
    end
  end
end

---Visible terminal (split or zoom window) in the current tabpage.
local function visible_term()
  local tab = vim.api.nvim_get_current_tabpage()

  local function here(term)
    if term:win_valid() and vim.api.nvim_win_get_tabpage(term.win) == tab then
      return true
    end
    return term._zoom_win
      and vim.api.nvim_win_is_valid(term._zoom_win)
      and vim.api.nvim_win_get_tabpage(term._zoom_win) == tab
  end

  if last_term then
    sync_zoom(last_term)
    if here(last_term) then
      return last_term
    end
  end
  for _, term in ipairs(all_terms()) do
    sync_zoom(term)
    if here(term) then
      return term
    end
  end
end

local function tab_label(term)
  local info = term_info(term)
  local dir = info and info.cwd and vim.fn.fnamemodify(info.cwd, ":t") or ""
  if dir == "" then
    dir = "term"
  end
  local label = (" %d:%s "):format(info and info.id or 0, dir)
  return (label:gsub("%%", "%%%%"))
end

---One framed tab with a clickable body and a small clickable "×".
local function render_tab(term, active)
  local label = tab_label(term)
  local hl = active and "%#TermTabActive#" or "%#TermTab#"
  local open, mid, close
  if active then
    open, mid, close = "┏━●", "━", "┓"
  else
    open, mid, close = "╭─○", "─", "╮"
  end

  local select = ("%s%%%d@v:lua.__lazy_terminal_select@%s%s%s%%X"):format(hl, term.buf, open, label, mid)
  local x = ("%%#TermTabClose#%%%d@v:lua.__lazy_terminal_close@×%%X"):format(term.buf)
  local finish = ("%s%%%d@v:lua.__lazy_terminal_select@%s%%X"):format(hl, term.buf, close)
  return select .. x .. finish
end

---Build the terminal tab bar: first the clickable "+", then framed tabs.
local function render_winbar(active)
  local parts = {
    "%#TermTabAdd#%1@v:lua.__lazy_terminal_new@╭─ + ─╮%X",
  }
  for _, term in ipairs(all_terms()) do
    parts[#parts + 1] = render_tab(term, term == active)
  end
  return table.concat(parts, " ")
end

local function update_winbars()
  local active = current_term() or last_term
  local bar = render_winbar(active)
  for _, term in ipairs(all_terms()) do
    if term:valid() then
      pcall(function()
        vim.wo[term.win].winbar = bar
      end)
    end
    if term._zoom_win and vim.api.nvim_win_is_valid(term._zoom_win) then
      pcall(function()
        vim.wo[term._zoom_win].winbar = bar
      end)
    end
  end
end

---Show only this terminal in the panel, preserving the panel height.
local function show_only(term, height)
  for _, other in ipairs(all_terms()) do
    if other ~= term and other:valid() then
      other:hide()
    end
  end

  if not term:valid() then
    if height then
      term.opts.height = height
    end
    term:show()
  end

  if term:valid() then
    if height then
      pcall(vim.api.nvim_win_set_height, term.win, math.max(MIN_HEIGHT, height))
    end
    vim.api.nvim_set_current_win(term.win)
    vim.cmd("startinsert")
  end

  update_winbars()
end

---Coordinates for the full-screen terminal window.
local function zoom_window_config()
  return {
    relative = "editor",
    row = 0,
    col = 0,
    width = vim.o.columns,
    height = vim.o.lines,
    style = "minimal",
    border = "none",
    zindex = 60,
    focusable = true,
  }
end

---Open the same terminal buffer in a full-screen floating window.
local function open_zoom(term)
  sync_zoom(term)
  if term._zoomed then
    return
  end

  if not term:valid() then
    term:show()
  end
  if not term:valid() then
    return
  end

  local win = vim.api.nvim_open_win(term.buf, true, zoom_window_config())
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].foldcolumn = "0"
  vim.wo[win].winblend = 0

  term._zoom_win = win
  term._zoomed = true

  vim.api.nvim_create_autocmd("WinClosed", {
    pattern = tostring(win),
    once = true,
    callback = function()
      for _, t in ipairs(snacks().terminal.list()) do
        if t._zoom_win == win then
          t._zoom_win = nil
          t._zoomed = false
        end
      end
      update_winbars()
    end,
  })

  vim.cmd("startinsert")
  update_winbars()
end

---Close the zoom window and return to the tabbed terminal panel.
local function close_zoom(term, focus)
  local win = term._zoom_win
  term._zoom_win = nil
  term._zoomed = false

  if win and vim.api.nvim_win_is_valid(win) then
    pcall(vim.api.nvim_win_close, win, true)
  end

  if focus and term:buf_valid() then
    show_only(term)
  else
    update_winbars()
  end
end

---Close the terminal ourselves so a zoomed terminal can always be restored.
---@param term snacks.terminal
local function register_close(term)
  local buf = term.buf
  if not buf or registered[buf] then
    return
  end
  registered[buf] = true

  vim.api.nvim_create_autocmd("TermClose", {
    buffer = buf,
    once = true,
    callback = function()
      registered[buf] = nil
      if term._closing then
        update_winbars()
        return
      end
      local was_active = last_term == term
      sync_zoom(term)
      if term._zoomed then
        close_zoom(term, false)
      end

      local status = vim.v.event.status
      if status and status ~= 0 then
        snacks().notify.error(("Terminal exited with code %d.\nCheck for any errors."):format(status))
        update_winbars()
        return
      end

      vim.schedule(function()
        if term:buf_valid() then
          pcall(function()
            term:close()
          end)
        end

        if was_active then
          last_term = nil
          local next_term = all_terms()[1]
          if next_term then
            M.select(next_term.buf)
            return
          end
        end
        update_winbars()
      end)
    end,
  })
end

local function get(cwd, count)
  local opts = {
    cwd = cwd or root(),
    auto_close = false, -- handled by register_close so zoom can be undone
  }
  if count then
    opts.count = count
  end
  local term, created = snacks().terminal.get(nil, opts)
  if term then
    register_close(term)
  end
  return term, created
end

---Find a free terminal number for this project.
local function next_count(cwd)
  local count = 1
  while true do
    local term = snacks().terminal.get(nil, { cwd = cwd, count = count, create = false })
    if not term or not term:buf_valid() then
      return count
    end
    count = count + 1
  end
end

---Open a brand-new terminal tab in the terminal panel.
---@param opts? { cwd?: string }
function M.new(opts)
  opts = opts or {}
  local cwd = opts.cwd or root()

  local active = current_term() or visible_term()
  local height = active and active:valid() and vim.api.nvim_win_get_height(active.win) or nil

  local term = get(cwd, next_count(cwd))
  last_term = term
  if not term then
    return
  end
  if height then
    term.opts.height = height
  end
  M.select(term.buf)
end

---Switch to a terminal tab by buffer number.
---@param buf number
function M.select(buf)
  local term = find_by_buf(buf)
  if not term then
    return
  end
  last_term = term

  -- If the full-screen terminal is open, switch the floated buffer.
  local zoomed
  for _, t in ipairs(all_terms()) do
    sync_zoom(t)
    if t._zoomed then
      zoomed = t
      break
    end
  end

  if zoomed then
    local zwin = zoomed._zoom_win
    if zoomed ~= term then
      zoomed._zoom_win = nil
      zoomed._zoomed = false
      term._zoom_win = zwin
      term._zoomed = true
      pcall(vim.api.nvim_win_set_buf, zwin, term.buf)
    end
    vim.api.nvim_set_current_win(zwin)
    vim.cmd("startinsert")
    update_winbars()
    return
  end

  local active = current_term() or visible_term()
  local height = active and active:valid() and vim.api.nvim_win_get_height(active.win) or nil
  show_only(term, height)
end

---Switch to the next terminal tab.
function M.next_tab()
  local terms = all_terms()
  if #terms == 0 then
    return
  end
  local current = current_term() or visible_term()
  local idx = 0
  for i, term in ipairs(terms) do
    if term == current then
      idx = i
      break
    end
  end
  local next_term = terms[idx % #terms + 1]
  if next_term then
    M.select(next_term.buf)
  end
end

---Switch to the previous terminal tab.
function M.prev_tab()
  local terms = all_terms()
  if #terms == 0 then
    return
  end
  local current = current_term() or visible_term()
  local idx = 1
  for i, term in ipairs(terms) do
    if term == current then
      idx = i
      break
    end
  end
  local prev_term = terms[(idx - 2) % #terms + 1]
  if prev_term then
    M.select(prev_term.buf)
  end
end

---Switch to a terminal tab by its number (the number shown in the tab).
---@param index number
function M.select_index(index)
  for _, term in ipairs(all_terms()) do
    local info = term_info(term)
    if info and info.id == index then
      M.select(term.buf)
      return
    end
  end
end

---Close a terminal tab by buffer number.
---@param buf number
function M.close_tab(buf)
  local term = find_by_buf(buf)
  if not term then
    return
  end

  local was_active = last_term == term
  sync_zoom(term)
  if term._zoomed and term._zoom_win and vim.api.nvim_win_is_valid(term._zoom_win) then
    local win = term._zoom_win
    term._zoom_win = nil
    term._zoomed = false
    pcall(vim.api.nvim_win_close, win, true)
  end

  term._closing = true
  if term:buf_valid() then
    pcall(function()
      term:close()
    end)
  end

  if was_active then
    last_term = nil
    local next_term = all_terms()[1]
    if next_term then
      vim.schedule(function()
        M.select(next_term.buf)
      end)
      return
    end
  end
  update_winbars()
end

---Close the active terminal tab.
function M.close_current()
  local term = current_term() or visible_term()
  if term then
    M.close_tab(term.buf)
  end
end

---Open or hide the terminal panel.
---@param opts? { cwd?: string }
function M.toggle(opts)
  opts = opts or {}
  local term = current_term() or visible_term()
  if term then
    last_term = term
    sync_zoom(term)
    if term._zoomed then
      close_zoom(term, false)
    end
    if term:valid() then
      term:hide()
    end
    update_winbars()
    return
  end

  term = last_term
  if term and term:buf_valid() then
    M.select(term.buf)
  else
    term = get(opts.cwd)
    last_term = term
    if term then
      M.select(term.buf)
    end
  end
end

---Focus the terminal. If already focused, hide it.
function M.focus()
  local term = current_term()
  if term then
    last_term = term
    sync_zoom(term)
    if term._zoomed then
      close_zoom(term, false)
    end
    if term:valid() then
      term:hide()
    end
    update_winbars()
    return
  end

  term = visible_term()
  if term then
    last_term = term
    sync_zoom(term)
    if term._zoomed and term._zoom_win and vim.api.nvim_win_is_valid(term._zoom_win) then
      vim.api.nvim_set_current_win(term._zoom_win)
      vim.cmd("startinsert")
    elseif term:valid() then
      vim.api.nvim_set_current_win(term.win)
      vim.cmd("startinsert")
    end
    update_winbars()
    return
  end

  term = last_term
  if term and term:buf_valid() then
    M.select(term.buf)
  else
    term = get()
    last_term = term
    if term then
      M.select(term.buf)
    end
  end
end

---Zoom the terminal: full screen <-> tabbed panel.
function M.zoom_toggle()
  local term = current_term() or visible_term()
  if term then
    last_term = term
    sync_zoom(term)
    if term._zoomed then
      close_zoom(term, true)
    else
      open_zoom(term)
    end
    return
  end

  term = last_term
  if not (term and term:buf_valid()) then
    term = get()
  end
  last_term = term
  if term then
    open_zoom(term)
  end
end

---Hide the terminal from its own buffer (q, Ctrl+/ inside the terminal).
function M.close()
  local term = current_term() or visible_term()
  if not term then
    return
  end
  last_term = term
  sync_zoom(term)
  if term._zoomed then
    close_zoom(term, false)
  end
  if term:valid() then
    term:hide()
  end
  update_winbars()
end

---Make the terminal bigger/smaller. When zoomed, Alt+Down restores the panel.
---When the current window is not a terminal, resize the current split instead.
---@param delta number rows to add (positive) or remove (negative)
function M.resize(delta)
  local term = current_term()
  if not term then
    pcall(vim.cmd, (delta > 0 and "resize +" or "resize -") .. math.abs(delta))
    return
  end

  last_term = term
  sync_zoom(term)
  if term._zoomed then
    if delta < 0 then
      close_zoom(term, true)
    end
    return
  end

  local height = vim.api.nvim_win_get_height(term.win)
  local new = math.max(MIN_HEIGHT, math.min(height + delta, editor_height()))
  if vim.api.nvim_win_get_config(term.win).zindex then
    term.opts.height = new
    term:update()
  else
    pcall(vim.api.nvim_win_set_height, term.win, new)
  end
  term.opts.height = new
end

-- Keep the zoomed terminal full-screen when the editor is resized.
vim.api.nvim_create_autocmd("VimResized", {
  group = vim.api.nvim_create_augroup("TerminalZoomResize", { clear = true }),
  callback = function()
    for _, term in ipairs(all_terms()) do
      sync_zoom(term)
      if term._zoomed and term._zoom_win and vim.api.nvim_win_is_valid(term._zoom_win) then
        pcall(vim.api.nvim_win_set_config, term._zoom_win, zoom_window_config())
      end
    end
  end,
})

-- Keep the active tab in sync when the user moves between terminal windows.
vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
  group = vim.api.nvim_create_augroup("TerminalTabs", { clear = true }),
  callback = function()
    local term = current_term()
    if term then
      last_term = term
      update_winbars()
    end
  end,
})

-- Click handlers for the winbar.
_G.__lazy_terminal_new = function()
  M.new()
end
_G.__lazy_terminal_select = function(buf)
  M.select(tonumber(buf))
end
_G.__lazy_terminal_close = function(buf)
  M.close_tab(tonumber(buf))
end

-- Terminal background adaptation: match editor background when terminal opens.
vim.api.nvim_create_autocmd("TermOpen", {
  group = vim.api.nvim_create_augroup("TerminalBackground", { clear = true }),
  callback = function(args)
    local buf = args.buf
    -- Only apply to snacks terminals
    if vim.b[buf].snacks_terminal then
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(buf) then
          vim.wo.winhl = "Normal:Normal,NormalNC:NormalNC,SignColumn:SignColumn"
        end
      end)
    end
  end,
})

M.step = STEP
M.min_height = MIN_HEIGHT

return M
