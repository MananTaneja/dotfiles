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

local HEADER = {
  "███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
  "████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
  "██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
  "██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
  "██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
  "╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
}

local items = {
  { icon = " ", key = "<leader>ff", desc = "Find Files", action = telescope_builtin("find_files") },
  { icon = " ", key = "<leader>fg", desc = "Live Grep", action = telescope_builtin("live_grep") },
  { icon = " ", key = "<leader>fb", desc = "Buffers", action = telescope_builtin("buffers") },
  {
    icon = " ",
    key = "<leader>sc",
    desc = "Commands",
    action = function()
      require("config.pickers").commands()
    end,
  },
  {
    icon = " ",
    key = "<leader>fr",
    desc = "Recent Files",
    action = telescope_builtin("oldfiles", { only_cwd = true }),
  },
  {
    icon = " ",
    key = "<leader>fc",
    desc = "Config",
    action = telescope_builtin("find_files", { cwd = vim.fn.stdpath("config") }),
  },
  {
    icon = " ",
    key = "<leader>e",
    desc = "Yazi",
    action = function()
      require("yazi").yazi(nil, vim.g.startup_cwd or vim.fn.getcwd())
    end,
  },
  { icon = " ", key = "<leader>q", desc = "Toggle Quickfix", action = toggle_quickfix },
}

require("snacks").setup({
  dashboard = {
    enabled = true,
    width = 48,
    preset = {
      header = table.concat(HEADER, "\n"),
      keys = items,
    },
    sections = {
      { section = "header" },
      { section = "keys", padding = 1 },
    },
  },
})

vim.api.nvim_create_user_command("Dashboard", function()
  require("snacks.dashboard").open()
end, { desc = "Open dashboard" })

local function is_dashboard(buf)
  return vim.api.nvim_buf_is_valid(buf)
    and (vim.bo[buf].filetype == "snacks_dashboard" or vim.b[buf].snacks_main == true)
end

local function is_empty_unnamed(buf)
  if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_buf_is_loaded(buf) then
    return false
  end
  local bo = vim.bo[buf]
  return bo.buftype == ""
    and not bo.modified
    and vim.api.nvim_buf_get_name(buf) == ""
    and vim.api.nvim_buf_line_count(buf) <= 1
    and (vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] or "") == ""
end

local function has_content_buffers()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
      if not is_dashboard(buf) and not is_empty_unnamed(buf) then
        return true
      end
    end
  end
  return false
end

vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
  group = vim.api.nvim_create_augroup("ConfigDashboardReturn", { clear = true }),
  callback = function(ev)
    if is_dashboard(ev.buf) or vim.v.dying ~= 0 then
      return
    end
    vim.schedule(function()
      if vim.v.dying ~= 0 or #vim.api.nvim_list_uis() == 0 then
        return
      end
      if is_dashboard(vim.api.nvim_get_current_buf()) or has_content_buffers() then
        return
      end
      local win = vim.api.nvim_get_current_win()
      if vim.api.nvim_win_get_config(win).relative ~= "" then
        return
      end
      local buf = vim.api.nvim_win_get_buf(win)
      if not is_empty_unnamed(buf) then
        return
      end
      require("snacks.dashboard").open({ buf = buf, win = win })
    end)
  end,
})
