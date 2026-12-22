local M = {}

-- Change this to switch colorscheme: "vesper" | "tokyonight" | "catppuccin"
local active = "vesper"

local themes = {
  vesper = {
    colorscheme = "vesper",
    setup = function()
      require("vesper").setup({ transparent = true })
    end,
  },
  tokyonight = {
    colorscheme = "tokyonight",
    setup = function()
      require("tokyonight").setup({ style = "night", transparent = true })
    end,
  },
  catppuccin = {
    colorscheme = "catppuccin",
    setup = function()
      require("catppuccin").setup({
        flavour = "mocha",
        transparent_background = true,
      })
    end,
  },
}

-- Keep all window backgrounds transparent over WezTerm's translucent background.
local transparent_groups = {
  "Normal",
  "NormalNC",
  "NormalFloat",
  "FloatBorder",
  "Pmenu",
  "TelescopeNormal",
  "TelescopeBorder",
  "TelescopePromptNormal",
  "TelescopeResultsNormal",
  "TelescopePreviewNormal",
}

local function clear_group_bg(group)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
  if not ok or next(hl) == nil then
    return
  end
  hl.bg = nil
  vim.api.nvim_set_hl(0, group, hl)
end

function M.apply_transparency()
  for _, group in ipairs(transparent_groups) do
    clear_group_bg(group)
  end
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("ConfigTransparency", { clear = true }),
  callback = function()
    M.apply_transparency()
  end,
})

function M.apply(name)
  name = name or active
  local theme = themes[name]
  if not theme then
    error(("Unknown theme %q. Available: %s"):format(name, table.concat(vim.tbl_keys(themes), ", ")))
  end
  theme.setup()
  vim.cmd.colorscheme(theme.colorscheme)
  active = name
end

vim.api.nvim_create_user_command("Theme", function(args)
  if args.args == "" then
    vim.ui.select(vim.tbl_keys(themes), { prompt = "Select colorscheme:" }, function(choice)
      if choice then
        M.apply(choice)
      end
    end)
  else
    local ok, err = pcall(M.apply, args.args)
    if not ok then
      vim.notify(err, vim.log.levels.ERROR)
    end
  end
end, {
  nargs = "?",
  complete = function()
    local names = vim.tbl_keys(themes)
    table.sort(names)
    return names
  end,
  desc = "Switch colorscheme",
})

M.apply(active)

return M
