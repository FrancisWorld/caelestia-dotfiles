import qs.components.misc
import qs.modules.controlcenter
import qs.services
import qs.config
import qs.utils
import Caelestia
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property bool launcherInterrupted
    readonly property var clipboardService: Config.clipboard.enabled ? Clipboard : null
    readonly property bool appThemingReady: AppTheming !== null
    readonly property bool hasFullscreen: Hypr.focusedWorkspace?.toplevels.values.some(t => t.lastIpcObject.fullscreen === 2) ?? false

    CustomShortcut {
        name: "controlCenter"
        description: "Open control center"
        onPressed: WindowFactory.create()
    }

    CustomShortcut {
        name: "controlCenterKeybinds"
        description: "Open control center on keybinds"
        onPressed: WindowFactory.create(null, {
            active: "keybinds"
        })
    }

    CustomShortcut {
        name: "showall"
        description: "Toggle launcher, dashboard and osd"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const v = Visibilities.getForActive();
            v.launcher = v.dashboard = v.osd = v.utilities = !(v.launcher || v.dashboard || v.osd || v.utilities);
        }
    }

    CustomShortcut {
        name: "dashboard"
        description: "Toggle dashboard"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const visibilities = Visibilities.getForActive();
            visibilities.dashboard = !visibilities.dashboard;
        }
    }

    CustomShortcut {
        name: "session"
        description: "Toggle session menu"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const visibilities = Visibilities.getForActive();
            visibilities.session = !visibilities.session;
        }
    }

    CustomShortcut {
        name: "launcher"
        description: "Toggle launcher"
        onPressed: root.launcherInterrupted = false
        onReleased: {
            if (!root.launcherInterrupted && !root.hasFullscreen) {
                const visibilities = Visibilities.getForActive();
                if (visibilities)
                    visibilities.launcher = !visibilities.launcher;
            }
            root.launcherInterrupted = false;
        }
    }

    CustomShortcut {
        name: "launcherInterrupt"
        description: "Interrupt launcher keybind"
        onPressed: root.launcherInterrupted = true
    }

    CustomShortcut {
        name: "clipboard"
        description: "Open clipboard history in launcher"
        onPressed: {
            if (root.hasFullscreen || !Config.clipboard.enabled)
                return;
            root.launcherInterrupted = true;
            const visibilities = Visibilities.getForActive();
            if (visibilities.launcher && LauncherState.forcedMode === "clipboard") {
                visibilities.launcher = false;
                LauncherState.clear();
                return;
            }
            visibilities.clipboard = false;
            visibilities.session = false;
            LauncherState.forcedMode = "clipboard";
            LauncherState.request("");
            Clipboard.refresh(true);
            visibilities.launcher = true;
        }
    }

    CustomShortcut {
        name: "emojiClipboard"
        description: "Open emoji picker in launcher"
        onPressed: {
            if (root.hasFullscreen)
                return;
            root.launcherInterrupted = true;
            const visibilities = Visibilities.getForActive();
            if (!visibilities)
                return;
            if (visibilities.launcher && LauncherState.forcedMode === "emoji") {
                visibilities.launcher = false;
                LauncherState.clear();
                return;
            }
            visibilities.clipboard = false;
            visibilities.session = false;
            LauncherState.forcedMode = "emoji";
            LauncherState.request("");
            visibilities.launcher = true;
        }
    }

    CustomShortcut {
        name: "googleLens"
        description: "Search selected region with Google Lens"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const visibilities = Visibilities.getForActive();
            if (!visibilities)
                return;
            Quickshell.execDetached([
                `${Quickshell.env("HOME")}/.config/hypr/hyprland/scripts/snip_to_search.sh`
            ]);
        }
    }


    CustomShortcut {
        name: "sidebar"
        description: "Toggle sidebar"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const visibilities = Visibilities.getForActive();
            visibilities.sidebar = !visibilities.sidebar;
        }
    }

    CustomShortcut {
        name: "utilities"
        description: "Toggle utilities"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const visibilities = Visibilities.getForActive();
            visibilities.utilities = !visibilities.utilities;
        }
    }

    IpcHandler {
        target: "drawers"

        function toggle(drawer: string): void {
            if (list().split("\n").includes(drawer)) {
                if (root.hasFullscreen && ["launcher", "session", "dashboard"].includes(drawer))
                    return;
                const visibilities = Visibilities.getForActive();
                visibilities[drawer] = !visibilities[drawer];
            } else {
                console.warn(`[IPC] Drawer "${drawer}" does not exist`);
            }
        }

        function list(): string {
            const visibilities = Visibilities.getForActive();
            return Object.keys(visibilities).filter(k => typeof visibilities[k] === "boolean").join("\n");
        }
    }

    IpcHandler {
        target: "controlCenter"

        function open(): void {
            WindowFactory.create();
        }

        function openKeybinds(): void {
            WindowFactory.create(null, {
                active: "keybinds"
            });
        }
    }

    IpcHandler {
        target: "toaster"

        function info(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Info);
        }

        function success(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Success);
        }

        function warn(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Warning);
        }

        function error(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Error);
        }
    }
}
