-- snacks.nvim: indent guides, start dashboard, notifications and terminal.
-- Replaces alpha-nvim (dashboard), nvim-notify (notifier; noice picks the
-- snacks backend on its own) and toggleterm (terminal).

-- Terminal shared by <leader>ot / ov / of. Same env = same terminal, so the
-- three keys toggle one shell in different layouts (like toggleterm did).
-- IN_TOGGLETERM keeps fastfetch quiet (guard in ~/.zshrc).
local function term_opts(win)
  return {
    env = { IN_TOGGLETERM = "1" },
    win = vim.tbl_deep_extend("force", {
      -- Bright accent bar: the terminal draws its own winbar, so the border with
      -- the code window above is always visible.
      wo = { winbar = "%#SnacksTermWinbar#%=      TERMINAL      %=" },
      keys = {
        -- jk in terminal mode: leave insert and hide the terminal
        hide_jk = { "jk", "hide", mode = "t", desc = "Hide terminal" },
      },
    }, win),
  }
end

-- Snacks.terminal.toggle reuses the first layout of an existing terminal, so
-- <leader>of would reopen a bottom terminal at the bottom. Switch the layout
-- ourselves: same key again hides it, another key moves the same shell.
local function toggle_term(win)
  return function()
    local opts = term_opts(win)
    local term = Snacks.terminal.get(nil, vim.tbl_extend("force", opts, { create = false }))
    if not term then
      Snacks.terminal.toggle(nil, opts) -- first use: create it with this layout
      return
    end
    local same_layout = term.opts.position == win.position
    if term:win_valid() then
      term:hide()
      if same_layout then
        return
      end
    end
    term.opts = vim.tbl_deep_extend("force", term.opts, win)
    term:show()
    term:focus()
  end
end

return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  keys = {
    -- Every layout sets width, height and border so nothing leaks from the previous one.
    { "<leader>ot", toggle_term({ position = "bottom", height = 12, width = 0, border = "none" }), desc = "Toggle terminal" },
    { "<leader>ov", toggle_term({ position = "right", width = 0.4, height = 0, border = "none" }), desc = "Terminal vertical" },
    { "<leader>of", toggle_term({ position = "float", width = 0.85, height = 0.85, border = "rounded" }), desc = "Terminal float" },
    { "<leader>nh", function() Snacks.notifier.show_history() end, desc = "Notification history" },
    { "<leader>nd", function() Snacks.notifier.hide() end, desc = "Dismiss notifications" },
  },
  opts = {
    dashboard = {
      enabled = true,
      preset = {
        header = [[
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝]],
        -- Single keys inside the dashboard; the global <leader> maps still work too.
        keys = {
          { icon = " ", key = "n", desc = "New file", action = ":ene | startinsert" },
          { icon = " ", key = "e", desc = "File explorer", action = ":Neotree toggle" },
          { icon = "󰱼 ", key = "f", desc = "Find file", action = ":Telescope find_files" },
          { icon = "󰈞 ", key = "g", desc = "Find text", action = ":Telescope live_grep" },
          { icon = " ", key = "r", desc = "Recent files", action = ":Telescope oldfiles" },
          { icon = " ", key = "c", desc = "Config", action = ":cd ~/.config/nvim | Telescope find_files" },
          -- Explicit action: the built-in "session" section would pick mini.nvim
          -- (installed for mini.ai) before auto-session.
          { icon = " ", key = "s", desc = "Restore session", action = ":AutoSession restore" },
          { icon = "󰒲 ", key = "u", desc = "Update plugins", action = ":Lazy sync" },
          { icon = " ", key = "q", desc = "Quit", action = ":qa" },
        },
      },
      sections = {
        { section = "header" },
        { section = "keys", gap = 1, padding = 1 },
        { icon = " ", title = "Recent files", section = "recent_files", cwd = true, limit = 5, indent = 2, padding = 1 },
        { section = "startup" },
      },
    },
    notifier = {
      enabled = true,
      timeout = 3000,
      style = "compact",
    },
    terminal = { enabled = true },
    indent = {
      indent = { char = "│" },
      scope = { enabled = true, underline = true },
      chunk = { enabled = true },
      animate = {
        enabled = true,
        style = "out",
        duration = { step = 20, total = 300 },
      },
      filter = function(buf)
        local exclude = {
          help = true,
          snacks_dashboard = true,
          snacks_terminal = true,
          snacks_notif = true,
          snacks_notif_history = true,
          ["neo-tree"] = true,
          NvimTree = true,
          Trouble = true,
          lazy = true,
          mason = true,
        }
        if exclude[vim.bo[buf].filetype] then
          return false
        end
        return vim.g.snacks_indent ~= false and vim.b[buf].snacks_indent ~= false and vim.bo[buf].buftype == ""
      end,
    },
  },
  config = function(_, opts)
    require("snacks").setup(opts)
    -- Terminal winbar color (catppuccin mocha lavender). Re-applied after a
    -- colorscheme change, which clears custom highlights.
    local function set_hl()
      vim.api.nvim_set_hl(0, "SnacksTermWinbar", { bg = "#b4befe", fg = "#1e2030", bold = true })
    end
    set_hl()
    vim.api.nvim_create_autocmd("ColorScheme", { callback = set_hl })
  end,
}
