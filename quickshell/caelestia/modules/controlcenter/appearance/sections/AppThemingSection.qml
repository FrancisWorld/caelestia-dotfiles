pragma ComponentBehavior: Bound

import ".."
import qs.components
import qs.components.controls
import qs.services
import qs.config
import QtQuick
import QtQuick.Layouts

CollapsibleSection {
    title: qsTr("App personalization")
    description: qsTr("Apply the current Caelestia colors to external apps")
    showBackground: true

    function persistAndApply(): void {
        Config.save();
        AppTheming.applySoon();
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Appearance.spacing.small

        SwitchRow {
            label: qsTr("Enable app theming")
            checked: Config.appearance.appTheming.enabled
            onToggled: checked => {
                Config.appearance.appTheming.enabled = checked;
                root.persistAndApply();
            }
        }

        SwitchRow {
            label: qsTr("GTK / Libadwaita")
            checked: Config.appearance.appTheming.gtk
            enabled: Config.appearance.appTheming.enabled
            onToggled: checked => {
                Config.appearance.appTheming.gtk = checked;
                root.persistAndApply();
            }
        }

        SwitchRow {
            label: qsTr("Fuzzel")
            checked: Config.appearance.appTheming.fuzzel
            enabled: Config.appearance.appTheming.enabled
            onToggled: checked => {
                Config.appearance.appTheming.fuzzel = checked;
                root.persistAndApply();
            }
        }

        SwitchRow {
            label: qsTr("Foot")
            checked: Config.appearance.appTheming.foot
            enabled: Config.appearance.appTheming.enabled
            onToggled: checked => {
                Config.appearance.appTheming.foot = checked;
                root.persistAndApply();
            }
        }

        SwitchRow {
            label: qsTr("Kitty")
            checked: Config.appearance.appTheming.kitty
            enabled: Config.appearance.appTheming.enabled
            onToggled: checked => {
                Config.appearance.appTheming.kitty = checked;
                root.persistAndApply();
            }
        }

        PropertyRow {
            label: qsTr("Managed files")
            value: qsTr("GTK css, Fuzzel theme, Foot include and Kitty include")
        }
    }
}
