return {
  "romgrk/barbar.nvim",
  dependencies = "nvim-tree/nvim-web-devicons",
  init = function()
    vim.g.barbar_auto_setup = false
  end,
  opts = {
    animation = false,
    auto_hide = false,
    tabpages = false,
    clickable = true,
    maximum_length = 12,
    minimum_length = 0,
    maximum_padding = 1,
    minimum_padding = 0,
    hide = { extensions = true, inactive = false },
    icons = {
      separator = { left = "▎", right = "" },
      separator_at_end = false,
      filetype = { enabled = true, custom_colors = false },
      button = "×",
      modified = { button = "●" },
      pinned = { button = "", filename = true },
    },
    sidebar_filetypes = {
      -- phần chừa trên cột snacks explorer (cửa sổ khung của sidebar): nhãn có icon, căn giữa
      snacks_layout_box = { event = "BufHidden", text = "󰙅  Explorer", align = "center" },
      undotree = { text = "󰕌  Undo", align = "center" },
    },
    letters = "asdfjkl;ghnmxcvbziowerutyqpASDFJKLGHNMXCVBZIOWERUTYQP",
  },
}
