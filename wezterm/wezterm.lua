local wezterm = require("wezterm")
local act = wezterm.action
local config = wezterm.config_builder and wezterm.config_builder() or {}

-- classic Ubuntu terminal look (Tango palette + aubergine background)
config.colors = {
	foreground = "#FFFFFF",
	background = "#300A24",
	cursor_bg = "#FFFFFF",
	cursor_fg = "#300A24",
	cursor_border = "#FFFFFF",
	selection_fg = "#300A24",
	selection_bg = "#B5D5FF",
	ansi = { "#2E3436", "#CC0000", "#4E9A06", "#C4A000", "#3465A4", "#75507B", "#06989A", "#D3D7CF" },
	brights = { "#555753", "#EF2929", "#8AE234", "#FCE94F", "#729FCF", "#AD7FA8", "#34E2E2", "#EEEEEC" },
}

config.font = wezterm.font("Ubuntu Mono")
config.font_size = 13.0
config.window_background_opacity = 1.0
config.hide_tab_bar_if_only_one_tab = true
config.window_padding = { left = 4, right = 4, top = 2, bottom = 2 }
config.default_cursor_style = "BlinkingBlock"
config.cursor_blink_rate = 500

-- tmux-style prefix: Ctrl+B, then a key (leader times out after 1.5s)
config.leader = { key = "b", mods = "CTRL", timeout_milliseconds = 1500 }

config.keys = {
	-- panes (tmux: % and ")
	-- % = side-by-side (left | right), like tmux's `prefix %`
	{ key = "%", mods = "LEADER|SHIFT", action = act.SplitPane({ direction = "Right", size = { Percent = 50 } }) },
	-- " = stacked (top / bottom), like tmux's `prefix "`
	{ key = '"', mods = "LEADER|SHIFT", action = act.SplitPane({ direction = "Down", size = { Percent = 50 } }) },
	{ key = "x", mods = "LEADER", action = act.CloseCurrentPane({ confirm = true }) },
	{ key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
	{ key = "o", mods = "LEADER", action = act.ActivatePaneDirection("Next") },

	-- pane navigation (arrows, tmux-style)
	{ key = "LeftArrow", mods = "LEADER", action = act.ActivatePaneDirection("Left") },
	{ key = "RightArrow", mods = "LEADER", action = act.ActivatePaneDirection("Right") },
	{ key = "UpArrow", mods = "LEADER", action = act.ActivatePaneDirection("Up") },
	{ key = "DownArrow", mods = "LEADER", action = act.ActivatePaneDirection("Down") },

	-- windows -> tabs (tmux: c, n, p, 0-9 below)
	{ key = "c", mods = "LEADER", action = act.SpawnTab("CurrentPaneDomain") },
	{ key = "n", mods = "LEADER", action = act.ActivateTabRelative(1) },
	{ key = "p", mods = "LEADER", action = act.ActivateTabRelative(-1) },
	{ key = "&", mods = "LEADER|SHIFT", action = act.CloseCurrentTab({ confirm = true }) },
	{ key = ",", mods = "LEADER", action = act.PromptInputLine({
		description = "Rename tab",
		action = wezterm.action_callback(function(window, _, line)
			if line then window:active_tab():set_title(line) end
		end),
	}) },

	-- copy mode / paste (tmux: [ and ])
	{ key = "[", mods = "LEADER", action = act.ActivateCopyMode },
	{ key = "]", mods = "LEADER", action = act.PasteFrom("Clipboard") },

	-- Ctrl+B twice sends a literal Ctrl+B through (for apps that use it)
	{ key = "b", mods = "LEADER|CTRL", action = act.SendKey({ key = "b", mods = "CTRL" }) },
}

-- Leader + 0-9 to jump to tab, like tmux window numbers
for i = 0, 9 do
	table.insert(config.keys, {
		key = tostring(i),
		mods = "LEADER",
		action = act.ActivateTab(i == 0 and 9 or i - 1),
	})
end

return config
