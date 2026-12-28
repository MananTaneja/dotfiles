local M = {}

-- Each snippet: name (shown and searched in the picker) and expand() -> text.
-- Dynamic text (like dates) is evaluated when the picker opens and on insert.
M.snippets = {
  {
    name = "Today's date (DD-MM-YYYY)",
    expand = function()
      return os.date("%d-%m-%Y")
    end,
  },
}

function M.pick()
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local previewers = require("telescope.previewers")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  local source_win = vim.api.nvim_get_current_win()
  local source_buf = vim.api.nvim_get_current_buf()
  local source_cursor = vim.api.nvim_win_get_cursor(0)

  local entries = vim.tbl_map(function(snippet)
    return {
      value = snippet,
      display = snippet.name,
      ordinal = snippet.name,
      text = snippet.expand(),
    }
  end, M.snippets)

  pickers
    .new({}, {
      prompt_title = "Insert Snippet",
      finder = finders.new_table({
        results = entries,
        entry_maker = function(entry)
          return entry
        end,
      }),
      sorter = conf.generic_sorter({}),
      previewer = previewers.new_buffer_previewer({
        define_preview = function(self, entry)
          local lines = vim.split(entry.text, "\n", { plain = true })
          vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
        end,
      }),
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
          if not vim.api.nvim_win_is_valid(source_win) then
            return
          end
          vim.api.nvim_set_current_win(source_win)
          if vim.api.nvim_buf_is_valid(source_buf) then
            vim.api.nvim_set_current_buf(source_buf)
          end

          local row, col = source_cursor[1], source_cursor[2]
          local lines = vim.split(entry.text, "\n", { plain = true })
          vim.api.nvim_buf_set_text(source_buf, row - 1, col, row - 1, col, lines)

          local end_row, end_col
          if #lines == 1 then
            end_row, end_col = row - 1, col + #lines[1]
          else
            end_row, end_col = row - 1 + (#lines - 1), #lines[#lines]
          end
          vim.api.nvim_win_set_cursor(source_win, { end_row + 1, end_col })
        end)
        return true
      end,
    })
    :find()
end

return M
