return {
  "gbprod/yanky.nvim",
  event = "VeryLazy",
  dependencies = { "nvim-telescope/telescope.nvim" },
  keys = {
    { "<leader>fy", "<cmd>YankyRingHistory<CR>", desc = "Yank history" },
  },
  config = function()
    require("yanky").setup({
      ring = {
        history_length = 100,
        storage = "shada",
        sync_with_numbered_registers = true,
        cancel_event = "update",
        ignore_registers = { "_" },
      },
      picker = {
        select = { "telescope" },
        telescope = {
          mappings = {
            default = require("yanky.telescope.mapping").put("p"),
            i = {
              ["<c-p>"] = require("yanky.telescope.mapping").put("p"),
              ["<c-n>"] = require("yanky.telescope.mapping").put("P"),
            },
          },
        },
      },
    })

    vim.keymap.set("n", "p", "<Plug>(YankyPutAfter)", { desc = "Paste after (yanky)" })
    -- visual p = P: dán đè vùng chọn mà không ghi text bị thay vào clipboard
    vim.keymap.set("x", "p", "<Plug>(YankyPutBefore)", { desc = "Paste over selection (keep clipboard)" })
    vim.keymap.set({ "n", "x" }, "P", "<Plug>(YankyPutBefore)", { desc = "Paste before (yanky)" })
    vim.keymap.set({ "n", "x" }, "gp", "<Plug>(YankyGPutAfter)", { desc = "Paste after, keep cursor" })
    vim.keymap.set({ "n", "x" }, "gP", "<Plug>(YankyGPutBefore)", { desc = "Paste before, keep cursor" })
    -- [y/]y thay <C-p>/<C-n>: <C-p> đang là BufferPick (barbar), để chung bị đè
    vim.keymap.set("n", "[y", "<Plug>(YankyCycleForward)", { desc = "Paste older yank (after p)" })
    vim.keymap.set("n", "]y", "<Plug>(YankyCycleBackward)", { desc = "Paste newer yank (after p)" })
  end,
}
