// Kiesel OS – Einstellungen für dieses Widget (Rechtsklick auf das Widget oder Einstellungen → Widgets)
import QtQuick
import qs.Common
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "kieselCalendar"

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
        defaultValue: 100
        minimum: 0
        maximum: 100
        unit: "%"
    }
    SelectionSetting {
        settingKey: "mode"
        label: "Ansicht"
        options: [{ label: "Monat", value: "month" }, { label: "Nächste Termine", value: "agenda" }]
        defaultValue: "month"
    }
    SelectionSetting {
        settingKey: "firstDay"
        label: "Woche beginnt am"
        options: [{ label: "Montag", value: "monday" }, { label: "Sonntag", value: "sunday" }]
        defaultValue: "monday"
    }
    SelectionSetting {
        settingKey: "todayShape"
        label: "Form für heute"
        options: [{ label: "Keks (9)", value: "cookie9" }, { label: "Keks (12)", value: "cookie12" }, { label: "Kreis", value: "circle" }, { label: "Blüte", value: "flower" }, { label: "Sonne", value: "sunny" }, { label: "Kleeblatt (4)", value: "clover4" }, { label: "Herz", value: "heart" }]
        defaultValue: "cookie9"
    }
}
