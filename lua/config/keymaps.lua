-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local terminal = require("config.terminal")
local theme = require("config.theme")

-- Colorscheme picker: curated list + live preview on hover.
-- Hover qilganda tema darhol qo'llanadi (state yozilmaydi);
-- Esc bilan chiqilsa oldingi tema tiklanadi.
vim.keymap.set("n", "<leader>uC", function()
  local theme = require("config.theme")
  local confirmed = false

  require("snacks").picker.pick({
    finder = function()
      return theme.picker_items()
    end,
    -- Matn item.text bilan aynan bir xil bo'lishi kerak: Snacks match
    -- pozitsiyalarini shu satrga qarab qo'yadi.
    format = function(item)
      local ret = {}
      local prefix = item.text:sub(1, item.name_start - 1)
      local name = item.text:sub(item.name_start, item.name_end)
      local rest = item.text:sub(item.name_end + 1)
      ret[#ret + 1] = { prefix, "SnacksPickerMatch" }
      ret[#ret + 1] = {
        name,
        item.current and "SnacksPickerBold" or (item.is_family and "SnacksPickerDirectory" or "SnacksPickerFile"),
      }
      ret[#ret + 1] = { rest, "SnacksPickerComment" }
      return ret
    end,
    -- Alohida preview oynasi kerak emas — butun UI ranglari o'zgaradi.
    preview = "none",
    on_change = function(_, item)
      if item and item.value then
        theme.preview(item.value)
      end
    end,
    on_close = function()
      if not confirmed then
        theme.cancel_preview()
      end
    end,
    confirm = function(picker, item)
      confirmed = true
      picker:close()
      if item and item.value then
        vim.schedule(function()
          theme.select(item.value)
        end)
      end
    end,
    title = "Colorschemes",
    layout = { preset = "vertical" },
  })
end, { desc = "Colorschemes" })

-- Terminal (normal LazyVim split; Alt+Z zooms it)
vim.keymap.set("n", "<leader>ft", function()
  terminal.toggle()
end, { desc = "Terminal (Root Dir)" })
vim.keymap.set("n", "<leader>fT", function()
  terminal.toggle({ cwd = vim.fn.getcwd() })
end, { desc = "Terminal (cwd)" })

vim.keymap.set({ "n", "t" }, "<C-/>", function()
  terminal.focus()
end, { desc = "Terminal toggle" })
vim.keymap.set({ "n", "t" }, "<C-_>", function()
  terminal.focus()
end, { desc = "Terminal toggle" })

-- Zoom terminal: full screen <-> previous size
vim.keymap.set("n", "<M-z>", function()
  terminal.zoom_toggle()
end, { desc = "Terminal zoom" })

-- Move between terminal tabs
vim.keymap.set("n", "<M-Left>", function()
  terminal.prev_tab()
end, { desc = "Previous Terminal Tab" })
vim.keymap.set("n", "<M-Right>", function()
  terminal.next_tab()
end, { desc = "Next Terminal Tab" })

-- Resize terminal (or the current split when not in a terminal)
vim.keymap.set("n", "<M-Up>", function()
  terminal.resize(terminal.step)
end, { desc = "Terminal taller" })
vim.keymap.set("n", "<M-Down>", function()
  terminal.resize(-terminal.step)
end, { desc = "Terminal shorter" })

-- Inside the terminal buffer, Alt+Z / Alt+Up / Alt+Down must also work while typing.
-- q and Ctrl+/ are overridden after Snacks has installed its own buffer mappings.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "snacks_terminal",
  callback = function(ev)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then
        return
      end
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
      end
      map({ "n", "t" }, "<M-z>", function()
        terminal.zoom_toggle()
      end, "Terminal zoom")
      map({ "n", "t" }, "<M-Up>", function()
        terminal.resize(terminal.step)
      end, "Terminal taller")
      map({ "n", "t" }, "<M-Down>", function()
        terminal.resize(-terminal.step)
      end, "Terminal shorter")
      -- Vim-style resize keys inside the terminal
      map({ "n", "t" }, "<M-k>", function()
        terminal.resize(terminal.step)
      end, "Terminal taller")
      map({ "n", "t" }, "<M-j>", function()
        terminal.resize(-terminal.step)
      end, "Terminal shorter")
      -- Move between terminal tabs
      map({ "n", "t" }, "<M-Left>", function()
        terminal.prev_tab()
      end, "Previous Terminal Tab")
      map({ "n", "t" }, "<M-Right>", function()
        terminal.next_tab()
      end, "Next Terminal Tab")
      for i = 1, 9 do
        map({ "n", "t" }, "<M-" .. i .. ">", function()
          terminal.select_index(i)
        end, "Terminal Tab " .. i)
      end
      map({ "n", "t" }, "<M-x>", function()
        terminal.close_current()
      end, "Close Terminal Tab")
      map("n", "q", function()
        terminal.close()
      end, "Hide Terminal")
      map("t", "<C-/>", function()
        terminal.close()
      end, "Hide Terminal")
      map("t", "<C-_>", function()
        terminal.close()
      end, "Hide Terminal")
    end)
  end,
})
