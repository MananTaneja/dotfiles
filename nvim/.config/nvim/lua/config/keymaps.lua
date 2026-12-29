local pickers = require("config.pickers")
local map = vim.keymap.set

-- Better up/down for wrapped lines
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window" })

-- Resize windows
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })

-- Buffers
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete Buffer" })

-- Clear search
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear hlsearch" })

-- Save
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })

-- Toggle quickfix window
map("n", "<leader>q", function()
  local winid = vim.fn.getqflist({ winid = 0 }).winid
  if winid ~= 0 and vim.api.nvim_win_is_valid(winid) then
    vim.cmd("cclose")
  else
    vim.cmd("copen")
  end
end, { desc = "Toggle Quickfix" })

-- Telescope
local builtin = function()
  return require("telescope.builtin")
end

map("n", "<leader><space>", builtin().find_files, { desc = "Find Files" })
map("n", "<leader>ff", builtin().find_files, { desc = "Find Files" })
map("n", "<leader>fg", builtin().live_grep, { desc = "Grep" })
map("n", "<leader>/", builtin().live_grep, { desc = "Grep" })
map("n", "<leader>fb", builtin().buffers, { desc = "Buffers" })
map("n", "<leader>fr", function()
  builtin().oldfiles({ only_cwd = true })
end, { desc = "Recent Files" })
map("n", "<leader>fc", function()
  builtin().find_files({ cwd = vim.fn.stdpath("config") })
end, { desc = "Find Config File" })
map("n", "<leader>fm", builtin().marks, { desc = "Marks" })
map("n", "<leader>gs", function()
  pickers.telescope("git_status")
end, { desc = "Git Status" })
map("n", "<leader>fs", function()
  pickers.telescope("lsp_document_symbols")
end, { desc = "Document Symbols" })
map("n", "<leader>fS", function()
  pickers.telescope("lsp_dynamic_workspace_symbols")
end, { desc = "Workspace Symbols" })
map("n", "<leader>sd", builtin().diagnostics, { desc = "Diagnostics" })
map("n", "<leader>sh", builtin().help_tags, { desc = "Help Pages" })
map("n", "<leader>sk", builtin().keymaps, { desc = "Key Maps" })
map("n", "<leader>sw", builtin().grep_string, { desc = "Grep Word" })
map("n", "<leader>sr", builtin().resume, { desc = "Resume Search" })
map("n", "<leader>sc", pickers.commands, { desc = "Commands (built-in + custom)" })
map("n", "<leader>st", "<cmd>TodoTelescope<cr>", { desc = "Todo Comments" })

-- Yazi file manager
local function open_yazi_current_dir()
  local file = vim.api.nvim_buf_get_name(0)
  if file ~= "" and vim.uv.fs_stat(file) then
    require("yazi").yazi()
  else
    require("yazi").yazi(nil, vim.fn.getcwd())
  end
end

map({ "n", "v" }, "<leader>-", open_yazi_current_dir, { desc = "Open Yazi (current directory)" })
map("n", "<leader>e", function()
  require("yazi").yazi(nil, vim.g.startup_cwd or vim.fn.getcwd())
end, { desc = "Open Yazi (startup directory)" })

-- Insert a template from ~/.config/nvim/templates/ below the cursor
map("n", "<leader>it", function()
  require("config.templates").insert()
end, { desc = "Insert template" })

-- Insert a snippet at the cursor
map("n", "<leader>is", function()
  require("config.snippets").pick()
end, { desc = "Insert Snippet" })

vim.api.nvim_create_user_command("Snippets", function()
  require("config.snippets").pick()
end, { desc = "Insert Snippet" })
