local gh = function(repo)
  return "https://github.com/" .. repo
end

-- Run build/install steps whenever vim.pack installs or updates a plugin.
local function on_pack_changed(ev)
  local name, kind = ev.data.spec.name, ev.data.kind
  if kind ~= "install" and kind ~= "update" then
    return
  end

  if name == "telescope-fzf-native.nvim" then
    local result = vim.system({ "make" }, { cwd = ev.data.path }):wait()
    if result.code ~= 0 then
      vim.notify(
        "Failed to build telescope-fzf-native.nvim:\n" .. (result.stderr or ""),
        vim.log.levels.ERROR
      )
    end
  elseif name == "markdown-preview.nvim" then
    local pkg = vim.json.decode(table.concat(vim.fn.readfile(ev.data.path .. "/package.json"), "\n"))
    local result = vim.system({ "bash", "./install.sh", "v" .. pkg.version }, {
      cwd = ev.data.path .. "/app",
    }):wait()
    if result.code ~= 0 then
      vim.notify(
        "Failed to install markdown-preview.nvim:\n" .. (result.stderr or ""),
        vim.log.levels.ERROR
      )
    end
  end
end

vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("ConfigPackBuilds", { clear = true }),
  callback = on_pack_changed,
})

vim.pack.add({
  -- Colorschemes (selected in config/theme.lua)
  { src = gh("datsfilipe/vesper.nvim") },
  { src = gh("folke/tokyonight.nvim") },
  { src = gh("catppuccin/nvim"), name = "catppuccin" },

  -- Cursor
  { src = gh("sphamba/smear-cursor.nvim") },

  -- Git / todo
  { src = gh("lewis6991/gitsigns.nvim") },
  { src = gh("folke/todo-comments.nvim") },

  -- Telescope
  { src = gh("nvim-lua/plenary.nvim") },
  { src = gh("nvim-telescope/telescope.nvim") },
  { src = gh("nvim-telescope/telescope-fzf-native.nvim") },

  -- File manager / dashboard
  { src = gh("mikavilpas/yazi.nvim"), version = vim.version.range("*") },
  { src = gh("folke/snacks.nvim") },

  -- LSP / completion
  { src = gh("neovim/nvim-lspconfig") },
  { src = gh("mason-org/mason.nvim") },
  { src = gh("mason-org/mason-lspconfig.nvim") },
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
  { src = gh("rafamadriz/friendly-snippets") },

  -- Treesitter / markdown
  { src = gh("nvim-treesitter/nvim-treesitter") },
  { src = gh("MeanderingProgrammer/render-markdown.nvim") },
  { src = gh("iamcco/markdown-preview.nvim") },
}, { confirm = false })
