// Kiesel OS – Einstellungen für dieses Widget (Rechtsklick auf das Widget oder Einstellungen → Widgets)
import QtQuick
import qs.Common
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "kieselLogo"

    StringSetting {
        settingKey: "caption"
        label: "Text unter dem Logo"
        description: "Leer lassen für nur das Logo"
        placeholder: "Kiesel OS"
        defaultValue: "Kiesel OS"
    }
    StringSetting {
        settingKey: "image"
        label: "Eigenes Logo oder Bild"
        description: "Leer lassen für das Kiesel-Logo"
        placeholder: "~/Bilder/logo.png"
        defaultValue: ""
    }
    ToggleSetting {
        settingKey: "tint"
        label: "In Akzentfarbe einfärben"
        description: "Gut für einfarbige Logos, bei Fotos ausschalten"
        defaultValue: true
    }
    SelectionSetting {
        settingKey: "logoShape"
        label: "Form hinter dem Logo"
        options: [{ label: "Keine", value: "none" }, { label: "Keks (12)", value: "cookie12" }, { label: "Keks (9)", value: "cookie9" }, { label: "Blüte", value: "flower" }, { label: "Sonne", value: "sunny" }, { label: "Kleeblatt (4)", value: "clover4" }, { label: "Wolke", value: "puffy" }, { label: "Kreis", value: "circle" }, { label: "Edelstein", value: "gem" }]
        defaultValue: "none"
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
