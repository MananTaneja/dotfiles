-- In your init.lua or plugin configuration file
return {
  "tylerCaineRhodes/night-wolf.nvim",
  lazy = false, -- load during startup
  priority = 1000, -- load this before other plugins
  config = function()
    vim.cmd("colorscheme night_wolf_black")
  end,
}
