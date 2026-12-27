-- Cargo.toml: version mới nhất, báo version sai, gợi ý version/feature
return {
  "saecki/crates.nvim",
  event = { "BufRead Cargo.toml" },
  opts = {
    lsp = { enabled = true, actions = true, completion = true, hover = true },
  },
}
