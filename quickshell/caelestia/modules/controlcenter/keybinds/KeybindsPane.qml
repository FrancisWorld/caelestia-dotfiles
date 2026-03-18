pragma ComponentBehavior: Bound

import ".."
import "../components"
import qs.components
import qs.components.controls
import qs.config
import qs.services as Services
import qs.utils
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    required property Session session

    readonly property string mainConfigPath: `${Quickshell.env("HOME")}/.config/hypr/hyprland/keybinds.conf`
    readonly property string customConfigPath: `${Quickshell.env("HOME")}/.config/hypr/custom/keybinds.conf`
    readonly property string parserPath: `${Quickshell.shellDir}/utils/scripts/keybinds_index.py`

    property string searchText: ""
    property var keybinds: []
    property var filteredKeybinds: []
    property var groupedKeybinds: []
    property string errorText: ""

    anchors.fill: parent

    function applyFilter(): void {
        const needle = searchText.trim().toLowerCase();
        if (!needle) {
            filteredKeybinds = keybinds;
        } else {
            filteredKeybinds = keybinds.filter(item => {
                const haystack = [
                    item.combo,
                    item.title,
                    item.dispatcher,
                    item.command,
                    item.section,
                    item.source,
                    item.raw
                ].join(" ").toLowerCase();
                return haystack.includes(needle);
            });
        }

        const order = ["Launcher", "Shell", "System", "Windows", "Workspaces", "Media", "Apps", "Input", "Other"];
        const grouped = new Map();

        for (const item of filteredKeybinds) {
            const section = item.section || "Other";
            if (!grouped.has(section))
                grouped.set(section, []);
            grouped.get(section).push(item);
        }

        groupedKeybinds = order.filter(section => grouped.has(section)).map(section => ({
            title: section,
            items: grouped.get(section)
        }));
    }

    function refresh(): void {
        errorText = "";
        parseProc.command = ["python3", parserPath, mainConfigPath, customConfigPath];
        parseProc.running = true;
    }

    function openInEditor(path: string, line: int): void {
        Quickshell.execDetached(["codium", "--goto", `${path}:${line}`]);
    }

    function reloadHypr(): void {
        Quickshell.execDetached(["hyprctl", "reload"]);
    }

    Component.onCompleted: refresh()

    SplitPaneLayout {
        anchors.fill: parent
        leftWidthRatio: 0.42
        leftMinimumWidth: 420

        leftContent: Component {
            Flickable {
                id: sidebarFlickable

                flickableDirection: Flickable.VerticalFlick
                contentHeight: sidebarLayout.implicitHeight

                StyledScrollBar.vertical: StyledScrollBar {
                    flickable: sidebarFlickable
                }

                ColumnLayout {
                    id: sidebarLayout

                    anchors.left: parent.left
                    anchors.right: parent.right
                    spacing: Appearance.spacing.normal

                    SettingsHeader {
                        icon: "keyboard_command_key"
                        title: qsTr("Keybinds")
                    }

                    KeybindSectionHeader {
                        title: qsTr("Quick actions")
                        description: qsTr("Open the Hypr keybind files or reload the compositor after edits")
                    }

                    SectionContainer {
                        KeybindActionRow {
                            icon: "edit_square"
                            title: qsTr("Main keybinds")
                            description: qsTr("Open the primary Hypr keybind file")
                            buttonIcon: "open_in_new"
                            onTriggered: root.openInEditor(root.mainConfigPath, 1)
                        }

                        KeybindActionRow {
                            icon: "tune"
                            title: qsTr("Custom keybinds")
                            description: qsTr("Open the custom override file")
                            buttonIcon: "open_in_new"
                            onTriggered: root.openInEditor(root.customConfigPath, 1)
                        }

                        KeybindActionRow {
                            icon: "refresh"
                            title: qsTr("Reload Hyprland")
                            description: qsTr("Apply keybind changes without relogging")
                            buttonIcon: "play_arrow"
                            onTriggered: root.reloadHypr()
                        }
                    }

                    KeybindSectionHeader {
                        title: qsTr("Search")
                        description: qsTr("Filter by key combo, description, command or source file")
                    }

                    SectionContainer {
                        StyledTextField {
                            Layout.fillWidth: true
                            placeholderText: qsTr("Search keybinds")
                            text: root.searchText
                            onTextChanged: {
                                root.searchText = text;
                                root.applyFilter();
                            }
                        }
                    }

                    KeybindSectionHeader {
                        title: qsTr("Summary")
                        description: qsTr("%1 keybinds indexed").arg(root.keybinds.length)
                    }

                    SectionContainer {
                        KeybindInfoRow {
                            icon: "keyboard_command_key"
                            label: qsTr("Visible")
                            value: `${root.filteredKeybinds.length}`
                        }

                        KeybindInfoRow {
                            icon: "inventory_2"
                            label: qsTr("Sections")
                            value: `${root.groupedKeybinds.length}`
                        }

                        KeybindInfoRow {
                            icon: "description"
                            label: qsTr("Main file")
                            value: Paths.shortenHome(root.mainConfigPath)
                        }

                        KeybindInfoRow {
                            icon: "description"
                            label: qsTr("Custom file")
                            value: Paths.shortenHome(root.customConfigPath)
                        }
                    }
                }
            }
        }

        rightContent: Component {
            Item {
                anchors.fill: parent

                Flickable {
                    id: listFlickable

                    anchors.fill: parent
                    clip: true
                    contentHeight: listLayout.implicitHeight

                    StyledScrollBar.vertical: StyledScrollBar {
                        flickable: listFlickable
                    }

                    ColumnLayout {
                        id: listLayout

                        anchors.left: parent.left
                        anchors.right: parent.right
                        spacing: Appearance.spacing.normal

                        StyledText {
                            text: qsTr("Indexed shortcuts")
                            font.pointSize: Appearance.font.size.large
                            font.weight: 600
                            color: Services.Colours.tPalette.m3onSurface
                        }

                        StyledText {
                            visible: root.errorText.length > 0
                            text: root.errorText
                            color: Services.Colours.palette.m3error
                            wrapMode: Text.Wrap
                        }

                        StyledRect {
                            visible: root.groupedKeybinds.length === 0 && root.errorText.length === 0
                            Layout.fillWidth: true
                            implicitHeight: emptyState.implicitHeight + Appearance.padding.large * 2
                            radius: Appearance.rounding.large
                            color: Services.Colours.tPalette.m3surfaceContainerHigh

                            ColumnLayout {
                                id: emptyState

                                anchors.centerIn: parent
                                spacing: Appearance.spacing.small

                                MaterialIcon {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "search_off"
                                    color: Services.Colours.palette.m3onSurfaceVariant
                                    font.pointSize: Appearance.font.size.extraLarge * 2
                                }

                                StyledText {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: qsTr("No matching keybinds")
                                    font.weight: 600
                                    color: Services.Colours.tPalette.m3onSurface
                                }

                                StyledText {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: qsTr("Try another search or reload the index")
                                    color: Services.Colours.tPalette.m3onSurfaceVariant
                                }
                            }
                        }

                        Repeater {
                            model: root.groupedKeybinds

                            delegate: CollapsibleSection {
                                required property var modelData
                                readonly property var group: modelData
                                title: `${group.title} (${group.items.length})`
                                expanded: true
                                showBackground: true
                                description: qsTr("%1 shortcuts").arg(group.items.length)

                                Repeater {
                                    model: group.items

                                    delegate: KeybindEntryRow {
                                        required property var modelData
                                        entry: modelData ?? ({})
                                        onTriggered: root.openInEditor((modelData ?? {}).path ?? "", (modelData ?? {}).line ?? 1)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Process {
        id: parseProc

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.keybinds = JSON.parse(text);
                    root.applyFilter();
                } catch (error) {
                    root.errorText = qsTr("Failed to parse keybind index");
                    console.warn("[KeybindsPane] parse failed", error);
                }
            }
        }

        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim().length > 0) {
                    root.errorText = text.trim();
                }
            }
        }
    }

    component KeybindActionRow: Item {
        id: actionRow

        required property string icon
        required property string title
        required property string description
        required property string buttonIcon
        signal triggered

        Layout.fillWidth: true
        implicitHeight: row.implicitHeight

        RowLayout {
            id: row

            anchors.left: parent.left
            anchors.right: parent.right
            spacing: Appearance.spacing.normal

            StyledRect {
                Layout.alignment: Qt.AlignTop
                implicitWidth: 36
                implicitHeight: 36
                radius: Appearance.rounding.normal
                color: Services.Colours.tPalette.m3surfaceContainerHighest

                MaterialIcon {
                    anchors.centerIn: parent
                    text: actionRow.icon
                    font.pointSize: Appearance.font.size.normal
                    color: Services.Colours.tPalette.m3onSurfaceVariant
                    fill: 1
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Appearance.spacing.small / 2

                StyledText {
                    text: actionRow.title
                    font.weight: 600
                    color: Services.Colours.tPalette.m3onSurface
                }

                StyledText {
                    text: actionRow.description
                    color: Services.Colours.tPalette.m3onSurfaceVariant
                    wrapMode: Text.Wrap
                    font.pointSize: Appearance.font.size.small
                }
            }

            IconButton {
                Layout.alignment: Qt.AlignVCenter
                icon: actionRow.buttonIcon
                type: IconButton.Tonal
                font.pointSize: Appearance.font.size.normal
                onClicked: actionRow.triggered()
            }
        }
    }

    component KeybindEntryRow: StyledRect {
        required property var entry
        signal triggered
        readonly property var entryData: entry ?? ({})

        Layout.fillWidth: true
        implicitHeight: row.implicitHeight + Appearance.padding.normal * 2
        radius: Appearance.rounding.normal
        color: Services.Colours.tPalette.m3surfaceContainerHighest

        RowLayout {
            id: row

            anchors.fill: parent
            anchors.margins: Appearance.padding.normal
            spacing: Appearance.spacing.normal

            StyledRect {
                Layout.alignment: Qt.AlignTop
                implicitWidth: 40
                implicitHeight: 40
                radius: Appearance.rounding.normal
                color: Services.Colours.tPalette.m3surfaceContainer

                MaterialIcon {
                    anchors.centerIn: parent
                    text: entryData.icon ?? "keyboard_command_key"
                    color: Services.Colours.tPalette.m3onSurfaceVariant
                    font.pointSize: Appearance.font.size.normal
                    fill: 1
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Appearance.spacing.small / 2

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Appearance.spacing.small

                    StyledText {
                        text: entryData.combo ?? ""
                        font.weight: 700
                        color: Services.Colours.tPalette.m3onSurface
                    }

                    StyledRect {
                        visible: !!entryData.source
                        implicitWidth: sourceText.implicitWidth + Appearance.padding.small * 2
                        implicitHeight: sourceText.implicitHeight + Appearance.padding.smaller * 2
                        radius: Appearance.rounding.full
                        color: Services.Colours.tPalette.m3surfaceContainer

                        StyledText {
                            id: sourceText
                            anchors.centerIn: parent
                            text: entryData.source ?? ""
                            font.pointSize: Appearance.font.size.small
                            color: Services.Colours.tPalette.m3onSurfaceVariant
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }
                }

                StyledText {
                    text: entryData.title ?? ""
                    wrapMode: Text.Wrap
                    font.weight: 500
                    color: Services.Colours.tPalette.m3onSurface
                }

                StyledText {
                    visible: !!(entryData.command || entryData.dispatcher || entryData.bindType)
                    text: entryData.command || entryData.dispatcher || entryData.bindType || ""
                    wrapMode: Text.WrapAnywhere
                    font.pointSize: Appearance.font.size.small
                    color: Services.Colours.tPalette.m3onSurfaceVariant
                }

                StyledText {
                    text: entryData.path ? `${Paths.shortenHome(entryData.path)}:${entryData.line ?? 1}` : ""
                    font.pointSize: Appearance.font.size.small
                    color: Services.Colours.tPalette.m3onSurfaceVariant
                }
            }

            IconButton {
                Layout.alignment: Qt.AlignTop
                icon: "edit_square"
                type: IconButton.Tonal
                font.pointSize: Appearance.font.size.normal
                onClicked: triggered()
            }
        }
    }

    component KeybindSectionHeader: ColumnLayout {
        id: sectionHeader

        required property string title
        property string description: ""

        spacing: 0

        StyledText {
            Layout.topMargin: Appearance.spacing.large
            text: sectionHeader.title
            font.pointSize: Appearance.font.size.larger
            font.weight: 500
            color: Services.Colours.tPalette.m3onSurface
        }

        StyledText {
            visible: sectionHeader.description !== ""
            text: sectionHeader.description
            color: Services.Colours.tPalette.m3onSurfaceVariant
        }
    }

    component KeybindInfoRow: Item {
        id: infoRow

        required property string icon
        required property string label
        required property string value

        Layout.fillWidth: true
        implicitHeight: row.implicitHeight

        RowLayout {
            id: row

            anchors.left: parent.left
            anchors.right: parent.right
            spacing: Appearance.spacing.normal

            StyledRect {
                implicitWidth: 32
                implicitHeight: 32
                radius: Appearance.rounding.normal
                color: Services.Colours.tPalette.m3surfaceContainerHighest

                MaterialIcon {
                    anchors.centerIn: parent
                    text: infoRow.icon
                    font.pointSize: Appearance.font.size.normal
                    color: Services.Colours.tPalette.m3onSurfaceVariant
                    fill: 1
                }
            }

            StyledText {
                text: infoRow.label
                Layout.fillWidth: true
                color: Services.Colours.tPalette.m3onSurface
            }

            StyledText {
                text: infoRow.value
                color: Services.Colours.tPalette.m3onSurfaceVariant
                elide: Text.ElideMiddle
            }
        }
    }
}
