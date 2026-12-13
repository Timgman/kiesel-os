#!/usr/bin/env python3
# Erzeugt die Settings.qml aller Kiesel-Widgets. Aufruf: python3 make-settings.py plugins
import json, os, sys
base = sys.argv[1]
SHAPES = {"rounded":"Abgerundet","pill":"Pille","circle":"Kreis","cookie12":"Keks (12)","cookie9":"Keks (9)","cookie6":"Keks (6)","cookie4":"Keks (4)","flower":"Blüte","sunny":"Sonne","verySunny":"Starke Sonne","clover4":"Kleeblatt (4)","clover8":"Kleeblatt (8)","softBurst":"Weiche Zacken","puffy":"Wolke","puffyDiamond":"Wolkenraute","gem":"Edelstein","pentagon":"Fünfeck","heart":"Herz","arch":"Bogen","square":"Quadrat","ghostish":"Geist","bun":"Brötchen"}
VARIANTS = [("Akzent (hell)","primary"),("Akzent (kräftig)","strong"),("Sekundär","secondary"),("Tertiär","tertiary"),("Neutral","surface")]
CARD_SHAPES = ["rounded","pill","cookie12","cookie9","flower","sunny","clover4","puffy","circle"]
ART_SHAPES = ["cookie12","cookie9","cookie6","flower","sunny","clover4","puffy","gem","heart","circle","rounded"]

def opts(pairs):
    return "[" + ", ".join('{ label: %s, value: %s }' % (json.dumps(l, ensure_ascii=False), json.dumps(v)) for l, v in pairs) + "]"
def shapeopts(lst):
    return opts([(SHAPES[s], s) for s in lst])
def sel(key, label, options, default, desc=None):
    d = ('\n        description: %s' % json.dumps(desc, ensure_ascii=False)) if desc else ""
    return f'''    SelectionSetting {{
        settingKey: "{key}"
        label: {json.dumps(label, ensure_ascii=False)}{d}
        options: {options}
        defaultValue: "{default}"
    }}
'''
def tog(key, label, default, desc=None):
    d = ('\n        description: %s' % json.dumps(desc, ensure_ascii=False)) if desc else ""
    return f'''    ToggleSetting {{
        settingKey: "{key}"
        label: {json.dumps(label, ensure_ascii=False)}{d}
        defaultValue: {"true" if default else "false"}
    }}
'''
def slider(key, label, default, mn, mx, unit=""):
    return f'''    SliderSetting {{
        settingKey: "{key}"
        label: {json.dumps(label, ensure_ascii=False)}
        defaultValue: {default}
        minimum: {mn}
        maximum: {mx}
        unit: {json.dumps(unit, ensure_ascii=False)}
    }}
'''
def string(key, label, default, placeholder="", desc=None):
    d = ('\n        description: %s' % json.dumps(desc, ensure_ascii=False)) if desc else ""
    return f'''    StringSetting {{
        settingKey: "{key}"
        label: {json.dumps(label, ensure_ascii=False)}{d}
        placeholder: {json.dumps(placeholder, ensure_ascii=False)}
        defaultValue: {json.dumps(default, ensure_ascii=False)}
    }}
'''
def common(variant="primary", shape="rounded", opacity=100):
    return (sel("variant", "Farbe", opts(VARIANTS), variant, "Farben kommen automatisch aus deinem Hintergrundbild (Material You)")
            + sel("shape", "Form", shapeopts(CARD_SHAPES), shape)
            + slider("backgroundOpacity", "Deckkraft des Hintergrunds", opacity, 0, 100, "%"))

