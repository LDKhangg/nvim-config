return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  config = function()
    local wk = require("which-key")

    -- helix: khung dọc nhỏ ở góc dưới phải, mỗi dòng 1 phím (đổi "modern" nếu muốn khung ngang)
    wk.setup({ preset = "helix" })

    -- Tên nhóm <leader>. Desc từng phím đặt ngay tại chỗ map (keymap.lua, plugins/*),
    -- không lặp lại ở đây để khỏi lệch nhau.
    wk.add({
      { "<leader>b", group = "buffers" },
      { "<leader>c", group = "code" },
      { "<leader>C", group = "go" },
      { "<leader>d", group = "debug" },
      { "<leader>f", group = "find" },
      { "<leader>g", group = "git" },
      { "<leader>l", group = "lsp" },
      { "<leader>m", group = "markdown/mindmap" },
      { "<leader>n", group = "notifications" },
      { "<leader>o", group = "terminal" },
      { "<leader>r", group = "run/reload" },
      { "<leader>s", group = "split" },
      { "<leader>t", group = "test" },
      { "<leader>x", group = "diagnostics" },
    })

    -- <leader>? xem phím riêng của buffer hiện tại (LSP, gitsigns, Go...)
    vim.keymap.set("n", "<leader>?", function()
      wk.show({ global = false })
    end, { desc = "Buffer keymaps (which-key)" })

    -- Phím của plugin không tự đặt desc
    wk.add({
      { "<C-h>", desc = "Window/tmux left" },
      { "<C-j>", desc = "Window/tmux down" },
      { "<C-k>", desc = "Window/tmux up" },
      { "<C-l>", desc = "Window/tmux right" },
      { "<C-Bslash>", desc = "Window/tmux previous" },
    })
  end,
}
