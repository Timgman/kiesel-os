// Kiesel OS – Einstellungen für dieses Widget (Rechtsklick auf das Widget oder Einstellungen → Widgets)
import QtQuick
import qs.Common
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "kieselPhoto"

    SelectionSetting {
        settingKey: "photoShape"
        label: "Form"
        options: [{ label: "Keks (12)", value: "cookie12" }, { label: "Keks (9)", value: "cookie9" }, { label: "Blüte", value: "flower" }, { label: "Sonne", value: "sunny" }, { label: "Kleeblatt (4)", value: "clover4" }, { label: "Wolke", value: "puffy" }, { label: "Herz", value: "heart" }, { label: "Edelstein", value: "gem" }, { label: "Kreis", value: "circle" }, { label: "Abgerundet", value: "rounded" }, { label: "Pille", value: "pill" }]
        defaultValue: "cookie12"
    }
    StringSetting {
        settingKey: "folder"
        label: "Ordner"
        description: "Leer lassen für deinen Bilder-Ordner"
        placeholder: "~/Bilder"
        defaultValue: ""
    }
    SliderSetting {
        settingKey: "intervalMin"
        label: "Bild wechseln alle"
        defaultValue: 10
        minimum: 1
        maximum: 120
        unit: " min"
    }
}
