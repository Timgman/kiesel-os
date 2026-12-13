#!/usr/bin/env python3
"""Erzeugt eine Test-Konfiguration mit allen Kiesel-Widgets auf dem Desktop."""
import json, os, sys

home, wallpaper = sys.argv[1], sys.argv[2]
variant_override = sys.argv[3] if len(sys.argv) > 3 else ""

# (id, x, y, Breite, Höhe) in Bildpunkten bei 1920x1080
layout = [
    ("kieselGlance",      40,  40, 520, 110),
    ("kieselClock",       40, 170, 260, 260),
    ("kieselWeather",    320, 170, 340, 200),
    ("kieselMedia",       40, 450, 400, 180),
    ("kieselBluetooth",  460, 390, 340, 240),
    ("kieselHeadphones", 690, 170, 200, 200),
    ("kieselCalendar",   910,  40, 320, 330),
    ("kieselBattery",    910, 390, 360, 170),
    ("kieselToggles",   1250,  40, 360, 220),
    ("kieselTasks",     1630,  40, 270, 300),
    ("kieselTimer",     1290, 280, 240, 270),
    ("kieselPhoto",     1550, 360, 240, 240),
    ("kieselSystem",     820, 580, 360, 160),
    ("kieselSliders",   1200, 580, 360, 150),
    ("kieselLogo",        40, 650, 200, 220),
]
instances, positions = [], {}
for i, (pid, x, y, w, h) in enumerate(layout):
    iid = f"dw_kiesel_{i:02d}"
    cfg = {"syncPositionAcrossScreens": True}
    if variant_override:
        cfg["variant"] = variant_override
    if pid == "kieselTasks":
        cfg["items"] = [{"text": "Kiesel OS testen", "done": True}, {"text": "Hintergrund aussuchen", "done": False}, {"text": "Apps installieren", "done": False}]
    instances.append({"id": iid, "widgetType": pid, "name": pid, "enabled": True, "config": cfg})
    positions[iid] = {"_synced": {"x": x / 1920, "y": y / 1080, "width": w, "height": h}}

# Grundlage: die Kiesel-Voreinstellungen aus dem ISO
skel = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../airootfs/etc/skel")
settings = json.load(open(f"{skel}/.config/dms/settings.json"))
session = json.load(open(f"{skel}/.local/state/dms/session.json"))
settings["desktopWidgetInstances"] = instances
settings["iconThemeDark"] = settings["iconThemeLight"] = "Papirus-Dark"
session["wallpaperPath"] = wallpaper
session["desktopWidgetInstancePositions"] = positions
os.makedirs(f"{home}/.config/dms", exist_ok=True)
os.makedirs(f"{home}/.local/state/dms", exist_ok=True)
# Sperrbildschirm: Standard-Widgets der Shell plus Kiesel-Logo
common = {"displayPreferences": ["all"], "syncPositionAcrossScreens": True}
tint = {"colorMode": "default", "customColor": "#ffffff"}
def lw(i, t, en, cfg):
    c = dict(common); c.update(cfg); return {"id": i, "widgetType": t, "enabled": en, "config": c}
settings["lockScreenWidgetInstances"] = [
    lw("lock_clock", "desktopClock", True, dict(style="expressive", transparency=0, weight=0, twoTone=True, showDate=False,
        showDigitalSeconds=False, showAnalogNumbers=False, showAnalogSeconds=True, autoPosition=True, **tint)),
    lw("lock_date", "lockDate", False, dict(format="short", **tint)),
    lw("lock_auth", "lockAuth", True, dict(style="expressive", profileVisibility="always", passwordVisibility="always")),
    lw("lock_notifications", "lockNotifications", True, dict(mode=2)),
    lw("lock_status", "lockStatus", True, dict(showMediaPlayer=True, showWeather=True, background=False)),
    lw("lock_power", "lockPower", False, dict(shape="round")),
    lw("lock_kiesel_logo", "kieselLogo", True, dict(caption="Kiesel OS", logoShape="cookie12", backgroundOpacity=0)),
]
session["desktopWidgetInstancePositions"]["lock_kiesel_logo"] = {"_synced": {"x": 0, "y": 0.05, "anchorX": "center", "width": 170, "height": 190}}

# Willkommens- und Neuigkeiten-Fenster der Shell überspringen
for marker in (".firstlaunch", ".changelog-2.1", ".changelog-2.2"):
    open(f"{home}/.config/dms/{marker}", "w").close()
json.dump(settings, open(f"{home}/.config/dms/settings.json", "w"), indent=2)
json.dump(session, open(f"{home}/.local/state/dms/session.json", "w"), indent=2)
print("Konfiguration geschrieben")
