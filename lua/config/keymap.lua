vim.g.mapleader = " "

local keymap = vim.keymap -- for conciseness
local set = keymap.set

set("i", "jk", "<ESC>", { desc = "Exit insert mode with jk" })

-- J/K thay Alt+j/k: tmux bind -n M-j/M-k nuốt phím Alt trước khi tới nvim.
-- Đánh đổi: mất J (nối dòng) và K (keywordprg) trong visual mode.
set("x", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down", silent = true })
set("x", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up", silent = true })

-- Esc ở normal mode xóa highlight search (thay <leader>nh) + xoá multicursor:
-- mapping nằm trong lua/config/multicursor.lua

-- Xóa KHÔNG ghi clipboard: d/dd/D/x/X/c/C/s chỉ xóa (black hole register "_),
-- nên p luôn dán đúng thứ vừa copy (y trong nvim, hoặc copy từ web/app khác).
-- Muốn cut thật (xóa + giữ để dán) thì dùng M: Mw, MM (cả dòng), visual M.
-- Đánh đổi: mất motion M (nhảy giữa màn hình) — ít dùng.
set({ "n", "x" }, "d", '"_d', { desc = "Delete (no yank)" })
set("n", "D", '"_D', { desc = "Delete to EOL (no yank)" })
set({ "n", "x" }, "x", '"_x', { desc = "Delete char (no yank)" })
set("n", "X", '"_X', { desc = "Delete char before (no yank)" })
set({ "n", "x" }, "c", '"_c', { desc = "Change (no yank)" })
set("n", "C", '"_C', { desc = "Change to EOL (no yank)" })
set("n", "s", '"_s', { desc = "Substitute char (no yank)" })
-- visual p (dán đè không mất clipboard) nằm trong lua/plugins/yanky.lua
set({ "n", "x" }, "M", "d", { desc = "Cut (delete + yank)" })
set("n", "MM", "dd", { desc = "Cut line" })

-- window management
set("n", "<leader>sv", "<C-w>v", { desc = "Split window vertically" }) -- split window vertically
set("n", "<leader>sh", "<C-w>s", { desc = "Split window horizontally" }) -- split window horizontally
set("n", "<leader>se", "<C-w>=", { desc = "Make splits equal size" }) -- make split windows equal width & height
set("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close current split" }) -- close current split window


set("n", "<leader>e", function() Snacks.explorer() end, { desc = "Toggle file explorer" })
-- NOTE: phím Telescope (ff/fa/fg/fr/fc) nằm gọn trong lua/plugins/telescope.lua,
-- không map ở đây để tránh đè nhau.

-- barbar
set("n", "<Tab>", "<Cmd>BufferNext<CR>", { desc = "Next buffer" })
set("n", "<S-Tab>", "<Cmd>BufferPrevious<CR>", { desc = "Previous buffer" })
set("n", "<A-<>", "<Cmd>BufferMovePrevious<CR>", { desc = "Move buffer left" })
set("n", "<A->>", "<Cmd>BufferMoveNext<CR>", { desc = "Move buffer right" })
set("n", "<A-p>", "<Cmd>BufferPin<CR>", { desc = "Pin buffer" })
set("n", "<A-c>", "<Cmd>BufferClose<CR>", { desc = "Close buffer" })
set("n", "<C-p>", "<Cmd>BufferPick<CR>", { desc = "Pick buffer" })

-- close buffer: <leader>bd (<leader>x thuộc nhóm diagnostics, để chung bị đè)
set("n", "<leader>bd", "<Cmd>BufferClose<CR>", { desc = "Close buffer" })
set("n", "<leader>bm", "<Cmd>BufferMoveNext<CR>", { desc = "Move buffer right" })
set("n", "<leader>bM", "<Cmd>BufferMovePrevious<CR>", { desc = "Move buffer left" })
set("n", "<leader>bc", "<Cmd>BufferCloseAllButCurrentOrPinned<CR>", { desc = "Close all but current/pinned" })
set("n", "<leader>bo", "<Cmd>BufferCloseAllButCurrent<CR>", { desc = "Close others" })
set("n", "<leader>bh", "<Cmd>BufferCloseBuffersLeft<CR>", { desc = "Close left" })
set("n", "<leader>br", "<Cmd>BufferCloseBuffersRight<CR>", { desc = "Close right" })
set("n", "<leader>bi", "<Cmd>BufferPin<CR>", { desc = "Pin buffer" })
set("n", "<leader>bb", "<Cmd>BufferPick<CR>", { desc = "Pick buffer" })
set("n", "<leader>bl", "<Cmd>BufferLast<CR>", { desc = "Last buffer" })

for i = 1, 9 do
  set("n", "<leader>b" .. i, "<Cmd>BufferGoto " .. i .. "<CR>", { desc = "Buffer " .. i })
end
set("n", "<leader>b0", "<Cmd>BufferLast<CR>", { desc = "Last buffer" })

set("n", "<leader>w", ":w<CR>", { desc = "Save file" })
-- <leader>q đóng buffer (tab barbar), KHÔNG bao giờ thoát nvim (thoát bằng :qa).
-- - Đang ở cửa sổ phụ (explorer, terminal, help, quickfix...): đóng cửa sổ đó.
-- - Đang ở file: BufferClose; hết file thì mở dashboard thay vì để [No Name].
local function close_buffer()
  if vim.bo.filetype == "snacks_dashboard" then
    return -- đã hết file, giữ dashboard
  end
  if vim.bo.buftype ~= "" then
    if #vim.api.nvim_list_wins() > 1 then
      vim.cmd("close")
    end
    return
  end
  vim.cmd("BufferClose")
  local has_file = vim.iter(vim.api.nvim_list_bufs()):any(function(b)
    return vim.bo[b].buflisted and vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) ~= ""
  end)
  if not has_file and vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) == "" then
    Snacks.dashboard()
  end
