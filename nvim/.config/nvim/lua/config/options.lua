-- Put Mason's bin directory on PATH so LSP servers, formatters, and the
-- tree-sitter CLI are found by Neovim and plugins.
local mason_bin = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin")
vim.env.PATH = mason_bin .. ":" .. (vim.env.PATH or "")

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.markdown_recommended_style = 0
vim.g.netrw_banner = 0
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
opt.smoothscroll = true

-- Wrap Markdown and plain-text buffers. Markdown uses 4-space indentation
-- (instead of the global 2) so nested lists stay nested in Markdown previews:
-- CommonMark needs at least 3 spaces under "1. ", and 4 also covers "10. ".
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ConfigMarkdownWrap", { clear = true }),
  pattern = { "markdown", "text" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    if vim.bo.filetype == "markdown" then
      vim.opt_local.expandtab = true
      vim.opt_local.shiftwidth = 4
      vim.opt_local.tabstop = 4
      vim.opt_local.softtabstop = 4
    end
  end,
})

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
