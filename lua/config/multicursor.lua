-- Multicursor kiểu Ctrl+D của VSCode, dùng multicursor có sẵn của Neovim 0.13 (:h multicursor).
-- Không cần plugin. Con trỏ phụ là extmark trong namespace "nvim.multicursor".
--
--   <C-n>  normal: lấy từ dưới con trỏ; mỗi lần bấm thêm 1 con trỏ ở chỗ khớp kế tiếp
--          visual: như trên nhưng tìm đúng đoạn đang bôi đen
--   <M-n>  đặt con trỏ ở MỌI chỗ khớp trong buffer
--   <Esc>  xoá hết con trỏ phụ (CTRL-L mặc định đã bị vim-tmux-navigator chiếm)
--
-- Đặt xong thì sửa đồng loạt:
--   cgn    đổi đúng chỗ khớp ở mỗi con trỏ (giống gõ đè sau Ctrl+D)
--   i/a/A  gõ chèn ở mỗi con trỏ; u hoàn tác cả loạt một lần
-- Có sẵn của nvim: Q bật/tắt con trỏ tại chỗ, ]C/[C nhảy giữa các con trỏ, gQ khôi phục.

local M = {}

local ns = vim.api.nvim_create_namespace("nvim.multicursor")

local function has_cursors()
  return #vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, { limit = 1 }) > 0
end

-- Thêm con trỏ phụ ở vị trí con trỏ chính (trùng chỗ thì nvim tự bỏ qua).
local function mark_primary()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  vim.api.nvim_buf_set_extmark(0, ns, row - 1, col, {})
end

-- Đoạn đang bôi đen (một dòng) hoặc từ dưới con trỏ, thành pattern tìm chính xác.
local function pattern_from(mode)
  if mode == "x" then
    local s, e = vim.fn.getpos("v"), vim.fn.getpos(".")
    if s[2] ~= e[2] then
      vim.notify("Multicursor: chỉ hỗ trợ bôi đen trên một dòng", vim.log.levels.WARN)
      return
    end
    local text = table.concat(vim.fn.getregion(s, e, { type = vim.fn.mode() }), "\n")
    -- Về normal và đặt con trỏ ở đầu đoạn bôi đen.
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
    vim.api.nvim_win_set_cursor(0, { s[2], math.min(s[3], e[3]) - 1 })
    return "\\V" .. vim.fn.escape(text, "\\")
  end
  local word = vim.fn.expand("<cword>")
  if word == "" then return end
  -- Về đầu từ để chỗ khớp đầu tiên đúng là từ này.
  vim.cmd("normal! viwo\27")
  return "\\V\\<" .. vim.fn.escape(word, "\\") .. "\\>"
end

-- Chọn tiếp chỗ khớp kế tiếp (Ctrl+D).
function M.add_next(mode)
  if not has_cursors() or mode == "x" then
    local pat = pattern_from(mode)
    if not pat then return end
    vim.fn.setreg("/", pat)
    vim.o.hlsearch = true
  end
  local before = vim.api.nvim_win_get_cursor(0)
  mark_primary()
  local ok = pcall(vim.cmd, "silent keepjumps normal! n")
  local now = vim.api.nvim_win_get_cursor(0)
  -- Không còn chỗ khớp mới: n quay lại chỗ đã có con trỏ.
  local hit = vim.api.nvim_buf_get_extmarks(0, ns, { now[1] - 1, now[2] }, { now[1] - 1, now[2] }, {})
  if not ok or (now[1] == before[1] and now[2] == before[2]) or #hit > 0 then
    vim.notify("Multicursor: đã chọn hết chỗ khớp", vim.log.levels.INFO)
  end
end

-- Con trỏ ở mọi chỗ khớp; con trỏ chính giữ ở chỗ khớp hiện tại.
function M.add_all(mode)
  local pat = pattern_from(mode)
  if not pat then return end
  vim.fn.setreg("/", pat)
  vim.o.hlsearch = true
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local n = 0
  for _, m in ipairs(vim.fn.matchbufline("%", pat, 1, "$")) do
    if not (m.lnum == row and m.byteidx == col) then
      vim.api.nvim_buf_set_extmark(0, ns, m.lnum - 1, m.byteidx, {})
    end
    n = n + 1
  end
  vim.notify(("Multicursor: %d chỗ khớp"):format(n), vim.log.levels.INFO)
end

function M.clear()
  vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
end

function M.setup()
  local set = vim.keymap.set
  set("n", "<C-n>", function() M.add_next("n") end, { desc = "Multicursor: thêm chỗ khớp kế tiếp" })
  set("x", "<C-n>", function() M.add_next("x") end, { desc = "Multicursor: thêm chỗ khớp kế tiếp" })
  set("n", "<M-n>", function() M.add_all("n") end, { desc = "Multicursor: mọi chỗ khớp" })
  set("x", "<M-n>", function() M.add_all("x") end, { desc = "Multicursor: mọi chỗ khớp" })
  -- Esc: xoá con trỏ phụ (nếu có) + tắt highlight tìm kiếm, thay cho mapping Esc cũ.
  set("n", "<Esc>", function()
    if has_cursors() then M.clear() end
    vim.cmd("nohlsearch")
  end, { desc = "Clear multicursors + search highlights" })
end

return M
