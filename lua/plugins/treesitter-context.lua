-- Ghim dòng fn/impl/while/match đang đứng trong lên đầu cửa sổ khi cuộn qua nó.
-- [x : nhảy lên dòng đang ghim (Ctrl-o quay lại)
return {
  "nvim-treesitter/nvim-treesitter-context",
  event = { "BufReadPost", "BufNewFile" },
  opts = {
    max_lines = 3, -- tối đa 3 dòng, lồng sâu hơn thì bỏ dòng ngoài cùng
    multiline_threshold = 1, -- khai báo dài nhiều dòng chỉ ghim dòng đầu
  },
  keys = {
    {
      "[x",
      function()
        require("treesitter-context").go_to_context(vim.v.count1)
      end,
      desc = "Jump to context",
    },
  },
}
