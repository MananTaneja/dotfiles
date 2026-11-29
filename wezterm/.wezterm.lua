local wezterm = require("wezterm")

local config = wezterm.config_builder()
local action = wezterm.action

config.max_fps = 120
config.prefer_egl = true

-- Font
config.font = wezterm.font("Maple Mono NF", { weight = "Medium" })
config.font_size = 16

-- Tab Bar — top, flat, Tokyo Night (matches ~/.config/tmux/tokyonight_night.tmux)
config.scrollback_lines = 3000
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = false
config.hide_tab_bar_if_only_one_tab = true
config.show_new_tab_button_in_tab_bar = false
config.tab_max_width = 28

-- Tab bar palette taken from ~/.config/tmux/tokyonight_night.tmux:
--   black #000000 · border #3b4261 · blue #7aa2f7
--   fg_dark #a9b1d6 · fg #c0caf5
config.colors = {
	tab_bar = {
		background = "#000000",
		active_tab = {
			bg_color = "#3b4261",
			fg_color = "#7aa2f7",
			intensity = "Bold",
		},
		inactive_tab = {
			bg_color = "#000000",
			fg_color = "#a9b1d6",
		},
		inactive_tab_hover = {
			bg_color = "#1f2335",
			fg_color = "#c0caf5",
			italic = true,
		},
	},
}

-- This function returns the suggested title for a tab.
-- It prefers the title that was set via `tab:set_title()`
-- or `wezterm cli set-tab-title`, but falls back to the
-- title of the active pane in that tab.
function tab_title(tab_info)
	local title = tab_info.tab_title
	-- if the tab title is explicitly set, take that
	if title and #title > 0 then
		return title
	end
	-- Otherwise, use the title from the active pane
	-- in that tab
	local pane_title = tab_info.active_pane.title or "shell"
	return pane_title:match("([^/]+)$") or pane_title
end

-- Minimal tab: " 1 title " with no arrows or per-tab background. The active
-- and inactive colours come from config.colors.tab_bar above.
wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
	local title = tab_title(tab)
	title = wezterm.truncate_right(title, max_width - 4)
	return {
		{
			Text = string.format(" %d %s ", tab.tab_index + 1, title),
		},
	}
end)

-- Window
config.window_decorations = "RESIZE"
config.initial_rows = 48
config.initial_cols = 150

config.window_background_opacity = 0.85
config.macos_window_background_blur = 20

-- Key Bindings
config.keys = { -- Natural Text Editing
	{
		mods = "OPT",
		key = "LeftArrow",
		action = action.SendKey({
			mods = "ALT",
			key = "b",
		}),
	},
	{
		mods = "OPT",
		key = "RightArrow",
		action = action.SendKey({
			mods = "ALT",
			key = "f",
		}),
	},
	{
		mods = "CMD",
		key = "LeftArrow",
		action = action.SendKey({
			mods = "CTRL",
			key = "a",
		}),
	},
	{
		mods = "CMD",
		key = "RightArrow",
		action = action.SendKey({
			mods = "CTRL",
			key = "e",
		}),
	},
	{
		mods = "OPT",
		key = "Backspace",
		-- Send ESC DEL (not Ctrl-W) so tmux-sessionx sees alt-bspace and
		-- readline/shells still treat it as backward-kill-word.
		action = action.SendString("\27\127"),
	},
	{
		mods = "CMD",
		key = "Backspace",
		action = action.SendKey({
			mods = "CTRL",
			key = "u",
		}),
	}, -- Custom Shortcuts
	{
		mods = "CTRL",
		key = "d",
		action = action.SendString('cd "$(find ~/Developer -type d -maxdepth 1 | fzf)"\r'),
	}, -- Split Panes
	{
		key = "d",
		mods = "CMD",
		action = wezterm.action.SplitHorizontal({
			domain = "CurrentPaneDomain",
		}),
	},
	{
		key = "h",
		mods = "CMD",
		action = wezterm.action.SplitVertical({
			domain = "CurrentPaneDomain",
		}),
	},
	{
		key = "w",
		mods = "CMD",
		action = wezterm.action.CloseCurrentPane({
			confirm = true,
		}),
	},
	{
		key = "LeftArrow",
		mods = "CMD",
		action = action.ActivatePaneDirection("Left"),
	},
	{
		key = "RightArrow",
		mods = "CMD",
		action = action.ActivatePaneDirection("Right"),
	},
	{
		key = "UpArrow",
		mods = "CMD",
		action = action.ActivatePaneDirection("Up"),
	},
	{
		key = "DownArrow",
		mods = "CMD",
		action = action.ActivatePaneDirection("Down"),
	}, -- Clear Scrollback and Search
	{
		mods = "CMD",
		key = "k",
		action = action.ClearScrollback("ScrollbackAndViewport"),
	},
	{
		mods = "CMD",
		key = "f",
		action = action.Search({
			CaseInSensitiveString = "",
		}),
	},
}

config.audible_bell = "Disabled"

return config
