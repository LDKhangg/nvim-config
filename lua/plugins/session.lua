return {
  "rmagatti/auto-session",
  config = function()
    require("auto-session").setup({
      suppressed_dirs = { "~/", "/", "~/Downloads", "/tmp" }, -- không lưu/restore session ở thư mục ồn ào (vd ~ gây lỗi restore)
      pre_save_cmds = {
        -- Đóng snacks explorer trước khi lưu: cửa sổ picker không restore được từ session
        "lua for _, p in ipairs(Snacks.picker.get({ source = 'explorer' })) do p:close() end",
        -- Xóa buffer neo-tree còn sót trong session cũ (neo-tree đã gỡ, buffer này mở lại thành rác/E95)
        "lua for _, b in ipairs(vim.api.nvim_list_bufs()) do if vim.fn.bufname(b):match('^neo%-tree') then pcall(vim.api.nvim_buf_delete, b, { force = true }) end end",
        -- Xóa buffer trống không tên ([No Name]) trước khi lưu session
        "lua for _, b in ipairs(vim.api.nvim_list_bufs()) do if vim.api.nvim_buf_is_valid(b) and vim.bo[b].buftype == '' and vim.fn.bufname(b) == '' and not vim.bo[b].modified then pcall(vim.api.nvim_buf_delete, b, {}) end end",
      },
      post_restore_cmds = {
        -- Session cũ có thể chứa `tcd ~/Dev` / `lcd` (do neo-tree đổi root) làm Telescope tìm ngoài project.
        -- Sau khi restore, ép mọi tab/window về cwd gốc của session (dòng `cd` của session).
        function()
          local root = vim.fn.getcwd(-1, -1)
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            vim.api.nvim_win_call(win, function()
              if vim.fn.getcwd() ~= root then vim.cmd("lcd " .. vim.fn.fnameescape(root)) end
            end)
          end
        end,
      },
    })
  end,
}
