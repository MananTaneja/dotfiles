local M = {}

local ns = vim.api.nvim_create_namespace("config_dashboard")

local HEADER = {
  "███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
  "████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
  "██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
  "██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
  "██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
  "╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
}

local function telescope_builtin(name, opts)
  return function()
    require("telescope.builtin")[name](opts)
  end
end

local function toggle_quickfix()
  local winid = vim.fn.getqflist({ winid = 0 }).winid
  if winid ~= 0 and vim.api.nvim_win_is_valid(winid) then
    vim.cmd("cclose")
  else
    vim.cmd("copen")
  end
end

local items = {
  { key = "<leader>ff", icon = " ", desc = "Find Files", action = telescope_builtin("find_files") },
  { key = "<leader>fg", icon = " ", desc = "Live Grep", action = telescope_builtin("live_grep") },
  { key = "<leader>fb", icon = " ", desc = "Buffers", action = telescope_builtin("buffers") },
  {
    key = "<leader>sc",
    icon = " ",
    desc = "Commands",
    action = function()
      require("config.pickers").commands()
    end,
  },
  {
    key = "<leader>fr",
    icon = " ",
    desc = "Recent Files",
    action = telescope_builtin("oldfiles", { only_cwd = true }),
  },
  {
    key = "<leader>fc",
    icon = " ",
    desc = "Config",
    action = telescope_builtin("find_files", { cwd = vim.fn.stdpath("config") }),
  },
  {
    key = "<leader>e",
    icon = " ",
    desc = "Yazi",
    action = function()
      require("yazi").yazi(nil, vim.g.startup_cwd or vim.fn.getcwd())
    end,
  },
  { key = "<leader>q", icon = " ", desc = "Toggle Quickfix", action = toggle_quickfix },
}

local function setup_highlights()
  vim.api.nvim_set_hl(0, "ConfigDashboardHeader", { link = "Title" })
  vim.api.nvim_set_hl(0, "ConfigDashboardIcon", { link = "Special" })
  vim.api.nvim_set_hl(0, "ConfigDashboardDesc", { link = "Normal" })
  vim.api.nvim_set_hl(0, "ConfigDashboardKey", { link = "Number" })
end

local function render(buf)
  local width = vim.o.columns
  local height = math.max(1, vim.o.lines - vim.o.cmdheight)
  local block_width = 48

  local header_lines = {}
  local header_width = vim.fn.strdisplaywidth(HEADER[1])
  local header_pad = math.max(0, math.floor((width - header_width) / 2))
  for _, line in ipairs(HEADER) do
    table.insert(header_lines, {
      text = string.rep(" ", header_pad) .. line,
      highlights = { { 0, -1, "ConfigDashboardHeader" } },
    })
  end

  local menu_lines = {}
  local menu_pad = math.max(0, math.floor((width - block_width) / 2))
  for _, item in ipairs(items) do
    local left = "  " .. item.icon .. "  " .. item.desc
    local right = item.key
    local gap = math.max(2, block_width - vim.fn.strdisplaywidth(left) - vim.fn.strdisplaywidth(right))
    local text = string.rep(" ", menu_pad) .. left .. string.rep(" ", gap) .. right

    local icon_start = menu_pad + 2
    local icon_end = icon_start + #item.icon
    local desc_start = menu_pad + #("  " .. item.icon .. "  ")
    local desc_end = desc_start + #item.desc
    local key_start = #text - #right
    local key_end = #text

    table.insert(menu_lines, {
      text = text,
      highlights = {
        { icon_start, icon_end, "ConfigDashboardIcon" },
        { desc_start, desc_end, "ConfigDashboardDesc" },
        { key_start, key_end, "ConfigDashboardKey" },
      },
    })
  end

  local content_height = #header_lines + 2 + #menu_lines
  local top_pad = math.max(1, math.floor((height - content_height) / 2))

  local lines = {}
  local highlights = {}
  for _ = 1, top_pad do
    table.insert(lines, "")
  end
  for _, entry in ipairs(header_lines) do
    table.insert(lines, entry.text)
    table.insert(highlights, { row = #lines - 1, segments = entry.highlights })
  end
  table.insert(lines, "")
  table.insert(lines, "")
  for _, entry in ipairs(menu_lines) do
    table.insert(lines, entry.text)
    table.insert(highlights, { row = #lines - 1, segments = entry.highlights })
  end
  for _ = 1, math.max(0, height - #lines) do
    table.insert(lines, "")
  end

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false

  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for _, entry in ipairs(highlights) do
    for _, segment in ipairs(entry.segments) do
      local start_col, end_col, group = segment[1], segment[2], segment[3]
      local line = lines[entry.row + 1] or ""
      if end_col == -1 then
        end_col = #line
      end
      if end_col > start_col then
        vim.api.nvim_buf_set_extmark(buf, ns, entry.row, start_col, {
          end_row = entry.row,
          end_col = end_col,
          hl_group = group,
        })
      end
    end
  end
end

function M.open()
  setup_highlights()

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].buflisted = false
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = "config_dashboard"

  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(win, buf)

  local saved = {
    number = vim.wo[win].number,
    relativenumber = vim.wo[win].relativenumber,
    signcolumn = vim.wo[win].signcolumn,
    foldcolumn = vim.wo[win].foldcolumn,
    cursorline = vim.wo[win].cursorline,
    colorcolumn = vim.wo[win].colorcolumn,
    list = vim.wo[win].list,
    wrap = vim.wo[win].wrap,
    statuscolumn = vim.wo[win].statuscolumn,
    statusline = vim.wo[win].statusline,
  }
  local saved_laststatus = vim.o.laststatus
  local saved_ruler = vim.o.ruler

  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].foldcolumn = "0"
  vim.wo[win].cursorline = false
  vim.wo[win].colorcolumn = ""
  vim.wo[win].list = false
  vim.wo[win].wrap = false
  vim.wo[win].statuscolumn = ""
  vim.wo[win].statusline = " "
  vim.o.laststatus = 0
  vim.o.ruler = false

  render(buf)

  for _, item in ipairs(items) do
    vim.keymap.set("n", item.key, item.action, {
      buffer = buf,
      nowait = true,
      silent = true,
      desc = "Dashboard: " .. item.desc,
    })
  end

  local group = vim.api.nvim_create_augroup("ConfigDashboard", { clear = true })
  vim.api.nvim_create_autocmd("VimResized", {
    group = group,
    callback = function()
      if vim.api.nvim_buf_is_valid(buf) then
        render(buf)
      end
    end,
  })
  vim.api.nvim_create_autocmd({ "BufWinLeave", "BufWipeout" }, {
    group = group,
    buffer = buf,
    once = true,
    callback = function()
      vim.api.nvim_clear_autocmds({ group = group })
      vim.o.laststatus = saved_laststatus
      vim.o.ruler = saved_ruler
      if vim.api.nvim_win_is_valid(win) then
        for name, value in pairs(saved) do
          vim.api.nvim_set_option_value(name, value, { win = win })
        end
      end
    end,
  })

  vim.api.nvim_win_set_cursor(win, { 1, 0 })
end

vim.api.nvim_create_user_command("Dashboard", M.open, { desc = "Open dashboard" })

vim.api.nvim_create_autocmd("VimEnter", {
  group = vim.api.nvim_create_augroup("ConfigDashboardStart", { clear = true }),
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
      M.open()
    end
  end,
})

return M
