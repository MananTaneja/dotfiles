return {
  "nvim-telescope/telescope.nvim",
  -- change some options
  opts = {
    defaults = {
      -- Add patterns to ignore here (Lua patterns)
      file_ignore_patterns = {
        "node_modules/",
        "%.cache/", -- ignores directories ending in .cache/ and files ending in .cache
        "vendor/",
        "package%-lock%.json", -- escape special characters like '-' and '.'
        "%.git/",
      },
      -- You can also include patterns to ignore for live_grep/vimgrep search
      -- vimgrep_arguments = { ... } -- see the Telescope documentation for this
    },
  },
}
