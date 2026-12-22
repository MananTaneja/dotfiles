-- Telescope
local has_rg = vim.fn.executable("rg") == 1
local find_command = has_rg and { "rg", "--files", "--color", "never", "-g", "!.git" } or nil

local telescope = require("telescope")
telescope.setup({
  defaults = {
    file_ignore_patterns = {
      "node_modules/",
      "%.cache/",
      "vendor/",
      "package%-lock%.json",
      "%.git/",
    },
  },
  pickers = {
    find_files = {
      hidden = true,
      find_command = find_command,
    },
  },
  extensions = {
    fzf = {
      fuzzy = true,
      override_generic_sorter = true,
      override_file_sorter = true,
      case_mode = "smart_case",
    },
  },
})

local ok, fzf_err = pcall(telescope.load_extension, "fzf")
if not ok then
  vim.notify("Failed to load telescope fzf extension: " .. tostring(fzf_err), vim.log.levels.WARN)
end

-- Make Telescope's own highlight groups transparent too.
require("config.theme").apply_transparency()

-- Gitsigns
require("gitsigns").setup({
  signs = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
    untracked = { text = "▎" },
  },
  signs_staged = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
  },
  on_attach = function(buffer)
    local gs = package.loaded.gitsigns
    local function gs_map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buffer, desc = desc, silent = true })
    end

    gs_map("n", "]h", function()
      if vim.wo.diff then
        vim.cmd.normal({ "]c", bang = true })
      else
        gs.nav_hunk("next")
      end
    end, "Next Hunk")
    gs_map("n", "[h", function()
      if vim.wo.diff then
        vim.cmd.normal({ "[c", bang = true })
      else
        gs.nav_hunk("prev")
      end
    end, "Prev Hunk")
    gs_map("n", "]H", function()
      gs.nav_hunk("last")
    end, "Last Hunk")
    gs_map("n", "[H", function()
      gs.nav_hunk("first")
    end, "First Hunk")
    gs_map({ "n", "x" }, "<leader>ghs", ":Gitsigns stage_hunk<CR>", "Stage Hunk")
    gs_map({ "n", "x" }, "<leader>ghr", ":Gitsigns reset_hunk<CR>", "Reset Hunk")
    gs_map("n", "<leader>ghS", gs.stage_buffer, "Stage Buffer")
    gs_map("n", "<leader>ghu", gs.undo_stage_hunk, "Undo Stage Hunk")
    gs_map("n", "<leader>ghR", gs.reset_buffer, "Reset Buffer")
    gs_map("n", "<leader>ghp", gs.preview_hunk_inline, "Preview Hunk Inline")
    gs_map("n", "<leader>ghb", function()
      gs.blame_line({ full = true })
    end, "Blame Line")
    gs_map("n", "<leader>ghB", function()
      gs.blame()
    end, "Blame Buffer")
    gs_map("n", "<leader>ghd", gs.diffthis, "Diff This")
    gs_map("n", "<leader>ghD", function()
      gs.diffthis("~")
    end, "Diff This ~")
    gs_map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "GitSigns Select Hunk")
  end,
})

-- Yazi file manager (opened manually via keymaps, not for directories)
require("yazi").setup({
  open_for_directories = false,
  keymaps = {
    -- grug-far.nvim is not installed.
    replace_in_directory = false,
    open_and_pick_window = false,
  },
})

-- Startup dashboard, using Telescope for its picker actions
require("snacks").setup({
  dashboard = {
    preset = {
      pick = function(cmd, opts)
        local builtins = require("telescope.builtin")
        local name = ({ files = "find_files", live_grep = "live_grep", oldfiles = "oldfiles" })[cmd] or cmd
        return builtins[name](opts)
      end,
      header = [[
██╗      █████╗ ███████╗██╗   ██╗██╗   ██╗██╗███╗   ███╗
██║     ██╔══██╗╚══███╔╝╚██╗ ██╔╝██║   ██║██║████╗ ████║
██║     ███████║  ███╔╝  ╚████╔╝ ██║   ██║██║██╔████╔██║
██║     ██╔══██║ ███╔╝    ╚██╔╝  ╚██╗ ██╔╝██║██║╚██╔╝██║
███████╗██║  ██║███████╗   ██║    ╚████╔╝ ██║██║ ╚═╝ ██║
╚══════╝╚═╝  ╚═╝╚══════╝   ╚═╝     ╚═══╝  ╚═╝╚═╝     ╚═╝]],
      keys = {
        { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
        { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
        { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
        { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
        {
          icon = " ",
          key = "c",
          desc = "Config",
          action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
        },
        { icon = " ", key = "q", desc = "Quit", action = ":qa" },
      },
    },
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
    },
  },
})

-- Todo comments
require("todo-comments").setup({})

-- Smear cursor
require("smear_cursor").setup({
  hide_target_hack = true,
  cursor_color = "none",
})

-- Treesitter
local ts = require("nvim-treesitter")
ts.setup({})

local parsers = {
  "bash",
  "c",
  "diff",
  "go",
  "gomod",
  "gosum",
  "gowork",
  "html",
  "javascript",
  "jsdoc",
  "json",
  "lua",
  "luadoc",
  "luap",
  "markdown",
  "markdown_inline",
  "printf",
  "python",
  "query",
  "regex",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "xml",
  "yaml",
}

local installed = ts.get_installed()
local missing = vim.tbl_filter(function(lang)
  return not vim.tbl_contains(installed, lang)
end, parsers)
if #missing > 0 then
  ts.install(missing):wait(300000)
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ConfigTreesitter", { clear = true }),
  callback = function(ev)
    local started = pcall(vim.treesitter.start, ev.buf)
    if not started then
      return
    end
    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    vim.wo.foldmethod = "expr"
    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
  end,
})

-- Rendering markdown
require("render-markdown").setup({
  code = { sign = false, width = "block", right_pad = 1 },
  heading = { sign = false, icons = {} },
  checkbox = { enabled = false },
})

-- Markdown preview
vim.g.mkdp_filetypes = { "markdown" }
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ConfigMarkdownMaps", { clear = true }),
  pattern = "markdown",
  callback = function(ev)
    vim.keymap.set("n", "<leader>cp", "<cmd>MarkdownPreviewToggle<cr>", {
      buffer = ev.buf,
      desc = "Markdown Preview",
    })
    vim.keymap.set("n", "<leader>um", "<cmd>RenderMarkdown toggle<cr>", {
      buffer = ev.buf,
      desc = "Toggle Render Markdown",
    })
  end,
})
