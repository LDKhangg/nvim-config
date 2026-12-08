-- Better a/i text objects (mini.ai).
-- Cursor outside any {}? ci{ / vi{ / di{ take the NEXT {} instead of the
-- enclosing block (search_method = "cover_or_next").
--   in{ / an{ : next block      il{ / al{ : previous block (works for ( [ " ' too)
--   b = any bracket ( [ {       q = any quote " ' `
--   f = function call           a = argument (cia, daa)
--   t = html/xml tag            g[ / g] : jump to start/end of a text object
-- am/im/ac/ic stay with nvim-treesitter-textobjects; iw/aw stay with wordmotion.
return {
  "echasnovski/mini.nvim",
  event = "VeryLazy",
  config = function()
    require("mini.ai").setup({
      n_lines = 500, -- search for the next block up to 500 lines away (default 50)
      search_method = "cover_or_next",
    })
  end,
}
