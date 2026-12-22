-- Put Mason's bin directory on PATH so LSP servers, formatters, and the
-- tree-sitter CLI are found by Neovim and plugins.
local mason_bin = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin")
vim.env.PATH = mason_bin .. ":" .. (vim.env.PATH or "")

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.markdown_recommended_style = 0
-- Built-in netrw file browser (no external dependencies):
-- tree layout, human-readable sizes, case-insensitive sorting, and vertical
-- previews. Inside netrw: `i` cycles listing styles, `gh` toggles dotfiles,
-- `s`/`r` sort, `p` previews, `-` goes up.
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3
vim.g.netrw_sizestyle = "H"
vim.g.netrw_sort_options = "i"
vim.g.netrw_preview = 1
vim.g.netrw_altv = 1
vim.g.netrw_winsize = 30
-- Remember where Neovim was launched for root-directory yazi navigation.
vim.g.startup_cwd = vim.fn.getcwd()

local opt = vim.opt

opt.background = "dark"
opt.termguicolors = true

-- Editing
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftround = true
opt.smartindent = true
opt.autoindent = true
opt.wrap = false
opt.linebreak = true
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.smoothscroll = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true

-- UI
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.scrolloff = 4
opt.sidescrolloff = 8
opt.signcolumn = "yes"
opt.laststatus = 3
opt.showcmd = true
opt.showmode = true
opt.pumheight = 10
opt.pumblend = 10
opt.fillchars = { eob = " " }
opt.foldlevel = 99
opt.mouse = "a"

-- Files / sessions
opt.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus"
opt.undofile = true
opt.undolevels = 10000
opt.confirm = true
opt.autowrite = true
opt.completeopt = "menu,menuone,noselect"
opt.updatetime = 200
opt.timeoutlen = 300

-- Splits
opt.splitright = true
opt.splitbelow = true

-- Misc
opt.inccommand = "nosplit"
opt.virtualedit = "block"
opt.jumpoptions = "view"
opt.formatoptions = "jcroqlnt"

if vim.fn.executable("rg") == 1 then
  opt.grepprg = "rg --vimgrep"
  opt.grepformat = "%f:%l:%c:%m"
end

-- With no file arguments, show the default netrw directory listing so files
-- and directories are visible on startup without any extra plugin.
vim.api.nvim_create_autocmd("VimEnter", {
  group = vim.api.nvim_create_augroup("ConfigNetrwStart", { clear = true }),
  callback = function()
    if #vim.api.nvim_list_uis() == 0 then
      return
    end
    if
      vim.fn.argc() == 0
      and vim.api.nvim_buf_get_name(0) == ""
      and vim.bo.buftype == ""
      and vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] == ""
    then
      vim.cmd("edit .")
    end
  end,
})
