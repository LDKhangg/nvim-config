return {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
        local builtin = require("telescope.builtin")
        -- Mọi phím Telescope gom ở đây (đừng map thêm trong config/keymap.lua).
        -- Thư mục rác luôn bỏ qua ở <leader>ff / <leader>fg, kể cả khi project quên .gitignore
        -- (vd be/target-base/). Pattern Lua, khớp với đường dẫn tương đối. <leader>fa vẫn thấy hết.
        local junk = {
            "^%.git/", "/%.git/",
            "^target[^/]*/", "/target[^/]*/", -- Rust: target/, target-base/, ...
            "^node_modules/", "/node_modules/",
            "^dist/", "/dist/",
        }
        vim.keymap.set("n", "<leader>ff", function() builtin.find_files({ hidden = true, file_ignore_patterns = junk }) end, { desc = "Find files (including hidden)" })
        vim.keymap.set("n", "<leader>fa", function() builtin.find_files({ hidden = true, no_ignore = true }) end, { desc = "Find all files (hidden & ignored)" })
        vim.keymap.set("n", "<leader>fg", function() builtin.live_grep({ file_ignore_patterns = junk }) end, { desc = "Live grep" })
        vim.keymap.set("n", "<leader>fr", builtin.oldfiles, { desc = "Recent files" })
        vim.keymap.set("n", "<leader>fc", builtin.commands, { desc = "Command Palette" })
        vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find buffers" })
        vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Find help" })
        vim.keymap.set("n", "<leader>fk", builtin.keymaps, { desc = "Find keymaps" })
        vim.keymap.set("n", "<leader>fw", builtin.grep_string, { desc = "Grep word under cursor" })
    end,
}
