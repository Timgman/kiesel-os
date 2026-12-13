-- Kiesel OS – Hyprland-Konfiguration (Lua) – https://wiki.hypr.land/configuring/
-- Reihenfolge: Kiesel-Grundlage → Einstellungen aus der Shell (dms/…) → deine eigenen Tasten.
-- Was du in den Einstellungen änderst, landet in dms/*.lua und gewinnt gegen kiesel/*.lua.

-- DMS_STARTUP_BEGIN
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
hl.env("QT_QPA_PLATFORMTHEME_QT6", "gtk3")
hl.env("TERMINAL", "kgx")

hl.on("hyprland.start", function()
	hl.exec_cmd("dbus-update-activation-environment --systemd --all")
	hl.exec_cmd("dms run")
	hl.exec_cmd("kiesel-session-start")
end)
-- DMS_STARTUP_END

require("kiesel.look")
require("kiesel.windows")

require("dms.colors")
require("dms.outputs")
require("dms.layout")
require("dms.cursor")
require("dms.input")
require("dms.binds")
require("kiesel.binds")
require("dms.binds-user")
require("dms.windowrules")
