

return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
    },
    config = function()
      require("mason").setup()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "gopls",
          "lua_ls",
          "pyright",
          "ts_ls",
          "taplo",
        },
      })

      local playground_root = vim.fs.normalize(vim.fn.expand("~/Dev/go/go-playground"))

      vim.lsp.config("gopls", {
        before_init = function(_, config)
          if config.root_dir and vim.fs.normalize(config.root_dir) == playground_root then
            config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
              gopls = { buildFlags = { "-tags=exercise" } },
            })
          end
        end,
        settings = {
          gopls = {
            analyses = {
              unusedparams = true,
            },
            staticcheck = false,
            gofumpt = true,
            -- tắt tự điền placeholder param khi accept completion (khó chịu)
            usePlaceholders = false,
            completeUnimported = true,
            deepCompletion = true,
            matcher = "Fuzzy",
            -- codelens: nút run test / tidy / vendor inline
            codelenses = {
              generate = true,
              gc_details = false,
              test = true,
              tidy = true,
              vendor = true,
              regenerate_cgo = true,
              upgrade_dependency = true,
            },
            -- inlay hints: hiện type param, composite field
            hints = {
              assignVariableTypes = true,
              compositeLiteralFields = true,
              compositeLiteralTypes = true,
              constantValues = true,
              functionTypeParameters = true,
              parameterNames = true,
              rangeVariableTypes = true,
            },
          },
        },
      })

      -- Rust Analyzer + Clippy
      -- Dùng rust-analyzer từ rustup, không cài trùng qua Mason
      vim.lsp.config("rust_analyzer", {
        cmd = { "rust-analyzer" },
        settings = {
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
            -- Codelens (N implementations | N references) đặt trên cả item, tức trên #[derive]/doc comment,
            -- thay vì chen giữa attribute và dòng `pub struct` (mặc định "above_name")
            lens = {
              location = "above_whole_item",
            },
          },
        },
      })

      -- TOML: taplo 0.10 không đọc được catalog mới của SchemaStore,
      -- nên tắt catalog và gán schema Cargo.toml trực tiếp
      vim.lsp.config("taplo", {
        settings = {
          evenBetterToml = {
            schema = {
              enabled = true,
              catalogs = {},
              associations = {
                [".*/Cargo\\.toml$"] = "https://json.schemastore.org/cargo.json",
              },
            },
          },
        },
      })

      vim.lsp.enable({
        "gopls",
        "lua_ls",
        "pyright",
        "ts_ls",
        "rust_analyzer",
        "taplo",
      })
    end,
  },
}

