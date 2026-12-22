local M = {}

--- Open a Telescope picker with the preview pinned to the right side.
function M.telescope(name, opts)
  local builtins = require("telescope.builtin")
  opts = vim.tbl_deep_extend("force", {
    layout_strategy = "horizontal",
    layout_config = {
      horizontal = {
        preview_width = 0.5,
        preview_cutoff = 0,
        mirror = false,
      },
    },
  }, opts or {})

  local ok, err = pcall(builtins[name], opts)
  if not ok then
    vim.notify("Telescope picker failed: " .. tostring(err), vim.log.levels.ERROR)
  end
end

return M
