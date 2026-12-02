local keymap = vim.keymap

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", {}),
  callback = function(ev)
    local opts = { buffer = ev.buf, silent = true }

    opts.desc = "Show LSP references"
    keymap.set("n", "gR", "<cmd>Telescope lsp_references<CR>", opts)

    opts.desc = "Go to declaration"
    keymap.set("n", "gD", vim.lsp.buf.declaration, opts)

    opts.desc = "Show LSP definition"
    keymap.set("n", "gd", vim.lsp.buf.definition, opts)

    opts.desc = "Show LSP implementations"
    keymap.set("n", "gi", "<cmd>Telescope lsp_implementations<CR>", opts)

    opts.desc = "Show LSP type definitions"
    keymap.set("n", "gt", "<cmd>Telescope lsp_type_definitions<CR>", opts)

    opts.desc = "Code actions"
    keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)

    opts.desc = "Rename symbol"
    keymap.set("n", "<leader>cr", vim.lsp.buf.rename, opts)

    opts.desc = "Buffer diagnostics"
    keymap.set("n", "<leader>xb", "<cmd>Telescope diagnostics bufnr=0<CR>", opts)

    opts.desc = "Line diagnostics"
    keymap.set("n", "<leader>xx", vim.diagnostic.open_float, opts)

    opts.desc = "Workspace diagnostics"
    keymap.set("n", "<leader>xw", "<cmd>Telescope diagnostics<CR>", opts)

    opts.desc = "Prev diagnostic"
    keymap.set("n", "[d", function()
      vim.diagnostic.jump({ count = -1, float = true })
    end, opts)

    opts.desc = "Next diagnostic"
    keymap.set("n", "]d", function()
      vim.diagnostic.jump({ count = 1, float = true })
    end, opts)

    opts.desc = "Hover docs"
    keymap.set("n", "K", vim.lsp.buf.hover, opts)

    -- inlay hints tắt mặc định (khó chịu) — bật tay bằng <leader>lh khi cần
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(false, { bufnr = ev.buf })
    end
    keymap.set("n", "<leader>lh", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
    end, { buffer = ev.buf, silent = true, desc = "Toggle inlay hints" })
    if client and client:supports_method("textDocument/codeLens") then
      vim.lsp.codelens.enable(true, { bufnr = ev.buf })
      vim.api.nvim_create_autocmd({ "BufEnter", "InsertLeave", "BufWritePost" }, {
        buffer = ev.buf,
        callback = function()
          vim.lsp.codelens.enable(true, { bufnr = ev.buf })
        end,
      })
      keymap.set("n", "<leader>cl", vim.lsp.codelens.run, { buffer = ev.buf, silent = true, desc = "Run codelens" })
    end

    -- auto-show float diagnostic khi trỏ đứng yên trên dòng có lỗi
    vim.api.nvim_create_autocmd("CursorHold", {
      buffer = ev.buf,
      callback = function()
        vim.diagnostic.open_float(nil, {
          focusable = false,
          close_events = { "CursorMoved", "BufLeave", "InsertEnter", "FocusLost" },
          border = "rounded",
          source = "always",
          prefix = " ",
          scope = "cursor",
        })
      end,
    })
  end,
})

local severity = vim.diagnostic.severity

vim.diagnostic.config({
  virtual_text = {
    prefix = "■ ",
    spacing = 2,
    source = false,
    severity = { min = severity.WARN },
    format = function(diagnostic)
      local message = diagnostic.message

      message = message:gsub("%s+for further information visit%s+https?://%S+.*", "")

      message = message:match("^[^\r\n]+") or message

      return message
    end,
  },

  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = "always",
    prefix = " ",
  },
  signs = {
    text = {
      [severity.ERROR] = "󰅚 ",
      [severity.WARN] = "󰀪 ",
      [severity.HINT] = "󰌶 ",
      [severity.INFO] = "󰋽 ",
    },
  },
})
