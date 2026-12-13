// Kiesel OS – Einstellungen für dieses Widget (Rechtsklick auf das Widget oder Einstellungen → Widgets)
import QtQuick
import qs.Common
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "kieselClock"

    SelectionSetting {
        settingKey: "clockStyle"
        label: "Uhr-Stil"
        options: [{ label: "Gestapelt (Pixel)", value: "stacked" }, { label: "In einer Form", value: "shape" }, { label: "Digital", value: "digital" }, { label: "Analog", value: "analog" }]
        defaultValue: "stacked"
    }
    SelectionSetting {
        settingKey: "faceShape"
        label: "Form (für „In einer Form“ und „Analog“)"
        options: [{ label: "Keks (12)", value: "cookie12" }, { label: "Keks (9)", value: "cookie9" }, { label: "Keks (6)", value: "cookie6" }, { label: "Blüte", value: "flower" }, { label: "Sonne", value: "sunny" }, { label: "Starke Sonne", value: "verySunny" }, { label: "Kleeblatt (4)", value: "clover4" }, { label: "Kleeblatt (8)", value: "clover8" }, { label: "Wolke", value: "puffy" }, { label: "Kreis", value: "circle" }, { label: "Edelstein", value: "gem" }, { label: "Fünfeck", value: "pentagon" }]
        defaultValue: "cookie12"
    }
    ToggleSetting {
        settingKey: "showDate"
        label: "Datum anzeigen"
        defaultValue: true
    }
    ToggleSetting {
        settingKey: "showSeconds"
        label: "Sekunden anzeigen"
        defaultValue: false
    }
    ToggleSetting {
        settingKey: "use24h"
        label: "24-Stunden-Format"
        defaultValue: true
    }
    SelectionSetting {
        settingKey: "variant"
        label: "Farbe"
        description: "Farben kommen automatisch aus deinem Hintergrundbild (Material You)"
        options: [{ label: "Akzent (hell)", value: "primary" }, { label: "Akzent (kräftig)", value: "strong" }, { label: "Sekundär", value: "secondary" }, { label: "Tertiär", value: "tertiary" }, { label: "Neutral", value: "surface" }]
        defaultValue: "primary"
    }
    SelectionSetting {
        settingKey: "shape"
        label: "Form"
        options: [{ label: "Abgerundet", value: "rounded" }, { label: "Pille", value: "pill" }, { label: "Keks (12)", value: "cookie12" }, { label: "Keks (9)", value: "cookie9" }, { label: "Blüte", value: "flower" }, { label: "Sonne", value: "sunny" }, { label: "Kleeblatt (4)", value: "clover4" }, { label: "Wolke", value: "puffy" }, { label: "Kreis", value: "circle" }]
        defaultValue: "rounded"
    }
    SliderSetting {
        settingKey: "backgroundOpacity"
        label: "Deckkraft des Hintergrunds"
        defaultValue: 0
        minimum: 0
        maximum: 100
        unit: "%"
    }
}
