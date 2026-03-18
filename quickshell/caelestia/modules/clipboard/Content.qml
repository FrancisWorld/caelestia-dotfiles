pragma ComponentBehavior: Bound

import qs.components
import qs.components.controls
import qs.components.effects
import qs.components.containers
import qs.services
import qs.config
import Quickshell
import QtQuick
import QtQuick.Layouts

StyledRect {
    id: root

    required property PersistentProperties visibilities

    property string searchQuery: ""
    readonly property list<var> results: Clipboard.query(searchQuery)
    property int currentIndex: -1
    readonly property var currentItemData: currentIndex >= 0 ? results[currentIndex] : null

    implicitWidth: Config.clipboard.sizes.width
    implicitHeight: layout.implicitHeight + Appearance.padding.large * 2
    radius: Appearance.rounding.large
    color: Colours.layer(Colours.palette.m3surfaceContainer, 2)
    border.width: 1
    border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.35)

    function close(): void {
        root.visibilities.clipboard = false;
    }

    function restoreCurrent(): void {
        if (!root.currentItemData)
            return;

        Clipboard.restore(root.currentItemData);
        if (Config.clipboard.closeOnSelect)
            close();
    }

    function deleteCurrent(): void {
        if (!root.currentItemData)
            return;

        Clipboard.deleteEntry(root.currentItemData);
    }

    onResultsChanged: {
        if (results.length === 0) {
            currentIndex = -1;
        } else if (currentIndex < 0) {
            currentIndex = 0;
        } else if (currentIndex >= results.length) {
            currentIndex = results.length - 1;
        }
    }

    Elevation {
        anchors.fill: parent
        radius: root.radius
        level: 4
        z: -1
    }

    Connections {
        target: root.visibilities

        function onClipboardChanged(): void {
            if (root.visibilities.clipboard) {
                searchField.text = "";
                root.searchQuery = "";
                Clipboard.refresh();
                searchField.forceActiveFocus();
            }
        }
    }

    Timer {
        id: searchDebounce

        interval: 80
        onTriggered: root.searchQuery = searchField.text
    }

    ColumnLayout {
        id: layout

        anchors.fill: parent
        anchors.margins: Appearance.padding.large
        spacing: Appearance.spacing.normal

        RowLayout {
            Layout.fillWidth: true
            spacing: Appearance.spacing.normal

            StyledRect {
                radius: Appearance.rounding.normal
                color: Colours.palette.m3secondaryContainer
                implicitWidth: 48
                implicitHeight: 48

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "content_paste_search"
                    color: Colours.palette.m3onSecondaryContainer
                    font.pointSize: Appearance.font.size.extraLarge
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    text: qsTr("Clipboard")
                    font.pointSize: Appearance.font.size.large
                    font.weight: 600
                }

                StyledText {
                    text: Clipboard.available ? qsTr("%1 items in history").arg(Clipboard.entries.length) : Clipboard.lastError
                    color: Colours.palette.m3outline
                    elide: Text.ElideRight
                }
            }

            IconButton {
                icon: "refresh"
                onClicked: Clipboard.refresh()
            }

            IconButton {
                icon: "delete_sweep"
                onClicked: Clipboard.clear()
            }
        }

        StyledRect {
            Layout.fillWidth: true
            radius: Appearance.rounding.full
            color: Colours.layer(Colours.palette.m3surfaceContainerHighest, 1)
            implicitHeight: Math.max(searchField.implicitHeight, searchIcon.implicitHeight)

            MaterialIcon {
                id: searchIcon

                anchors.left: parent.left
                anchors.leftMargin: Appearance.padding.normal
                anchors.verticalCenter: parent.verticalCenter
                text: "search"
                color: Colours.palette.m3onSurfaceVariant
            }

            StyledTextField {
                id: searchField

                anchors.left: searchIcon.right
                anchors.right: parent.right
                anchors.rightMargin: Appearance.padding.normal
                anchors.leftMargin: Appearance.spacing.small
                anchors.verticalCenter: parent.verticalCenter

                placeholderText: qsTr("Search clipboard history")
                topPadding: Appearance.padding.larger
                bottomPadding: Appearance.padding.larger

                onTextChanged: searchDebounce.restart()
                onAccepted: root.restoreCurrent()

                Keys.onEscapePressed: root.close()
                Keys.onUpPressed: root.currentIndex = Math.max(0, root.currentIndex - 1)
                Keys.onDownPressed: root.currentIndex = Math.min(root.results.length - 1, root.currentIndex + 1)
                Keys.onDeletePressed: root.deleteCurrent()

                Keys.onPressed: event => {
                    if (!Config.clipboard.vimKeybinds)
                        return;

                    if (event.modifiers & Qt.ControlModifier) {
                        if (event.key === Qt.Key_J) {
                            root.currentIndex = Math.min(root.results.length - 1, root.currentIndex + 1);
                            event.accepted = true;
                        } else if (event.key === Qt.Key_K) {
                            root.currentIndex = Math.max(0, root.currentIndex - 1);
                            event.accepted = true;
                        }
                    }
                }

                Component.onCompleted: forceActiveFocus()
            }
        }

        Loader {
            Layout.fillWidth: true
            active: !Clipboard.available || root.results.length === 0
            visible: active

            sourceComponent: StyledRect {
                radius: Appearance.rounding.normal
                color: Colours.layer(Colours.palette.m3surfaceContainerHighest, 1)
                implicitHeight: 180

                Column {
                    anchors.centerIn: parent
                    spacing: Appearance.spacing.small

                    MaterialIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Clipboard.available ? "content_paste_off" : "error"
                        color: Colours.palette.m3outline
                        font.pointSize: Appearance.font.size.extraLarge * 1.5
                    }

                    StyledText {
                        horizontalAlignment: Text.AlignHCenter
                        text: Clipboard.available ? qsTr("Clipboard history is empty") : Clipboard.lastError
                        color: Colours.palette.m3outline
                    }
                }
            }
        }

        StyledListView {
            id: list

            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(Math.max(1, root.results.length), Config.clipboard.maxShown) * (Config.clipboard.sizes.itemHeight + spacing)

            visible: Clipboard.available && root.results.length > 0
            reuseItems: true
            model: root.results
            spacing: Appearance.spacing.small
            currentIndex: root.currentIndex
            clip: true
            cacheBuffer: Config.clipboard.sizes.itemHeight * 2

            preferredHighlightBegin: 0
            preferredHighlightEnd: height
            highlightRangeMode: ListView.ApplyRange

            highlight: StyledRect {
                radius: Appearance.rounding.normal
                color: Qt.alpha(Colours.palette.m3primary, 0.1)
                y: list.currentItem?.y ?? 0
                implicitWidth: list.width
                implicitHeight: list.currentItem?.implicitHeight ?? 0

                Behavior on y {
                    Anim {
                        duration: Appearance.anim.durations.expressiveDefaultSpatial
                        easing.bezierCurve: Appearance.anim.curves.expressiveDefaultSpatial
                    }
                }
            }

            delegate: MouseArea {
                id: delegateRoot

                required property int index
                required property var modelData

                anchors.left: parent?.left
                anchors.right: parent?.right
                implicitHeight: Config.clipboard.sizes.itemHeight
                hoverEnabled: true

                onEntered: root.currentIndex = index
                onClicked: {
                    root.currentIndex = index;
                    Clipboard.restore(modelData);
                    if (Config.clipboard.closeOnSelect)
                        root.close();
                }

                StyledRect {
                    anchors.fill: parent
                    radius: Appearance.rounding.normal
                    color: delegateRoot.containsMouse ? Qt.alpha(Colours.palette.m3onSurface, 0.05) : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: Appearance.padding.normal
                        spacing: Appearance.spacing.normal

                        StyledRect {
                            radius: Appearance.rounding.normal
                            color: delegateRoot.modelData.isImage ? Colours.palette.m3tertiaryContainer : Colours.palette.m3surfaceContainerHighest
                            implicitWidth: 42
                            implicitHeight: 42

                            MaterialIcon {
                                anchors.centerIn: parent
                                text: delegateRoot.modelData.isImage ? "image" : (delegateRoot.modelData.isBinary ? "docs" : "content_paste")
                                color: delegateRoot.modelData.isImage ? Colours.palette.m3onTertiaryContainer : Colours.palette.m3onSurfaceVariant
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            StyledText {
                                Layout.fillWidth: true
                                text: delegateRoot.modelData.label
                                elide: Text.ElideRight
                                font.pointSize: Appearance.font.size.normal
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: delegateRoot.modelData.isBinary ? delegateRoot.modelData.preview : delegateRoot.modelData.compact
                                elide: Text.ElideRight
                                color: Colours.palette.m3outline
                                font.pointSize: Appearance.font.size.small
                            }
                        }

                        IconButton {
                            icon: "content_paste"
                            onClicked: Clipboard.restore(delegateRoot.modelData)
                        }

                        IconButton {
                            icon: "delete"
                            onClicked: Clipboard.deleteEntry(delegateRoot.modelData)
                        }
                    }
                }
            }

            StyledScrollBar.vertical: StyledScrollBar {
                flickable: list
            }
        }
    }
}
