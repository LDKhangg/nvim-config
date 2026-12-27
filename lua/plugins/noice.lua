return {
  "folke/noice.nvim",
  version = "*",
  dependencies = {
    "MunifTanjim/nui.nvim",
    -- notifications go to snacks.notifier (lua/plugins/snacks.lua); noice
    -- prefers the snacks backend when it is enabled
  },
  opts = {
    lsp = {
      -- signature help do blink.cmp lo (popup nhỏ), tắt bản của noice để không chồng 2 popup
      signature = { enabled = false },
      override = {
        ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
        ["vim.lsp.util.stylize_markdown"] = true,
        ["cmp.entry.get_documentation"] = true,
      },
    },
    presets = {
      bottom_search = true,
      command_palette = true,
      long_message_to_split = true,
      inc_rename = false,
      lsp_doc_border = false,
    },
  },
}