end
set("n", "<leader>q", close_buffer, { desc = "Close buffer (never quits)" })
-- NOTE: C-h/j/k/l (normal mode) do vim-tmux-navigator giữ
-- (xem lua/plugins/nvim-tmux-navigator.lua), không map :wincmd ở đây.
set({ "n", "v" }, "<leader>fm", function()
  require("conform").format()
end, { desc = "Format file" })

-- Go/Agent: reload sau khi AI sửa file ngoài nvim (go.mod, thêm file, rename)
-- <leader>rr = checktime (reload buffer) + restart LSP (xóa lỗi ảo)
-- <leader>lr = restart LSP nhẹ (không reload buffer)
-- NOTE: config dùng vim.lsp.config/enable (0.11+) nên nvim-lspconfig không còn
-- tạo lệnh :LspRestart nữa (E492) — restart bằng API builtin thay thế.
local function restart_buffer_lsp()
  local bufnr = vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = bufnr })
  if #clients == 0 then
    vim.notify("No LSP client attached, thử gắn lại", vim.log.levels.WARN)
    if vim.api.nvim_buf_get_name(bufnr) ~= "" and not vim.bo[bufnr].modified then
      vim.cmd("edit")
    end
    return false
  end
  -- Xóa diagnostic đang hiển thị ngay (Neovim không tự xóa khi client stop).
  vim.diagnostic.reset(nil, bufnr)
  for _, c in ipairs(clients) do
    c:stop(true)
  end
  -- Chờ gopls cũ thoát hẳn rồi mới :edit start lại.
  -- Không chờ = 2 gopls giẫm nhau, con zombie giữ diagnostic cũ.
  vim.defer_fn(function()
    if vim.api.nvim_buf_is_valid(bufnr) then
      vim.api.nvim_buf_call(bufnr, function()
        vim.cmd("edit")
      end)
    end
  end, 500)
  return true
end

set("n", "<leader>rr", function()
  vim.cmd("checktime")
  if restart_buffer_lsp() then
    vim.notify("Reloaded + LSP restarted", vim.log.levels.INFO)
  end
end, { desc = "Reload files + restart LSP (after Agent)" })
set("n", "<leader>lr", restart_buffer_lsp, { desc = "Restart LSP" })

-- terminal: <leader>ot/ov/of và jk (ẩn terminal) nằm trong lua/plugins/snacks.lua
-- điều hướng cửa sổ khi đang trong terminal mode
set("t", "<C-h>", "<Cmd>wincmd h<CR>", { desc = "Window left" })
set("t", "<C-j>", "<Cmd>wincmd j<CR>", { desc = "Window down" })
set("t", "<C-k>", "<Cmd>wincmd k<CR>", { desc = "Window up" })
set("t", "<C-l>", "<Cmd>wincmd l<CR>", { desc = "Window right" })

-- DAP (nvim-dap + nvim-dap-go)
set("n", "<leader>dt", function()
  require("dap-go").debug_test()
end, { desc = "Debug nearest test" })
set("n", "<leader>dT", function()
  require("dap-go").debug_last_test()
end, { desc = "Debug last test" })
set("n", "<leader>dc", function()
  require("dap").continue()
end, { desc = "Continue" })
set("n", "<leader>db", function()
  require("dap").toggle_breakpoint()
end, { desc = "Toggle breakpoint" })
set("n", "<leader>do", function()
  require("dap").step_over()
end, { desc = "Step over" })
set("n", "<leader>di", function()
  require("dap").step_into()
end, { desc = "Step into" })
set("n", "<leader>dO", function()
  require("dap").step_out()
end, { desc = "Step out" })
set("n", "<leader>dB", function()
  require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, { desc = "Conditional breakpoint" })
set("n", "<leader>dq", function()
  require("dap").terminate()
end, { desc = "Terminate debug" })
set("n", "<leader>du", function()
    require("dapui").toggle()
  end, { desc = "Toggle DAP UI" })
