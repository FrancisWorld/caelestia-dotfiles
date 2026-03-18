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
        Emoji.restore(root.modelData);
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
            color: Colours.palette.m3surfaceContainerHighest
            implicitWidth: 38
            implicitHeight: 38

            Text {
                anchors.centerIn: parent
                text: root.modelData?.emoji ?? ""
                font.pointSize: Appearance.font.size.large
                color: Colours.palette.m3onSurface
            }
        }

        Column {
            anchors.left: iconBg.right
            anchors.right: parent.right
            anchors.leftMargin: Appearance.spacing.normal
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            StyledText {
                width: parent.width
                text: root.modelData?.title ?? ""
                elide: Text.ElideRight
                font.pointSize: Appearance.font.size.normal
                color: Colours.palette.m3onSurface
            }

            StyledText {
                width: parent.width
                text: root.modelData?.keywords ?? ""
                elide: Text.ElideRight
                font.pointSize: Appearance.font.size.small
                color: Colours.palette.m3onSurfaceVariant
                visible: text.length > 0
            }
        }
    }
}
