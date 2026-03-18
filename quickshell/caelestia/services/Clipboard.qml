pragma Singleton

import qs.config
import qs.services
import qs.utils
import Caelestia
import Quickshell
import Quickshell.Io
import QtQuick
import "../utils/scripts/fuzzysort.js" as Fuzzy

Singleton {
    id: root

    property list<var> entries: []
    property bool available: true
    property bool dirty: true
    property bool pendingRefresh
    property string lastError: ""
    property double lastRefreshAt
    readonly property bool refreshing: readProc.running

    readonly property list<var> preparedEntries: entries.map(entry => ({
        item: entry,
        text: Fuzzy.prepare(entry.searchText)
    }))

    function ensureDaemon(): void {
        if (!Config.clipboard.startDaemon)
            return;

        Quickshell.execDetached(["bash", `${Quickshell.shellDir}/scripts/clipboard/start-watchers.sh`, "caelestia"]);
    }

    function isVisible(): bool {
        for (const visibilities of Visibilities.screens.values()) {
            if (visibilities?.clipboard || (visibilities?.launcher && LauncherState.forcedMode === "clipboard"))
                return true;
        }
        return false;
    }

    function parseEntry(line: string): var {
        const splitIndex = line.indexOf("\t");
        const id = splitIndex === -1 ? line : line.slice(0, splitIndex);
        const preview = splitIndex === -1 ? line : line.slice(splitIndex + 1);
        const imageMatch = preview.match(/(\d+)x(\d+)/);
        const isBinary = preview.startsWith("[[") && preview.endsWith("]]");
        const isImage = imageMatch !== null;
        const compact = preview.replace(/\s+/g, " ").trim();

        return {
            id,
            raw: line,
            preview,
            compact,
            isBinary,
            isImage,
            label: isImage ? qsTr("Image %1x%2").arg(imageMatch[1]).arg(imageMatch[2]) : (isBinary ? qsTr("Binary content") : compact),
            searchText: `${compact} ${id}`.trim()
        };
    }

    function query(search: string): list<var> {
        let filtered = entries.filter(entry => Config.clipboard.includeImages || !entry.isImage);
        if (!search || search.trim() === "")
            return filtered.slice(0, Config.clipboard.maxShown);

        const prepared = preparedEntries
            .filter(prepared => Config.clipboard.includeImages || !prepared.item.isImage)
            .slice(0, Config.clipboard.searchWindow);
        return Fuzzy.go(search.trim(), prepared, {
            all: true,
            key: "text"
        }).map(result => result.obj.item).slice(0, Config.clipboard.maxShown);
    }

    function restore(entry: var): void {
        if (!entry)
            return;

        Quickshell.execDetached(["bash", "-lc", "printf '%s' \"$1\" | cliphist decode | wl-copy", "_", entry.raw]);
        Toaster.toast(qsTr("Clipboard restored"), entry.label, entry.isImage ? "image" : "content_paste", Toast.Success);
        markDirty();
    }

    function removeLocal(raw: string): void {
        const next = [];
        for (const entry of root.entries)
            if (entry.raw !== raw)
                next.push(entry);
        root.entries = next;
    }

    function deleteEntry(entry: var): void {
        if (!entry)
            return;

        removeLocal(entry.raw);
        Quickshell.execDetached(["bash", "-lc", "printf '%s' \"$1\" | cliphist delete", "_", entry.raw]);
        markDirty();
    }

    function clear(): void {
        root.entries = [];
        root.dirty = false;
        wipeProc.running = true;
    }

    function markDirty(): void {
        root.dirty = true;
        if (Config.clipboard.autoRefresh && isVisible())
            delayedRefresh.restart();
    }

    function refresh(force = false): void {
        const now = Date.now();
        if (readProc.running) {
            pendingRefresh = true;
            return;
        }

        if (!force && !root.dirty && now - root.lastRefreshAt < Config.clipboard.staleMs)
            return;

        if (!force && now - root.lastRefreshAt < Config.clipboard.debounceMs) {
            delayedRefresh.restart();
            return;
        }

        readProc.buffer = [];
        root.dirty = false;
        pendingRefresh = false;
        readProc.running = true;
    }

    IpcHandler {
        target: "clipboard"

        function refresh(): void {
            root.refresh();
        }

        function count(): string {
            return `${root.entries.length}`;
        }
    }

    Timer {
        id: delayedRefresh

        interval: Config.clipboard.debounceMs
        onTriggered: root.refresh()
    }

    Timer {
        id: visibleRefreshTimer

        interval: Config.clipboard.visiblePollMs
        repeat: true
        running: true
        onTriggered: {
            if (root.isVisible())
                root.refresh();
        }
    }

    Process {
        id: wipeProc

        command: ["cliphist", "wipe"]

        onExited: exitCode => {
            if (exitCode === 0) {
                Toaster.toast(qsTr("Clipboard cleared"), qsTr("Clipboard history was wiped"), "delete_sweep", Toast.Success);
                root.refresh(true);
            }
        }
    }

    Process {
        id: readProc

        property list<var> buffer: []
        command: ["cliphist", "list"]

        stdout: SplitParser {
            onRead: line => readProc.buffer.push(root.parseEntry(line))
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                root.available = true;
                root.lastError = "";
                root.entries = readProc.buffer;
                root.lastRefreshAt = Date.now();
                return;
            }

            root.available = false;
            root.entries = [];
            root.lastError = qsTr("cliphist list failed (%1)").arg(exitCode);
            console.warn("[Clipboard]", root.lastError, exitStatus);
        }

        onRunningChanged: {
            if (!running && root.pendingRefresh) {
                root.pendingRefresh = false;
                delayedRefresh.restart();
            }
        }
    }

    Connections {
        target: Quickshell

        function onClipboardTextChanged(): void {
            if (Config.clipboard.autoRefresh)
                root.markDirty();
        }
    }

    Component.onCompleted: {
        ensureDaemon();
        refresh(true);
    }
}
