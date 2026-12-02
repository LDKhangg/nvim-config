return {
  "dhruvasagar/vim-table-mode",
  ft = { "markdown", "vimwiki" },
  init = function()
    -- Không dùng phím tắt nào của table-mode: chỉ cần tự bật khi mở markdown (autocmd bên dưới)
    vim.g.table_mode_disable_mappings = 1
    vim.g.table_mode_disable_tableize_mappings = 1
  end,
  config = function()
    vim.g.table_mode_corner = "|"
    vim.g.table_mode_syntax = 1
    -- Tự động bật Table Mode khi mở file markdown
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "markdown", "vimwiki" },
      callback = function()
        vim.cmd("TableModeEnable")
      end,
    })
  end,
}
