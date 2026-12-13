// Kiesel OS – Einstellungen für dieses Widget (Rechtsklick auf das Widget oder Einstellungen → Widgets)
import QtQuick
import qs.Common
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "kieselMedia"

    SelectionSetting {
        settingKey: "variant"
        label: "Farbe"
        description: "Farben kommen automatisch aus deinem Hintergrundbild (Material You)"
        options: [{ label: "Akzent (hell)", value: "primary" }, { label: "Akzent (kräftig)", value: "strong" }, { label: "Sekundär", value: "secondary" }, { label: "Tertiär", value: "tertiary" }, { label: "Neutral", value: "surface" }]
        defaultValue: "tertiary"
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
        defaultValue: 100
        minimum: 0
        maximum: 100
        unit: "%"
    }
    SelectionSetting {
        settingKey: "artShape"
        label: "Form des Covers"
        options: [{ label: "Keks (12)", value: "cookie12" }, { label: "Keks (9)", value: "cookie9" }, { label: "Keks (6)", value: "cookie6" }, { label: "Blüte", value: "flower" }, { label: "Sonne", value: "sunny" }, { label: "Kleeblatt (4)", value: "clover4" }, { label: "Wolke", value: "puffy" }, { label: "Edelstein", value: "gem" }, { label: "Herz", value: "heart" }, { label: "Kreis", value: "circle" }, { label: "Abgerundet", value: "rounded" }]
        defaultValue: "cookie9"
    }
    ToggleSetting {
        settingKey: "spinArt"
        label: "Cover beim Abspielen langsam drehen"
        defaultValue: true
    }
    ToggleSetting {
        settingKey: "showProgress"
        label: "Fortschritt als Welle anzeigen"
        defaultValue: true
    }
}
