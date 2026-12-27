-- Rust: rustaceanvim tự khởi động rust-analyzer (bản từ rustup) và nối các tính năng riêng của nó.
-- KHÔNG bật "rust_analyzer" trong lua/plugins/lsp.lua nữa, nếu không sẽ chạy 2 server.
-- Phím LSP chung (gd, K, <leader>ca...) vẫn ở lua/config/lsp.lua; test ở lua/plugins/neotest.lua.
-- Debug cần codelldb: :MasonInstall codelldb
return {
  "mrcjkb/rustaceanvim",
  version = "^9",
  lazy = false, -- plugin tự lazy theo filetype
  init = function()
    vim.g.rustaceanvim = {
      tools = {
        test_executor = "neotest",
      },
      server = {
        on_attach = function(_, bufnr)
          local function map(lhs, cmd, desc)
            vim.keymap.set("n", lhs, function()
              vim.cmd(cmd)
            end, { buffer = bufnr, silent = true, desc = desc })
          end
          -- đè phím debug test của Go, chỉ trong file Rust
          map("<leader>dt", "RustLsp debug", "Debug test/main at cursor")
          map("<leader>dT", "RustLsp! debuggables", "Debug last target")
          map("<leader>cm", "RustLsp expandMacro", "Expand macro")
          map("<leader>ce", "RustLsp explainError current", "Explain error code")
        end,
        default_settings = {
          ["rust-analyzer"] = {
            check = {
              command = "clippy",
            },
            cargo = {
              allTargets = true,
              -- Dùng target/rust-analyzer riêng: không tranh khóa target/ với cargo build/run/test
              -- chạy ngoài terminal (đứng chờ "Blocking waiting for file lock") và không làm
              -- build của nhau bị biên dịch lại. Lần đầu build lại từ đầu, tốn thêm dung lượng đĩa.
              targetDir = true,
            },
            procMacro = {
              enable = true,
            },
            inlayHints = {
              -- Chỉ giữ kiểu suy luận (typeHints, bật mặc định) cho gọn
              parameterHints = { enable = false },
              chainingHints = { enable = false },
            },
            lens = {
              -- Codelens (N implementations | N references) đặt trên cả item, tức trên #[derive]/doc comment,
              -- thay vì chen giữa attribute và dòng `pub struct` (mặc định "above_name")
              location = "above_whole_item",
              -- "N references" mặc định tắt trong rust-analyzer (trước đây nvim-lspconfig bật giúp)
              references = {
                adt = { enable = true },
                enumVariant = { enable = true },
                method = { enable = true },
                trait = { enable = true },
              },
            },
          },
        },
      },
    }
  end,
}
