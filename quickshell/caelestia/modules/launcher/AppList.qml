pragma ComponentBehavior: Bound

import "items"
import "services"
import qs.components
import qs.components.controls
import qs.components.containers
import qs.services
import qs.config
import Quickshell
import QtQuick

StyledListView {
    id: root

    required property StyledTextField search
    required property PersistentProperties visibilities
    property bool suppressTransitions: state === "clipboard" || state === "emoji"
    readonly property int visibleLimit: state === "emoji" ? 7 : Config.launcher.maxShown

    function clipboardSearchText(): string {
        if (LauncherState.forcedMode === "clipboard")
            return search.text;

        if (search.text === `${Config.launcher.actionPrefix}clipboard`)
            return "";

        return search.text.slice(`${Config.launcher.actionPrefix}clipboard `.length);
    }

    function emojiSearchText(): string {
        if (LauncherState.forcedMode === "emoji")
            return search.text;

        if (search.text === `${Config.launcher.actionPrefix}emoji`)
            return "";

        return search.text.slice(`${Config.launcher.actionPrefix}emoji `.length);
    }

    function refreshClipboardModel(): void {
        if (root.state !== "clipboard")
            return;

        model.values = Clipboard.query(root.clipboardSearchText());
        root.currentIndex = root.count > 0 ? 0 : -1;
    }

    function refreshEmojiModel(): void {
        if (root.state !== "emoji")
            return;

        model.values = Emoji.query(root.emojiSearchText(), Emoji.maxShown);
        root.currentIndex = root.count > 0 ? 0 : -1;
    }

    model: ScriptModel {
        id: model

        onValuesChanged: root.currentIndex = root.count > 0 ? 0 : -1
    }

    spacing: Appearance.spacing.small
    orientation: Qt.Vertical
    reuseItems: state === "emoji"
    cacheBuffer: state === "emoji" ? Config.launcher.sizes.itemHeight * 4 : 0
    implicitHeight: Math.max(0, (Config.launcher.sizes.itemHeight + spacing) * Math.min(root.visibleLimit, count) - spacing)

    preferredHighlightBegin: 0
    preferredHighlightEnd: height
    highlightRangeMode: ListView.ApplyRange

    highlightFollowsCurrentItem: false
    highlight: StyledRect {
        radius: Appearance.rounding.normal
        color: Colours.palette.m3onSurface
        opacity: 0.08

        y: root.currentItem?.y ?? 0
        implicitWidth: root.width
        implicitHeight: root.currentItem?.implicitHeight ?? 0

        Behavior on y {
            Anim {
                duration: Appearance.anim.durations.expressiveDefaultSpatial
                easing.bezierCurve: Appearance.anim.curves.expressiveDefaultSpatial
            }
        }
    }

    state: {
        const text = search.text;
        const prefix = Config.launcher.actionPrefix;
        if (LauncherState.forcedMode === "clipboard")
            return "clipboard";
        if (LauncherState.forcedMode === "emoji")
            return "emoji";
        if (text.startsWith(prefix)) {
            if (text === `${prefix}clipboard` || text.startsWith(`${prefix}clipboard `))
                return "clipboard";
            if (text === `${prefix}emoji` || text.startsWith(`${prefix}emoji `))
                return "emoji";
            for (const action of ["calc", "scheme", "variant"])
                if (text.startsWith(`${prefix}${action} `))
                    return action;

            return "actions";
        }

        return "apps";
    }

    onStateChanged: {
        if (state === "scheme" || state === "variant")
            Schemes.reload();
        if (state === "clipboard")
            refreshClipboardModel();
        if (state === "emoji")
            refreshEmojiModel();
    }

    states: [
        State {
            name: "apps"

            PropertyChanges {
                model.values: Apps.search(search.text)
                root.delegate: appItem
            }
        },
        State {
            name: "actions"

            PropertyChanges {
                model.values: Actions.query(search.text)
                root.delegate: actionItem
            }
        },
        State {
            name: "clipboard"

            PropertyChanges {
                model.values: Clipboard.query(root.clipboardSearchText())
                root.delegate: clipboardItem
            }
        },
        State {
            name: "emoji"

            PropertyChanges {
                model.values: Emoji.query(root.emojiSearchText(), Emoji.maxShown)
                root.delegate: emojiItem
            }
        },
        State {
            name: "calc"

            PropertyChanges {
                model.values: [0]
                root.delegate: calcItem
            }
        },
        State {
            name: "scheme"

            PropertyChanges {
                model.values: Schemes.query(search.text)
                root.delegate: schemeItem
            }
        },
        State {
            name: "variant"

            PropertyChanges {
                model.values: M3Variants.query(search.text)
                root.delegate: variantItem
            }
        }
    ]

    transitions: Transition {
        enabled: !root.suppressTransitions

        SequentialAnimation {
            ParallelAnimation {
                Anim {
                    target: root
                    property: "opacity"
                    from: 1
                    to: 0
                    duration: Appearance.anim.durations.small
                    easing.bezierCurve: Appearance.anim.curves.standardAccel
                }
                Anim {
                    target: root
                    property: "scale"
                    from: 1
                    to: 0.9
                    duration: Appearance.anim.durations.small
                    easing.bezierCurve: Appearance.anim.curves.standardAccel
                }
            }
            PropertyAction {
                targets: [model, root]
                properties: "values,delegate"
            }
            ParallelAnimation {
                Anim {
                    target: root
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: Appearance.anim.durations.small
                    easing.bezierCurve: Appearance.anim.curves.standardDecel
                }
                Anim {
                    target: root
                    property: "scale"
                    from: 0.9
                    to: 1
                    duration: Appearance.anim.durations.small
                    easing.bezierCurve: Appearance.anim.curves.standardDecel
                }
            }
            PropertyAction {
                targets: [root.add, root.remove]
                property: "enabled"
                value: true
            }
        }
    }

    StyledScrollBar.vertical: StyledScrollBar {
        flickable: root
    }

    add: Transition {
        enabled: !root.state

        Anim {
            properties: "opacity,scale"
            from: 0
            to: 1
        }
    }

    remove: Transition {
        enabled: !root.state

        Anim {
            properties: "opacity,scale"
            from: 1
            to: 0
        }
    }

    move: Transition {
        enabled: !root.suppressTransitions

        Anim {
            property: "y"
        }
        Anim {
            properties: "opacity,scale"
            to: 1
        }
    }

    addDisplaced: Transition {
        enabled: !root.suppressTransitions

        Anim {
            property: "y"
            duration: Appearance.anim.durations.small
        }
        Anim {
            properties: "opacity,scale"
            to: 1
        }
    }

    displaced: Transition {
        enabled: !root.suppressTransitions

        Anim {
            property: "y"
        }
        Anim {
            properties: "opacity,scale"
            to: 1
        }
    }

    Component {
        id: appItem

        AppItem {
            visibilities: root.visibilities
        }
    }

    Component {
        id: actionItem

        ActionItem {
            list: root
        }
    }

    Component {
        id: calcItem

        CalcItem {
            list: root
        }
    }

    Component {
        id: clipboardItem

        ClipboardItem {
            list: root
        }
    }

    Component {
        id: emojiItem

        EmojiItem {
            list: root
        }
    }

    Component {
        id: schemeItem

        SchemeItem {
            list: root
        }
    }

    Component {
        id: variantItem

        VariantItem {
            list: root
        }
    }

    Connections {
        target: Clipboard

        function onEntriesChanged(): void {
            root.refreshClipboardModel();
        }
    }

    Connections {
        target: Emoji

        function onEntriesChanged(): void {
            root.refreshEmojiModel();
        }
    }

    Connections {
        target: LauncherState

        function onForcedModeChanged(): void {
            root.refreshClipboardModel();
            root.refreshEmojiModel();
        }
    }

    Connections {
        target: search

        function onTextChanged(): void {
            root.refreshClipboardModel();
            root.refreshEmojiModel();
        }
    }
}