W = {
 "kieselBluetooth": common("primary") + slider("maxDevices", "Höchstens angezeigte Geräte", 4, 1, 8) + tog("showBattery", "Akkustand anzeigen", True),
 "kieselHeadphones": common("secondary"),
 "kieselMedia": common("tertiary") + sel("artShape", "Form des Covers", shapeopts(ART_SHAPES), "cookie9") + tog("spinArt", "Cover beim Abspielen langsam drehen", True) + tog("showProgress", "Fortschritt als Welle anzeigen", True),
 "kieselCalendar": common("primary") + sel("mode", "Ansicht", opts([("Monat", "month"), ("Nächste Termine", "agenda")]), "month") + sel("firstDay", "Woche beginnt am", opts([("Montag", "monday"), ("Sonntag", "sunday")]), "monday") + sel("todayShape", "Form für heute", shapeopts(["cookie9","cookie12","circle","flower","sunny","clover4","heart"]), "cookie9"),
 "kieselBattery": common("surface") + tog("showDevices", "Bluetooth-Geräte mit anzeigen", True),
 "kieselToggles": common("surface") + string("tiles", "Schalter (Reihenfolge)", "wifi,bt,dnd,dark", "wifi,bt,dnd,dark,saver,mute", "Möglich: wifi, bt, dnd, dark, saver, mute – mit Komma getrennt"),
 "kieselClock": sel("clockStyle", "Uhr-Stil", opts([("Gestapelt (Pixel)", "stacked"), ("In einer Form", "shape"), ("Digital", "digital"), ("Analog", "analog")]), "stacked")
                + sel("faceShape", "Form (für „In einer Form“ und „Analog“)", shapeopts(["cookie12","cookie9","cookie6","flower","sunny","verySunny","clover4","clover8","puffy","circle","gem","pentagon"]), "cookie12")
                + tog("showDate", "Datum anzeigen", True) + tog("showSeconds", "Sekunden anzeigen", False) + tog("use24h", "24-Stunden-Format", True)
                + common("primary", "rounded", 0),
 "kieselWeather": common("secondary") + sel("iconShape", "Form hinter dem Wettersymbol", shapeopts(["sunny","verySunny","cookie12","flower","puffy","circle","clover4"]), "sunny") + tog("showForecast", "Vorhersage anzeigen (wenn groß genug)", True),
 "kieselTasks": common("tertiary") + string("title", "Überschrift", "Aufgaben", "Aufgaben") + tog("hideDone", "Erledigte ausblenden", False),
 "kieselTimer": common("primary") + sel("mode", "Art", opts([("Timer", "timer"), ("Stoppuhr", "stopwatch")]), "timer") + string("presets", "Schnellwahl in Minuten", "1,5,10,25", "1,5,10,25", "Bis zu vier Werte, mit Komma getrennt"),
 "kieselPhoto": sel("photoShape", "Form", shapeopts(["cookie12","cookie9","flower","sunny","clover4","puffy","heart","gem","circle","rounded","pill"]), "cookie12") + string("folder", "Ordner", "", "~/Bilder", "Leer lassen für deinen Bilder-Ordner") + slider("intervalMin", "Bild wechseln alle", 10, 1, 120, " min"),
 "kieselGlance": common("surface", "pill", 0) + tog("showWeather", "Wetter anzeigen", True) + tog("showEvent", "Nächsten Termin anzeigen", True),
 "kieselSystem": common("surface"),
 "kieselPhone": common("primary"),
 "kieselSliders": common("surface") + tog("showBrightness", "Helligkeit anzeigen", True),
 "kieselLogo": string("caption", "Text unter dem Logo", "Kiesel OS", "Kiesel OS", "Leer lassen für nur das Logo")
               + string("image", "Eigenes Logo oder Bild", "", "~/Bilder/logo.png", "Leer lassen für das Kiesel-Logo")
               + tog("tint", "In Akzentfarbe einfärben", True, "Gut für einfarbige Logos, bei Fotos ausschalten")
               + sel("logoShape", "Form hinter dem Logo", opts([("Keine", "none")] + [(SHAPES[s], s) for s in ["cookie12","cookie9","flower","sunny","clover4","puffy","circle","gem"]]), "none")
               + common("primary", "rounded", 0),
}
for pid, body in W.items():
    assert os.path.exists(f"{base}/{pid}/Widget.qml"), pid
    with open(f"{base}/{pid}/Settings.qml", "w") as f:
        f.write(f'''// Kiesel OS – Einstellungen für dieses Widget (Rechtsklick auf das Widget oder Einstellungen → Widgets)
import QtQuick
import qs.Common
import qs.Modules.Plugins

PluginSettings {{
    id: root
    pluginId: "{pid}"

{body}}}
''')
print("ok", len(W))
