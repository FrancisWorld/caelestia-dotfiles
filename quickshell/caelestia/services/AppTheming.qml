pragma Singleton

import qs.config
import qs.utils
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool pendingApply: false
    readonly property string scriptPath: `${Quickshell.shellDir}/utils/scripts/app_theming_apply.py`

    function applySoon(force = false): void {
        if (force) {
            debounceTimer.stop();
            applyNow();
            return;
        }
        debounceTimer.restart();
    }

    function applyNow(): void {
        if (applyProc.running) {
            pendingApply = true;
            return;
        }

        pendingApply = false;
        applyProc.command = [
            "python3",
            root.scriptPath,
            "--scheme", `${Paths.state}/scheme.json`,
            "--enabled", Config.appearance.appTheming.enabled ? "1" : "0",
            "--gtk", Config.appearance.appTheming.gtk ? "1" : "0",
            "--fuzzel", Config.appearance.appTheming.fuzzel ? "1" : "0",
            "--foot", Config.appearance.appTheming.foot ? "1" : "0",
            "--kitty", Config.appearance.appTheming.kitty ? "1" : "0"
        ];
        applyProc.running = true;
    }

    Component.onCompleted: applySoon(true)

    Timer {
        id: debounceTimer

        interval: 250
        onTriggered: root.applyNow()
    }

    FileView {
        path: `${Paths.state}/scheme.json`
        watchChanges: true
        onLoaded: root.applySoon()
        onFileChanged: root.applySoon()
    }

    Process {
        id: applyProc

        stdout: StdioCollector {}
        stderr: StdioCollector {}

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.warn("[AppTheming] apply failed", exitCode, exitStatus);
            }

            if (root.pendingApply) {
                root.pendingApply = false;
                debounceTimer.restart();
            }
        }
    }
}
