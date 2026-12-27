-- Gom inlay hint về cuối dòng (kiểu `⇒ usize`) thay vì chen giữa code.
return {
  "chrisgrieser/nvim-lsp-endhints",
  -- Phải load trước khi LSP attach, nếu không lần hint đầu vẫn vẽ chen giữa dòng
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    require("lsp-endhints").setup({
      autoEnableHints = false, -- bật/tắt theo ngôn ngữ do lua/config/lsp.lua lo (chỉ Rust bật sẵn)
      icons = { type = "⇒ " },
      label = { truncateAtChars = 40 },
    })
    -- Xám nghiêng như comment
    vim.api.nvim_set_hl(0, "LspInlayHint", { link = "Comment" })
  end,
}
