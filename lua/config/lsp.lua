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
      -- riêng Rust bật sẵn: cần thấy kiểu trả về / kiểu suy luận
      vim.lsp.inlay_hint.enable(client.name == "rust_analyzer", { bufnr = ev.buf })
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

-- Codelens bị trống (chỉ còn dòng trống phía trên item): lúc mới mở file, rust-analyzer
-- còn đang index nên trả lỗi cho codeLens/resolve, nvim không thử lại.
-- Khi server báo INDEX xong, lấy lại codelens các buffer của server đó.
-- Chỉ bắt "Indexing", không bắt cargo check/clippy: mỗi lần lấy lại là rust-analyzer phải
-- đếm lại "N references" cho mọi item, chạy sau mỗi lần lưu file sẽ gây lag.
-- Sự kiện "end" không có title nên nhớ title từ sự kiện "begin" theo token.
-- Debounce vì server bắn nhiều sự kiện "end" liên tiếp.
local codelens_timers = {}
local progress_titles = {}
vim.api.nvim_create_autocmd("LspProgress", {
  pattern = { "begin", "end" },
  callback = function(ev)
    local client_id = ev.data.client_id
    local params = ev.data.params
    local key = client_id .. ":" .. tostring(params.token)
    if params.value.kind == "begin" then
      progress_titles[key] = params.value.title
      return
    end
    local title = progress_titles[key]
    progress_titles[key] = nil
    if not (title and title:match("^Indexing")) then
      return
    end
    local timer = codelens_timers[client_id]
    if timer then
      timer:stop()
    else
      timer = assert(vim.uv.new_timer())
      codelens_timers[client_id] = timer
    end
    timer:start(1000, 0, vim.schedule_wrap(function()
      local client = vim.lsp.get_client_by_id(client_id)
      if not client then
        return
      end
      for bufnr in pairs(client.attached_buffers) do
        if vim.lsp.codelens.is_enabled({ bufnr = bufnr }) then
          vim.lsp.codelens.enable(false, { bufnr = bufnr })
          vim.lsp.codelens.enable(true, { bufnr = bufnr })
        end
        -- Inlay hint bị y hệt (server trả "content modified" lúc đang index)
        if vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }) then
          vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })
          vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
        end
      end
    end))
  end,
})
