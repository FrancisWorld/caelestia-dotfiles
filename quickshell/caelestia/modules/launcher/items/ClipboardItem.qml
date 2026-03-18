import qs.components
import qs.components.controls
import qs.services
import qs.config
import QtQuick

Item {
    id: root

    required property var modelData
    required property var list

    implicitHeight: Config.launcher.sizes.itemHeight

    anchors.left: parent?.left
    anchors.right: parent?.right

    function activate(): void {
        Clipboard.restore(root.modelData);
        if (Config.clipboard.closeOnSelect)
            root.list.visibilities.launcher = false;
    }

    StateLayer {
        radius: Appearance.rounding.normal

        function onClicked(): void {
            root.activate();
        }
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: Appearance.padding.larger
        anchors.rightMargin: Appearance.padding.larger
        anchors.margins: Appearance.padding.smaller

        StyledRect {
            id: iconBg

            anchors.verticalCenter: parent.verticalCenter
            radius: Appearance.rounding.normal
            color: root.modelData?.isImage ? Colours.palette.m3tertiaryContainer : Colours.palette.m3surfaceContainerHighest
            implicitWidth: 38
            implicitHeight: 38

            MaterialIcon {
                anchors.centerIn: parent
                text: root.modelData?.isImage ? "image" : (root.modelData?.isBinary ? "docs" : "content_paste")
                color: root.modelData?.isImage ? Colours.palette.m3onTertiaryContainer : Colours.palette.m3onSurfaceVariant
            }
        }

        Item {
            anchors.left: iconBg.right
            anchors.right: deleteButton.left
            anchors.leftMargin: Appearance.spacing.normal
            anchors.rightMargin: Appearance.spacing.normal
            anchors.verticalCenter: iconBg.verticalCenter

            implicitHeight: name.implicitHeight + desc.implicitHeight

            StyledText {
                id: name

                width: parent.width
                text: root.modelData?.label ?? ""
                elide: Text.ElideRight
                font.pointSize: Appearance.font.size.normal
            }

            StyledText {
                id: desc

                anchors.top: name.bottom
                width: parent.width
                text: root.modelData?.isBinary ? (root.modelData?.preview ?? "") : (root.modelData?.compact ?? "")
                elide: Text.ElideRight
                font.pointSize: Appearance.font.size.small
                color: Colours.palette.m3outline
            }
        }

        IconButton {
            id: deleteButton

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter

            icon: "delete"

            onClicked: Clipboard.deleteEntry(root.modelData)
        }
    }
}
