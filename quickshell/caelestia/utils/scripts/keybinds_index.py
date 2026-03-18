#!/usr/bin/env python3
import json
import os
import sys
from pathlib import Path


def format_combo(modifiers: str, key: str) -> str:
    mod = modifiers.strip()
    key = key.strip()
    if not mod:
        return key
    parts = [p.strip() for p in mod.split("+") if p.strip()]
    mapped = []
    for part in parts:
        mapped.append({
            "Super": "Mod",
            "SUPER": "Mod",
            "Ctrl": "Ctrl",
            "ALT": "Alt",
            "Alt": "Alt",
            "SHIFT": "Shift",
            "Shift": "Shift",
        }.get(part, part))
    mapped.append(key)
    return " + ".join(mapped)


def infer_icon(text: str) -> str:
    t = text.lower()
    rules = [
        ("clipboard", "content_paste_search"),
        ("browser", "language"),
        ("helium", "language"),
        ("firefox", "language"),
        ("ghostty", "terminal"),
        ("terminal", "terminal"),
        ("file manager", "folder"),
        ("explorer", "folder"),
        ("settings", "settings"),
        ("control center", "settings"),
        ("dashboard", "dashboard"),
        ("launcher", "search"),
        ("search", "search"),
        ("emoji", "sentiment_satisfied"),
        ("sidebar", "dock_to_right"),
        ("audio", "volume_up"),
        ("volume", "volume_up"),
        ("media", "music_note"),
        ("record", "radio_button_checked"),
        ("screenshot", "screenshot_monitor"),
        ("screen", "screenshot_monitor"),
        ("notification", "notifications"),
        ("workspace", "grid_view"),
        ("window", "crop_square"),
        ("lock", "lock"),
        ("session", "power_settings_new"),
        ("power", "power_settings_new"),
        ("bluetooth", "settings_bluetooth"),
        ("network", "router"),
        ("keyboard", "keyboard_command_key"),
        ("cheatsheet", "help"),
    ]
    for needle, icon in rules:
        if needle in t:
            return icon
    return "keyboard_command_key"


def infer_section(text: str) -> str:
    t = text.lower()
    rules = [
        ("launcher", "Launcher"),
        ("search", "Launcher"),
        ("clipboard", "Launcher"),
        ("emoji", "Launcher"),
        ("dashboard", "Shell"),
        ("control center", "Shell"),
        ("settings", "Shell"),
        ("overview", "Shell"),
        ("session", "System"),
        ("lock", "System"),
        ("power", "System"),
        ("logout", "System"),
        ("reboot", "System"),
        ("shutdown", "System"),
        ("record", "Media"),
        ("screenshot", "Media"),
        ("screen", "Media"),
        ("audio", "Media"),
        ("volume", "Media"),
        ("media", "Media"),
        ("music", "Media"),
        ("workspace", "Workspaces"),
        ("special workspace", "Workspaces"),
        ("window", "Windows"),
        ("killactive", "Windows"),
        ("fullscreen", "Windows"),
        ("floating", "Windows"),
        ("browser", "Apps"),
        ("helium", "Apps"),
        ("firefox", "Apps"),
        ("ghostty", "Apps"),
        ("terminal", "Apps"),
        ("file manager", "Apps"),
        ("explorer", "Apps"),
        ("bluetooth", "System"),
        ("network", "System"),
        ("vpn", "System"),
        ("keyboard", "Input"),
        ("mouse", "Input"),
        ("touchpad", "Input"),
    ]
    for needle, section in rules:
        if needle in t:
            return section
    return "Other"


def normalize_title(title: str) -> str:
    normalized = title.replace("[hidden]", "").replace("(fallback)", "")
    return " ".join(normalized.split()).strip().lower()


def parse_file(path: Path, source: str):
    items = []
    if not path.exists():
        return items

    for line_no, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1):
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        if "=" not in line:
            continue

        left, right = line.split("=", 1)
        bind_type = left.strip()
        if not bind_type.startswith("bind"):
            continue

        content, _, comment = right.partition("#")
        parts = [p.strip() for p in content.split(",")]
        if len(parts) < 2:
            continue

        modifier = parts[0]
        key = parts[1]
        title = comment.strip()
        dispatcher = ""
        action = ""

        if bind_type == "bindd":
            title = title or (parts[2] if len(parts) > 2 else "")
            dispatcher = parts[3] if len(parts) > 3 else ""
            action = ", ".join(parts[4:]).strip()
        else:
            dispatcher = parts[2] if len(parts) > 2 else ""
            action = ", ".join(parts[3:]).strip()
            title = title or action or dispatcher or bind_type

        if not title:
            title = bind_type

        haystack = " ".join(filter(None, [title, dispatcher, action, bind_type]))
        items.append({
            "combo": format_combo(modifier, key),
            "title": title,
            "dispatcher": dispatcher,
            "command": action,
            "section": infer_section(haystack),
            "source": source,
            "path": str(path),
            "line": line_no,
            "bindType": bind_type,
            "icon": infer_icon(haystack),
            "raw": raw.strip(),
        })

    return items


def main():
    paths = sys.argv[1:]
    if not paths:
        paths = [
            os.path.expanduser("~/.config/hypr/hyprland/keybinds.conf"),
            os.path.expanduser("~/.config/hypr/custom/keybinds.conf"),
        ]

    labels = ["Main", "Custom", "Extra"]
    items = []
    for idx, raw_path in enumerate(paths):
        path = Path(os.path.expanduser(raw_path))
        source = labels[idx] if idx < len(labels) else path.name
        items.extend(parse_file(path, source))

    # Prefer the user-facing binding when a hidden/fallback line exists for the same combo/action.
    grouped = {}
    for item in items:
        key = (item["combo"], normalize_title(item["title"]))
        grouped.setdefault(key, []).append(item)

    filtered = []
    for group_items in grouped.values():
        visible = [
            item for item in group_items
            if "[hidden]" not in item["title"].lower() and "(fallback)" not in item["title"].lower()
        ]
        if visible:
            filtered.extend(visible)
        else:
            filtered.append(group_items[0])

    items = filtered

    section_order = {
        "Launcher": 0,
        "Shell": 1,
        "System": 2,
        "Windows": 3,
        "Workspaces": 4,
        "Media": 5,
        "Apps": 6,
        "Input": 7,
        "Other": 8,
    }
    items.sort(key=lambda item: (
        section_order.get(item["section"], 999),
        item["combo"].lower(),
        item["title"].lower(),
        item["line"],
    ))
    print(json.dumps(items, ensure_ascii=True))


if __name__ == "__main__":
    main()
