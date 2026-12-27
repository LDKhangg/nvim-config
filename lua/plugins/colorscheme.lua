return {
  {
    "rebelot/kanagawa.nvim",
    priority = 1000, -- Đảm bảo nó load trước các plugin khác
    lazy = false,    -- Load ngay khi mở Neovim
    config = function()
      require("kanagawa").setup({
        theme = "wave",       -- wave (tối, mặc định) | dragon (tối hơn, trầm) | lotus (sáng)
        background = {        -- theo vim.o.background
          dark = "wave",
          light = "lotus",
        },
        transparent = true,   -- true: dùng nền terminal (kitty theme Kanagawa cho khớp); false: nền thật của theme
        dimInactive = false,
        terminalColors = true,
        commentStyle = { italic = true },
        keywordStyle = { italic = true },
        statementStyle = { bold = true },
        colors = {
          theme = {
            -- cột số dòng / sign cùng màu nền với code, không tách khối riêng
            all = { ui = { bg_gutter = "none" } },
          },
        },
        overrides = function(colors)
          local theme = colors.theme
          return {
            -- Lệch 1 đơn vị so với nền kitty (#1f1f28) để kitty chỉnh opacity riêng cho nvim
            -- (transparent_background_colors trong kitty.conf). Đổi màu thì đổi cả hai nơi.
            Normal = { fg = theme.ui.fg, bg = "#1f1f29" },
            -- popup gợi ý (blink.cmp) dịu hơn, theo gợi ý trong README của kanagawa
            Pmenu = { fg = theme.ui.shade0, bg = theme.ui.bg_p1 },
            PmenuSel = { fg = "NONE", bg = theme.ui.bg_p2 },
            PmenuSbar = { bg = theme.ui.bg_m1 },
            PmenuThumb = { bg = theme.ui.bg_p2 },
            -- ngoặc cặp: tô cả ô nền cho dễ thấy (mặc định chỉ đổi chữ sang cam, trùng màu với Some/Ok)
            MatchParen = { fg = "#16161d", bg = "#ff9e3b", bold = true },
          }
        end,
      })

      -- kanagawa chọn bản theo vim.o.background qua bảng background ở trên (dark = wave, light = lotus).
      -- Ghi đè opt.background = "dark" trong lua/config/options.lua; về bản tối thì đổi lại "dark".
      vim.o.background = "dark"
      vim.cmd.colorscheme("kanagawa")
    end,
  },
}
