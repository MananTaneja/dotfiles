-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Insert a template from ~/.config/nvim/templates/ below the cursor
vim.keymap.set("n", "<leader>it", function()
  local dir = vim.fn.stdpath("config") .. "/templates/"
  local files = vim.fn.globpath(dir, "*", false, true)
  files = vim.tbl_filter(function(f)
    return vim.fn.filereadable(f) == 1
  end, files)
  if #files == 0 then
    return vim.notify("No templates found in " .. dir, vim.log.levels.WARN)
  end

  table.sort(files)
  local names = vim.tbl_map(function(f)
    return vim.fn.fnamemodify(f, ":t")
  end, files)

  vim.ui.select(names, { prompt = "Insert template:" }, function(choice)
    if choice then
      vim.cmd("read " .. vim.fn.fnameescape(dir .. choice))
    end
  end)
end, { desc = "Insert template" })
