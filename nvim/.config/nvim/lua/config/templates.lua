local M = {}

local function list_templates()
  local dir = vim.fn.stdpath("config") .. "/templates/"
  local files = vim.fn.globpath(dir, "*", false, true)
  files = vim.tbl_filter(function(file)
    return vim.fn.filereadable(file) == 1
  end, files)
  table.sort(files)
  return files, dir
end

function M.insert()
  local files, dir = list_templates()
  if #files == 0 then
    vim.notify("No templates found in " .. dir, vim.log.levels.WARN)
    return
  end

  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  local source_win = vim.api.nvim_get_current_win()
  local source_buf = vim.api.nvim_get_current_buf()
  local source_cursor = vim.api.nvim_win_get_cursor(0)

  pickers
    .new({}, {
      prompt_title = "Insert Template",
      finder = finders.new_table({
        results = files,
        entry_maker = function(file)
          local name = vim.fn.fnamemodify(file, ":t")
          return {
            value = file,
            display = name,
            ordinal = name,
            path = file,
          }
        end,
      }),
      sorter = conf.generic_sorter({}),
      previewer = conf.file_previewer({}),
      layout_strategy = "horizontal",
      layout_config = {
        horizontal = {
          preview_width = 0.5,
          preview_cutoff = 0,
          mirror = false,
        },
      },
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          local entry = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          if not entry then
            return
          end
          if vim.api.nvim_win_is_valid(source_win) then
            vim.api.nvim_set_current_win(source_win)
            if vim.api.nvim_buf_is_valid(source_buf) then
              vim.api.nvim_set_current_buf(source_buf)
            end
            vim.api.nvim_win_set_cursor(source_win, source_cursor)
          end
          vim.cmd("read " .. vim.fn.fnameescape(entry.path))
        end)
        return true
      end,
    })
    :find()
end

return M
