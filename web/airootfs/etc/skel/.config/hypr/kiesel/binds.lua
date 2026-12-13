-- Kiesel OS – Tastenkürzel wie bei ChromeOS (zusätzlich zu den Shell-Tasten)

-- Super-Taste allein öffnet den Launcher („Alles-Taste“)
hl.bind("Super_L", hl.dsp.exec_cmd("dms ipc call launcher toggle"), { release = true })

-- Hilfsfunktion: Fenster in einen Bereich des Bildschirms legen
local function place(fx, fy, fw, fh)
	return function()
		local w = hl.get_active_window()
		local m = hl.get_active_monitor()
		if w == nil or m == nil then
			return
		end
		local scale = m.scale or 1
		local r = m.reserved or { top = 0, right = 0, bottom = 0, left = 0 }
		local gap = 8
		local mw = m.width / scale - r.left - r.right
		local mh = m.height / scale - r.top - r.bottom
		if not w.floating then
			hl.dispatch(hl.dsp.window.float({ action = "set" }))
		end
		if w.fullscreen and w.fullscreen ~= 0 then
			hl.dispatch(hl.dsp.window.fullscreen({ action = "unset" }))
		end
		hl.dispatch(hl.dsp.window.resize({ x = math.floor(mw * fw - gap * 2), y = math.floor(mh * fh - gap * 2) }))
		hl.dispatch(hl.dsp.window.move({ x = math.floor(m.x + r.left + mw * fx + gap), y = math.floor(m.y + r.top + mh * fy + gap) }))
	end
end

-- Alt+[ / Alt+] : Fenster links / rechts andocken (wie ChromeOS)
hl.bind("ALT + bracketleft", place(0, 0, 0.5, 1))
hl.bind("ALT + bracketright", place(0.5, 0, 0.5, 1))
hl.bind("SUPER + ALT + left", place(0, 0, 0.5, 1))
hl.bind("SUPER + ALT + right", place(0.5, 0, 0.5, 1))
-- Alt+= : maximieren / zurück
hl.bind("ALT + equal", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind("SUPER + up", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
-- Alt+- : minimieren (Fenster wandert in den Ablagebereich, Super+S holt ihn zurück)
hl.bind("ALT + minus", hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
-- Strg+W schließt bei ChromeOS Tabs; ganze Fenster schließen hier mit Alt+F4 oder Super+Q
hl.bind("ALT + F4", hl.dsp.window.close())
-- Fensterübersicht (wie „Fenster anzeigen“ bei ChromeOS)
hl.bind("F5", hl.dsp.exec_cmd("dms ipc call hypr toggleOverview"))
-- Alt+Tab
hl.bind("ALT + Tab", hl.dsp.window.cycle_next({}))
hl.bind("ALT + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }))
-- Bildschirm sperren wie ChromeOS: Super+L ist in der Shell schon „Fokus rechts“, daher Super+Alt+L
-- Dateien öffnen: Alt+Shift+M (wie ChromeOS)
hl.bind("ALT + SHIFT + M", hl.dsp.exec_cmd("nautilus --new-window"))
-- Einstellungen: Alt+Shift+S (wie ChromeOS „Schnelleinstellungen“)
hl.bind("ALT + SHIFT + S", hl.dsp.exec_cmd("dms ipc call control-center toggle"))
-- Browser: Super+B
hl.bind("SUPER + B", hl.dsp.exec_cmd("chromium"))

-- Alle Tastenkürzel anzeigen: Strg+Alt+/ (wie ChromeOS)
hl.bind("CTRL + ALT + slash", hl.dsp.exec_cmd("dms ipc call keybinds toggle hyprland"))
-- Bildschirmfoto wie ChromeOS: Strg+Umschalt+F5 Bereich, Strg+F5 ganzer Bildschirm
-- (F5 = Taste „Fenster anzeigen“); die Druck-Taste geht auch (siehe dms/binds.lua)
hl.bind("CTRL + SHIFT + F5", hl.dsp.exec_cmd("dms screenshot"))
hl.bind("CTRL + F5", hl.dsp.exec_cmd("dms screenshot full"))
-- Willkommen (Einrichtung und Tour) wieder öffnen
hl.bind("SUPER + F1", hl.dsp.exec_cmd("dms ipc call kiesel-welcome open"))

-- Touchpad-Gesten wie bei ChromeOS (3 Finger zur Seite wechselt die Arbeitsfläche, siehe dms/binds.lua)
hl.gesture({ fingers = 3, direction = "up", action = function() hl.exec_cmd("dms ipc call hypr toggleOverview") end })
hl.gesture({ fingers = 3, direction = "down", action = function() hl.exec_cmd("dms ipc call hypr closeOverview") end })
hl.gesture({ fingers = 4, direction = "up", action = function() hl.exec_cmd("dms ipc call launcher open") end })
hl.gesture({ fingers = 4, direction = "down", action = function() hl.exec_cmd("dms ipc call launcher close") end })
