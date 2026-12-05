local wezterm = require("wezterm")

local config = wezterm.config_builder()
local action = wezterm.action

config.max_fps = 120
config.prefer_egl = true

-- Font
config.font = wezterm.font("Maple Mono NF", { weight = "Medium" })
config.font_size = 16

-- Tab Bar — top, flat, Vesper
config.scrollback_lines = 3000
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = false
config.hide_tab_bar_if_only_one_tab = true
config.show_new_tab_button_in_tab_bar = false
config.tab_max_width = 28

-- Vesper (not bundled with this WezTerm build, so it's defined inline)
config.color_schemes = {
	Vesper = {
		foreground = "#ffffff",
		background = "#101010",
		cursor_bg = "#acb1ab",
		cursor_border = "#acb1ab",
		cursor_fg = "#ffffff",
		selection_bg = "#988049",
		selection_fg = "#101010",
		ansi = {
			"#101010",
			"#f5a191",
			"#90b99f",
			"#e6b99d",
			"#aca1cf",
			"#e29eca",
			"#ea83a5",
			"#a0a0a0",
		},
		brights = {
			"#7e7e7e",
			"#ff8080",
			"#99ffe4",
			"#ffc799",
			"#b9aeda",
			"#ecaad6",
			"#f591b2",
			"#ffffff",
		},
	},
}
config.color_scheme = "Vesper"

-- Tab bar palette tuned to Vesper's near-black base:
--   background #101010 · surface #1c1c1c · tan #e6b99d
--   muted #a0a0a0 · fg #ffffff
config.colors = {
	tab_bar = {
		background = "#101010",
		active_tab = {
			bg_color = "#1c1c1c",
			fg_color = "#e6b99d",
			intensity = "Bold",
		},
		inactive_tab = {
			bg_color = "#101010",
			fg_color = "#a0a0a0",
		},
		inactive_tab_hover = {
			bg_color = "#181818",
			fg_color = "#ffffff",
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
