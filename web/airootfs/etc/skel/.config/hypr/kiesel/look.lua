-- Kiesel OS – Aussehen und Bewegung wie beim Pixel (Material 3 Expressive)
-- Diese Werte sind die Grundlage. Die Shell-Einstellungen überschreiben sie.

hl.config({
	input = {
		kb_layout = "de",
		numlock_by_default = true,
		follow_mouse = 1,
		touchpad = {
			tap_to_click = true,
			natural_scroll = true,
			clickfinger_behavior = true,
		},
	},
	general = {
		gaps_in = 6,
		gaps_out = 10,
		border_size = 0,
		layout = "dwindle",
		resize_on_border = true,
	},
	decoration = {
		rounding = 20,
		rounding_power = 2.6,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		dim_inactive = false,
		shadow = {
			enabled = true,
			range = 28,
			render_power = 3,
			offset = "0 8",
			color = "rgba(00000055)",
			color_inactive = "rgba(00000030)",
		},
		blur = {
			enabled = true,
			size = 8,
			passes = 2,
		},
	},
	misc = {
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		focus_on_activate = true,
	},
	dwindle = {
		preserve_split = true,
	},
})

-- Material-Kurven: „emphasized“ (Pixel-Standard) und ein weicher Feder-Effekt
hl.curve("emphasizedDecel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1.0 } } })
hl.curve("emphasizedAccel", { type = "bezier", points = { { 0.3, 0.0 }, { 0.8, 0.15 } } })
hl.curve("standard", { type = "bezier", points = { { 0.2, 0.0 }, { 0.0, 1.0 } } })
hl.curve("pixelSpring", { type = "spring", mass = 1, stiffness = 260, damping = 22 })

hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "standard" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, spring = "pixelSpring", style = "popin 88%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "emphasizedAccel", style = "popin 90%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, spring = "pixelSpring" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 2.5, bezier = "emphasizedDecel" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.8, bezier = "emphasizedAccel" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "standard" })
hl.animation({ leaf = "layers", enabled = true, speed = 3, bezier = "emphasizedDecel", style = "slide" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4.5, bezier = "emphasizedDecel", style = "slidefade 18%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "emphasizedDecel", style = "slidefadevert 12%" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "standard" })

-- Wischgesten wie am Handy: drei Finger seitlich wechselt den Arbeitsbereich
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
