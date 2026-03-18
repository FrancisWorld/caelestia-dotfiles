pragma ComponentBehavior: Bound

import qs.components
import qs.config
import Quickshell
import QtQuick

Item {
    id: root

    required property ShellScreen screen
    required property PersistentProperties visibilities

    readonly property bool shouldBeActive: visibilities.clipboard && Config.clipboard.enabled

    visible: implicitHeight > 0
    implicitWidth: Config.clipboard.sizes.width
    implicitHeight: 0

    onShouldBeActiveChanged: {
        if (shouldBeActive) {
            hideAnim.stop();
            showAnim.start();
        } else {
            showAnim.stop();
            hideAnim.start();
        }
    }

    SequentialAnimation {
        id: showAnim

        Anim {
            target: root
            property: "implicitHeight"
            to: content.item?.implicitHeight ?? 0
            duration: Appearance.anim.durations.expressiveDefaultSpatial
            easing.bezierCurve: Appearance.anim.curves.expressiveDefaultSpatial
        }
    }

    SequentialAnimation {
        id: hideAnim

        Anim {
            target: root
            property: "implicitHeight"
            to: 0
            easing.bezierCurve: Appearance.anim.curves.emphasized
        }
    }

    Loader {
        id: content

        anchors.centerIn: parent
        active: root.shouldBeActive || root.visible
        visible: active

        sourceComponent: Content {
            visibilities: root.visibilities
        }
    }
}
