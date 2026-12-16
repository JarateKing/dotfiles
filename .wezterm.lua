local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- use bash on windows
if (package.config:sub(1,1) == "\\") then
	config.default_prog = { "c:/Program Files/Git/bin/bash.exe", "--login", "-i" }

	-- fix a rendering bug I was experiencing
	if string.find(wezterm.hostname(), 'MSI') then
		config.front_end = "WebGpu"
	end
end

-- functionality
config.scrollback_lines = 10000

-- restyle
config.font_size = 9
config.char_select_font_size = 9
config.command_palette_font_size = 9
config.font = wezterm.font('JetBrains Mono', { weight = 'DemiBold' })
config.harfbuzz_features = {
	-- no ligatures
	'calt=0',
	'clig=0',
	'liga=0',
	-- slashed zero
	'zero',
	-- straight-angled K/k
	'cv08',
	-- less busy dollar sign
	'cv14' }
config.use_fancy_tab_bar = false
config.show_tab_index_in_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true
config.window_padding = {
  left = 0,
  right = 0,
  top = 0,
  bottom = 0,
}
config.enable_wayland = false
config.color_scheme = "Ayu Mirage" -- base theme we override
config.colors = {
	background = '#0B1118',
	ansi = {
		"#11151C", -- black
		"#E26E61", -- red
		"#A6CC70", -- green
		"#EDC065", -- yellow
		"#50B3E5", -- blue
		"#BDA4F4", -- purple
		"#74D3B2", -- cyan
		"#C7C7C7"  -- white
	},
	brights = {
		"#686868", -- black
		"#F28779", -- red
		"#BAE67E", -- green
		"#FFD580", -- yellow
		"#73D0FF", -- blue
		"#D4BFFF", -- purple
		"#95E6CB", -- cyan
		"#FFFFFF"  -- white
	},
	tab_bar = {
		background = '#0B1118',
		active_tab = {
			bg_color = '#113354',
			fg_color = 'silver'
		},
		inactive_tab = {
			bg_color = '#0B1118',
			fg_color = 'silver'
		},
		inactive_tab_hover = {
			bg_color = '#0B1118',
			fg_color = 'white'
		
		},
		new_tab = {
			bg_color = '#0B1118',
			fg_color = 'silver'
		},
		new_tab_hover = {
			bg_color = '#0B1118',
			fg_color = 'white'
		}
	},
	visual_bell = '#4b0108'
}
config.char_select_bg_color = "#0B1118"
config.char_select_fg_color = "silver"
config.command_palette_bg_color = '#0B1118'
config.command_palette_fg_color = 'silver'
config.ui_key_cap_rendering = 'Emacs'
config.audible_bell = 'Disabled'
config.visual_bell = {
  fade_in_duration_ms = 0,
  fade_out_duration_ms = 500,
  fade_out_function = 'EaseOut'
}
config.animation_fps = 30
wezterm.on('format-tab-title',
	function(tab, tabs, panes, config, hover, max_width)
		return ' ' .. (tab.tab_index + 1) .. ' '
	end
)
--- darker background when out of focus
--- tinted blue when state file exists, for external integration
local FOCUSED_BG = '#0B1118'
local UNFOCUSED_BG = '#0A0C0F'
local TINT_BG = '#0B2268'

local function pane_tint_requested(pane)
	if not pane then return false end
	local state_file = wezterm.home_dir .. '/.pane-tint/state-' .. pane:pane_id()
	return #wezterm.glob(state_file) > 0
end

local function apply_colors(window)
	local overrides = window:get_config_overrides() or {}
	local colors = {}
	for k, v in pairs(config.colors) do colors[k] = v end
	local tab_bar = {}
	for k, v in pairs(config.colors.tab_bar) do tab_bar[k] = v end
	colors.tab_bar = tab_bar

	local bg
	if pane_tint_requested(window:active_pane()) then
		bg = TINT_BG
	elseif window:is_focused() then
		bg = FOCUSED_BG
	else
		bg = UNFOCUSED_BG
	end

	colors.background = bg
	colors.tab_bar.background = bg
	overrides.colors = colors
	window:set_config_overrides(overrides)
end

wezterm.on('window-focus-changed', function(window, pane)
	apply_colors(window)
end)

config.status_update_interval = 300

