return {
  {
    "ray-x/go.nvim",
    dependencies = {
      "ray-x/guihua.lua",
      "neovim/nvim-lspconfig",
      "nvim-treesitter/nvim-treesitter",
    },
    ft = { "go", "gomod" },
    -- tự cài tools phụ (gomodifytags/impl/gotests/...) khi cài hoặc update plugin
    build = ':lua require("go.install").update_all_sync()',
    config = function()
      require("go").setup({
        -- gopls do mình tự quản trong plugins/lsp.lua -> tắt để khỏi conflict
        lsp_cfg = false,
        lsp_gofumpt = true,
        lsp_inlay_hints = { enable = false },
        -- dùng -tags=exercise cho đồng bộ test panel / neotest
        test_runner = "go",
        run_in_floaterm = false,
        trouble = false,
        luasnip = false,
      })

      -- keymap Go-specific (buffer go): nhóm <leader>C (tránh đè nhóm git <leader>g)
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "go",
        callback = function(ev)
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, silent = true, desc = desc })
          end
          map("<leader>Cf", "<cmd>GoFillStruct<CR>", "Go fill struct")
          -- ":" không phải <cmd>: để gõ tiếp tên interface rồi Enter (<cmd> bắt buộc có <CR>)
          map("<leader>Ci", ":GoImpl ", "Go impl interface")
          map("<leader>Ca", "<cmd>GoAddTag<CR>", "Go add tags")
          map("<leader>Cr", "<cmd>GoRmTag<CR>", "Go remove tags")
          map("<leader>Ct", "<cmd>GoTest -tags=exercise -v -count=1 -run .<CR>", "Go test package")
          map("<leader>Cc", "<cmd>GoCoverage<CR>", "Go coverage")
        end,
      })
    end,
  },
}
