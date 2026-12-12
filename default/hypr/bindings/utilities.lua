local M = "SUPER + "
local cmd = hl.dsp.exec_cmd

hl.bind(M .. "S", cmd("noctalia msg panel-toggle launcher"), {
	description = "app menu (Noctalia)",
})
hl.bind(M .. "A", cmd("noctalia msg panel-toggle control-center"), {
	description = "config menu (Noctalia)",
})
hl.bind(M .. "Z", cmd("noctalia msg panel-toggle tray-drawer"), {
	description = "Open Tray (Noctalia)",
})
hl.bind(M .. "C", cmd("noctalia msg panel-open clipboard"), {
	description = "open Clipboard (Noctalia)",
})
hl.bind(
	M .. "SLASH",
	cmd('noctalia msg panel-toggle launcher "/keys "'),
	{ description = "keymaps/keybinds (noctalia)" }
)
hl.bind(
	M .. "PERIOD",
	cmd('noctalia msg panel-toggle launcher "/xcom "'),
	{ description = "xcompose customs (noctalia)" }
)
hl.bind(M .. "SHIFT + ESCAPE", cmd("noctalia msg panel-toggle session"), { description = "power (noctalia)" })
hl.bind(
	M .. "SHIFT + T",
	cmd('noctalia msg panel-toggle launcher "/colo "'),
	{ description = "change theme (noctalia)" }
)

hl.bind(M .. "SPACE", cmd("noctalia msg bar-toggle"), {
	description = "toggle taskbar (noctalia)",
})
hl.bind(
	M .. "SHIFT + CTRL + SPACE",
	cmd("~/.local/share/autarky/bin/autarky-theme-bg-next"),
	{ description = "switch background" }
)
hl.bind(M .. "ESCAPE", cmd("noctalia msg notification-clear-active"), {
	description = "clear all notifications",
})
hl.bind(M .. "CTRL + COMMA", cmd("noctalia msg notification-dnd-toggle"), {
	description = "toggle do not disturb",
})
hl.bind(M .. "CTRL + I", cmd("~/.local/share/autarky/bin/autarky-toggle-idle"), { description = "toggle idle" })

hl.bind(M .. "SHIFT + M", function()
	hl.timer(function()
		hl.dispatch(hl.dsp.dpms({ action = "toggle" }))
	end, { timeout = 50, type = "oneshot" })
end, { description = "Turn monitor off/on" })

hl.bind("PRINT", cmd("noctalia msg screenshot-region --annotate"), { description = "screenshot region (noctalia)" })
hl.bind(
	"SHIFT + PRINT",
	cmd("noctalia msg screenshot-fullscreen --annotate"),
	{ description = "screenshot whole screen (noctalia)" }
)

hl.bind(M .. " + PRINT", cmd("hyprpicker -a"), { description = "check colors (hyprpicker)" })