-- right status
wezterm.on('update-status', function(window, pane)
	apply_colors(window)

	local parts = {}
	
	local prog = pane:get_user_vars().WEZTERM_PROG
	table.insert(parts, prog)
	
	local date = wezterm.strftime '%H:%M'
	table.insert(parts, date)

	local host = ''
	local cwd_uri = pane:get_current_working_dir()
	if cwd_uri and cwd_uri.host then
		host = cwd_uri.host
	end
	if host ~= '' then
		table.insert(parts, host)
	end

	local battery = ''
	for _, bat in ipairs(wezterm.battery_info()) do
		battery = string.format('%.0f%%', bat.state_of_charge * 100)
	end
	if battery ~= '' then
		table.insert(parts, battery)
	end

	local status = table.concat(parts, ' ')

	-- Make it italic and underlined
	window:set_right_status(wezterm.format {
		{ Text = status },
	})
end)
-- title
wezterm.on('format-window-title', function(tab, pane, tabs, panes, config)
	local parts = {}
	
	local index = string.format('%d/%d', tab.tab_index + 1, #tabs)
	table.insert(parts, index)
	
	local status = ' [' .. table.concat(parts, ' ') .. ']'
	
	return 'wezterm: ' .. tab.active_pane.title .. status
end)

-- keybinds
config.disable_default_key_bindings = true
config.keys = {
	-- copy/paste
	{
		key = 'c',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.CopyTo 'Clipboard'
	},
	{
		key = 'v',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.PasteFrom 'Clipboard'
	},
	{
		key = 'x',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.ActivateCopyMode
	},
	-- navigation
	{
		key = 'w',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.ScrollByPage(-0.5)
	},
	{
		key = 'w',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.ScrollToTop
	},
	{
		key = 'a',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.ActivateTabRelative(-1)
	},
	{
		key = 'a',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.ActivateWindowRelative(-1)
	},
	{
		key = 's',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.ScrollByPage(0.5)
	},
	{
		key = 's',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.ScrollToBottom
	},
	{
		key = 'd',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.ActivateTabRelative(1)
	},
	{
		key = 'd',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.ActivateWindowRelative(1)
	},
	{
		key = 'f',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.Search 'CurrentSelectionOrEmptyString'
	},
	{
		key = 'f',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.QuickSelect
	},
	-- create/destroy panes/tabs/windows
	{
		key = 'e',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.SpawnTab 'CurrentPaneDomain'
	},
	{
		key = 'e',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.SpawnWindow
	},
	{
		key = 'q',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.CloseCurrentPane { confirm = false }
	},
	{
		key = 'q',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.CloseCurrentTab { confirm = false }
	},
	-- navigate/split panes
	{
		key = 'i',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.ActivatePaneDirection 'Up'
	},
	{
		key = 'i',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.SplitPane  { direction = 'Up' }
	},
	{
		key = 'j',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.ActivatePaneDirection 'Left'
	},
	{
		key = 'j',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.SplitPane  { direction = 'Left' }
	},
	{
		key = 'k',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.ActivatePaneDirection 'Down'
	},
	{
		key = 'k',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.SplitPane { direction = 'Down' }
	},
	{
		key = 'l',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.ActivatePaneDirection 'Right'
	},
	{
		key = 'l',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.SplitPane { direction = 'Right' }
	},
	-- misc
	{
		key = 'F11',
		action = wezterm.action.ToggleFullScreen
	},
	{
		key = 'r',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.CharSelect
	},
	{
		key = 'r',
		mods = 'CTRL|SHIFT|ALT',
		action = wezterm.action.ShowLauncher
	},
	{
		key = 'p',
		mods = 'CTRL|SHIFT',
		action = wezterm.action.ActivateCommandPalette
	}
}

-- launch menu
-- modified from github.com/pasanec/wezterm_win
local function exe_exists(name)
	local cmd = 'which'
	if (package.config:sub(1,1) == "\\") then
		cmd = 'where'
	end
	
	local ok, _stdout, _stderr = wezterm.run_child_process { cmd, name }
	return ok
end

local function add_launch_entry(launch_menu, args, label, domain)
	if exe_exists(args[1]) then
		table.insert(launch_menu, {
			label = label,
			domain = { DomainName = domain },
			args = args,
		})
	end
end

local launch_menu = {}

add_launch_entry(launch_menu, { 'bash', '--login', '-i' }, 'Bash', 'local')
add_launch_entry(launch_menu, { 'fish' }, 'Fish', 'local')
add_launch_entry(launch_menu, { 'zsh' }, 'Zsh', 'local')
add_launch_entry(launch_menu, { 'pwsh', '-NoLogo' }, 'Powershell (pwsh)', 'local')
add_launch_entry(launch_menu, { 'powershell', '-NoLogo' }, 'Powershell (win)', 'local')
add_launch_entry(launch_menu, { 'cmd' }, 'Command Prompt', 'local')

config.launch_menu = launch_menu

-- directory/file hyperlink support
-- modified from wezterm.org/recipes/hyperlinks.html#configuration
local function is_shell(foreground_process_name)
    local shell_names = { 'bash', 'bash.exe', 'zsh', 'zsh.exe', 'fish', 'fish.exe', 'sh', 'sh.exe', 'ksh', 'ksh.exe', 'dash', 'dash.exe' }
    local process = string.match(foreground_process_name, '[^/\\]+$')
        or foreground_process_name
    for _, shell in ipairs(shell_names) do
        if process == shell then
            return true
        end
    end
    return false
end
wezterm.on('open-uri', function(window, pane, uri)
    local editor = 'nvim'
    if uri:find '^file:' == 1 and not pane:is_alt_screen_active() then
        -- We're processing an hyperlink and the uri format should be: file://[HOSTNAME]/PATH[#linenr]
        -- Also the pane is not in an alternate screen (an editor, less, etc)
        local url = wezterm.url.parse(uri)
        if is_shell(pane:get_foreground_process_name()) then
            pane:send_text(
				wezterm.shell_join_args { 'cse', url.file_path } .. '\r'
			)
        else
            -- No shell detected, we're probably connected with SSH, use fallback command
            local edit_cmd = url.fragment
                    and editor .. ' +' .. url.fragment .. ' "$_f"'
                or editor .. ' "$_f"'
            local cmd = '_f="'
                .. url.file_path
                .. '"; { test -d "$_f" && { cd "$_f" ; ls -a -p --hyperlink --group-directories-first; }; } '
                .. '|| { test "$(file --brief --mime-type "$_f" | cut -d/ -f1 || true)" = "text" && '
                .. edit_cmd
                .. '; }; echo'
            pane:send_text(cmd .. '\r')
            return false
        end
    end
end)

return config
