#!/usr/bin/env bash
set -euo pipefail

qs_config="${1:-caelestia}"

start_watch() {
    local mime_type="$1"
    local pattern="wl-paste --type ${mime_type} --watch bash -c cliphist store && qs -c ${qs_config} ipc call clipboard refresh"

    if pgrep -u "${USER}" -af "wl-paste --type ${mime_type} --watch" >/dev/null; then
        return 0
    fi

    setsid -f wl-paste --type "${mime_type}" --watch bash -c "cliphist store && qs -c ${qs_config} ipc call clipboard refresh"
}

start_watch text
start_watch image

qs -c "${qs_config}" ipc call clipboard refresh >/dev/null 2>&1 || true
