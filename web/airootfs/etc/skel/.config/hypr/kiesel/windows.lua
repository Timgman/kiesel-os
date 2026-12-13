-- Kiesel OS – Fenster wie bei ChromeOS: frei verschiebbar, mittig, großzügige Größe.
-- Kacheln statt freier Fenster? Die Zeile mit float = true auskommentieren.

hl.window_rule({
	name = "kiesel-frei",
	match = { class = ".*" },
	float = true,
	center = true,
})

-- Große Programme starten groß (wie ein ChromeOS-Fenster)
hl.window_rule({
	name = "kiesel-gross",
	match = { class = "^(chromium|Chromium|org\\.gnome\\.Nautilus|org\\.gnome\\.TextEditor|io\\.github\\.kolunmi\\.Bazaar|libreoffice.*|org\\.gnome\\.Loupe|org\\.gnome\\.Papers|org\\.gnome\\.Calendar|org\\.gnome\\.Settings)$" },
	size = { "monitor_w * 0.72", "monitor_h * 0.78" },
})

-- Werkzeuge, die klein bleiben sollen
hl.window_rule({
	match = { class = "^(org\\.gnome\\.Calculator|pavucontrol|blueman-manager|nm-connection-editor|xdg-desktop-portal.*)$" },
	size = { "monitor_w * 0.3", "monitor_h * 0.5" },
})

hl.window_rule({
	match = { class = "^(chromium)$", title = "^(Bild im Bild|Picture.in.Picture)$" },
	float = true,
	pin = true,
})

hl.layer_rule({ match = { namespace = "^(quickshell)$" }, no_anim = true })
hl.layer_rule({ match = { namespace = "^dms:.*" }, no_anim = true })
