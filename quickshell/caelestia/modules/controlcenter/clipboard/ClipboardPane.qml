pragma ComponentBehavior: Bound

import ".."
import "../components"
import qs.components
import qs.components.controls
import qs.components.effects
import qs.components.containers
import qs.config
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    required property Session session

    anchors.fill: parent

    ClippingRectangle {
        anchors.fill: parent
        anchors.margins: Appearance.padding.normal
        anchors.leftMargin: 0
        anchors.rightMargin: Appearance.padding.normal

        radius: border.innerRadius
        color: "transparent"

        StyledFlickable {
            id: flickable

            anchors.fill: parent
            anchors.margins: Appearance.padding.large
            anchors.leftMargin: Appearance.padding.large
            anchors.rightMargin: Appearance.padding.large

            contentHeight: content.implicitHeight

            StyledScrollBar.vertical: StyledScrollBar {
                flickable: flickable
            }

            ColumnLayout {
                id: content

                anchors.left: parent.left
                anchors.right: parent.right
                spacing: Appearance.spacing.normal

                SettingsHeader {
                    icon: "content_paste_search"
                    title: qsTr("Clipboard")
                }

                SectionHeader {
                    Layout.topMargin: Appearance.spacing.large
                    title: qsTr("General")
                    description: qsTr("Clipboard history behaviour and layout")
                }

                SectionContainer {
                    SwitchRow {
                        label: qsTr("Enabled")
                        checked: Config.clipboard.enabled
                        onToggled: checked => {
                            Config.clipboard.enabled = checked;
                            Config.save();
                        }
                    }

                    SwitchRow {
                        label: qsTr("Start cliphist watcher")
                        checked: Config.clipboard.startDaemon
                        onToggled: checked => {
                            Config.clipboard.startDaemon = checked;
                            Config.save();
                        }
                    }

                    SwitchRow {
                        label: qsTr("Vim keybinds")
                        checked: Config.clipboard.vimKeybinds
                        onToggled: checked => {
                            Config.clipboard.vimKeybinds = checked;
                            Config.save();
                        }
                    }

                    SwitchRow {
                        label: qsTr("Show image entries")
                        checked: Config.clipboard.includeImages
                        onToggled: checked => {
                            Config.clipboard.includeImages = checked;
                            Config.save();
                        }
                    }

                    SwitchRow {
                        label: qsTr("Close after restore")
                        checked: Config.clipboard.closeOnSelect
                        onToggled: checked => {
                            Config.clipboard.closeOnSelect = checked;
                            Config.save();
                        }
                    }

                    SwitchRow {
                        label: qsTr("Auto refresh")
                        checked: Config.clipboard.autoRefresh
                        onToggled: checked => {
                            Config.clipboard.autoRefresh = checked;
                            Config.save();
                        }
                    }
                }

                SectionHeader {
                    Layout.topMargin: Appearance.spacing.large
                    title: qsTr("Density")
                    description: qsTr("How many entries and how large each row should feel")
                }

                SectionContainer {
                    SpinBoxRow {
                        label: qsTr("Max shown")
                        value: Config.clipboard.maxShown
                        min: 4
                        max: 30
                        onValueModified: value => {
                            Config.clipboard.maxShown = value;
                            Config.save();
                        }
                    }

                    SpinBoxRow {
                        label: qsTr("Drawer width")
                        value: Config.clipboard.sizes.width
                        min: 520
                        max: 1100
                        step: 20
                        onValueModified: value => {
                            Config.clipboard.sizes.width = value;
                            Config.save();
                        }
                    }

                    SpinBoxRow {
                        label: qsTr("Row height")
                        value: Config.clipboard.sizes.itemHeight
                        min: 60
                        max: 120
                        step: 2
                        onValueModified: value => {
                            Config.clipboard.sizes.itemHeight = value;
                            Config.save();
                        }
                    }
                }

                SectionHeader {
                    Layout.topMargin: Appearance.spacing.large
                    title: qsTr("Performance")
                    description: qsTr("How often the clipboard re-reads history and reacts to changes")
                }

                SectionContainer {
                    SpinBoxRow {
                        label: qsTr("Refresh debounce")
                        value: Config.clipboard.debounceMs
                        min: 60
                        max: 1000
                        step: 20
                        onValueModified: value => {
                            Config.clipboard.debounceMs = value;
                            Config.save();
                        }
                    }

                    SpinBoxRow {
                        label: qsTr("Stale threshold")
                        value: Config.clipboard.staleMs
                        min: 500
                        max: 15000
                        step: 250
                        onValueModified: value => {
                            Config.clipboard.staleMs = value;
                            Config.save();
                        }
                    }
                }
            }
        }
    }

    InnerBorder {
        id: border
        leftThickness: 0
        rightThickness: Appearance.padding.normal
    }
}
