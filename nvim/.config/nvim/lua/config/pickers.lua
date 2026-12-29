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

--- Collect built-in Ex commands and user/plugin commands.
--- nvim_get_commands() only returns user-defined commands, so built-ins
--- come from getcompletion("", "command") and nvim_parse_cmd().
local function command_entries()
  local user_commands = vim.api.nvim_get_commands({})
  for name, info in pairs(vim.api.nvim_buf_get_commands(0, {})) do
    if type(name) == "string" then
      user_commands[name] = info
    end
  end

  local entries = {}
  local seen = {}

  local function add(name)
    if type(name) ~= "string" or name == "" or seen[name] then
      return
    end
    seen[name] = true

    local info = user_commands[name]
    local kind, nargs, detail
    if info then
      kind = "custom"
      nargs = info.nargs
      detail = info.definition
      if detail == nil or detail == "" then
        detail = info.desc
      end
      if detail == nil or detail == "" then
        detail = "user command"
      end
      detail = detail:gsub("\n", " ")
    else
      kind = "builtin"
      detail = "built-in Ex command"
      local ok, parsed = pcall(vim.api.nvim_parse_cmd, name, {})
      nargs = ok and parsed.nargs or "*"
    end

    entries[#entries + 1] = {
      name = name,
      kind = kind,
      nargs = nargs,
      detail = detail,
    }
  end

  for _, name in ipairs(vim.fn.getcompletion("", "command")) do
    add(name)
  end
  for name in pairs(user_commands) do
    add(name)
  end

  table.sort(entries, function(a, b)
    -- Keep punctuation-only commands (!, @, =, <, ...) after named ones.
    local a_named = a.name:match("^[%w_]") ~= nil
    local b_named = b.name:match("^[%w_]") ~= nil
    if a_named ~= b_named then
      return a_named
    end
    local al, bl = a.name:lower(), b.name:lower()
    if al == bl then
      return a.name < b.name
    end
    return al < bl
  end)

  return entries
end

--- Telescope picker for all commands: built-in Ex commands plus user and
--- plugin commands. Mapped to `<leader>sc`.
function M.commands(opts)
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")
  local entry_display = require("telescope.pickers.entry_display")

  local entries = command_entries()
  local max_name = 0
  for _, entry in ipairs(entries) do
    max_name = math.max(max_name, vim.fn.strdisplaywidth(entry.name))
  end
  local displayer = entry_display.create({
    separator = "▏",
    items = {
      { width = math.min(math.max(max_name, 8), 24) },
      { width = 7 },
      { width = 4 },
      { remaining = true },
    },
  })

  local function make_entry(item)
    return {
      value = item,
      name = item.name,
      kind = item.kind,
      nargs = item.nargs,
      detail = item.detail,
      ordinal = item.name .. " " .. item.kind .. " " .. item.detail,
      display = function(entry)
        return displayer({
          { entry.name, "TelescopeResultsIdentifier" },
          { entry.kind, "TelescopeResultsComment" },
          { entry.nargs, "TelescopeResultsComment" },
          { entry.detail, "TelescopeResultsField" },
        })
      end,
    }
  end

  opts = opts or {}
  pickers
    .new(opts, {
      prompt_title = "Commands (built-in + custom)",
      finder = finders.new_table({
        results = entries,
        entry_maker = make_entry,
      }),
      sorter = conf.generic_sorter(opts),
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          local selection = action_state.get_selected_entry()
          if selection == nil then
            return
          end
          actions.close(prompt_bufnr)
          local cmd = ":" .. selection.name
          if selection.nargs == "0" then
            cmd = cmd .. vim.api.nvim_replace_termcodes("<CR>", true, false, true)
          else
            cmd = cmd .. " "
          end
          vim.cmd("stopinsert")
          vim.api.nvim_feedkeys(cmd, "nt", false)
        end)
        return true
      end,
    })
    :find()
end

return M
