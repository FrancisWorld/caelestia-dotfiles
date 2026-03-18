pragma Singleton

import qs.services
import qs.utils
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property string scriptPath: `${Quickshell.env("HOME")}/.config/hypr/hyprland/scripts/fuzzel-emoji.sh`
    readonly property int maxShown: 30
    property list<var> entries: []
    property bool loaded: false

    function parseScript(text: string): list<var> {
        const marker = "### DATA ###";
        const idx = text.lastIndexOf(marker);
        if (idx === -1)
            return [];

        return text
            .slice(idx + marker.length)
            .split("\n")
            .map(line => root.parseEntry(line))
            .filter(entry => !!entry);
    }

    function parseEntry(line: string): var {
        const trimmed = line.trim();
        if (!trimmed)
            return null;

        const firstSpace = trimmed.indexOf(" ");
        const emoji = firstSpace === -1 ? trimmed : trimmed.slice(0, firstSpace);
        const metadata = firstSpace === -1 ? "" : trimmed.slice(firstSpace + 1).trim();
        const words = metadata ? metadata.split(/\s+/).filter(Boolean) : [];
        const titleWords = words.slice(0, 4);
        const keywordWords = words.slice(4, 16);
        const title = titleWords.join(" ") || qsTr("Emoji");
        const keywords = keywordWords.join(" ");
        const searchBlob = `${emoji} ${metadata}`.trim().toLowerCase();

        return {
            emoji,
            title,
            keywords,
            searchBlob
        };
    }

    function score(entry: var, terms: list<string>): int {
        let total = 0;

        for (const term of terms) {
            if (entry.emoji === term)
                total += 200;
            else if (entry.title.startsWith(term))
                total += 120;
            else if (entry.title.includes(term))
                total += 80;
            else if (entry.keywords.includes(term))
                total += 40;
            else if (entry.searchBlob.includes(term))
                total += 20;
            else
                return -1;
        }

        return total;
    }

    function query(search: string, limit = root.maxShown): list<var> {
        const normalized = (search || "").trim().toLowerCase();
        if (!normalized)
            return entries.slice(0, limit);

        const terms = normalized.split(/\s+/).filter(Boolean);
        return entries
            .map(entry => ({
                entry,
                score: root.score(entry, terms)
            }))
            .filter(result => result.score >= 0)
            .sort((a, b) => b.score - a.score)
            .slice(0, limit)
            .map(result => result.entry);
    }

    function restore(entry: var): void {
        if (!entry?.emoji)
            return;

        Quickshell.execDetached(["wl-copy", "-n", entry.emoji]);
    }

    FileView {
        path: root.scriptPath
        watchChanges: false

        onLoaded: {
            root.entries = root.parseScript(text());
            root.loaded = root.entries.length > 0;
        }

        onLoadFailed: {
            root.entries = [];
            root.loaded = false;
        }
    }
}
