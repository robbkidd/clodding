#!/bin/bash
# Reads Claude's response and speaks any TTS summary block aloud.
# Expects JSON on stdin with a `last_assistant_message` field.
# Looks for a block in the response of the form: <!-- TTS: ... -->
#
# Toggle the hook on/off without editing config by hand:
#   tts.sh --toggle | --on | --off | --status

CONFIG="$(dirname "$0")/config.json"

read_enabled() {
    # Default false (opt-in) when config missing, unreadable, or malformed; only an explicit `true` enables it.
    [ -f "$CONFIG" ] || { echo "false"; return; }
    jq -r 'if type == "object" and .enabled == true then "true" else "false" end' "$CONFIG" 2>/dev/null || echo "false"
}

set_enabled() {
    local val="$1"
    local tmp
    tmp="$(mktemp "${CONFIG}.XXXXXX")"
    local existing="{}"
    if [ -f "$CONFIG" ]; then
        existing="$(jq 'if type == "object" then . else {} end' "$CONFIG" 2>/dev/null || echo "{}")"
    fi
    echo "$existing" | jq --argjson val "$val" '.enabled = $val' > "$tmp"
    mv "$tmp" "$CONFIG"
}

case "$1" in
    --on)
        set_enabled true
        echo "TTS summary: enabled"
        exit 0
        ;;
    --off)
        set_enabled false
        echo "TTS summary: disabled"
        exit 0
        ;;
    --toggle)
        if [ "$(read_enabled)" = "true" ]; then
            set_enabled false
            echo "TTS summary: disabled"
        else
            set_enabled true
            echo "TTS summary: enabled"
        fi
        exit 0
        ;;
    --status)
        echo "TTS summary: $([ "$(read_enabled)" = "true" ] && echo enabled || echo disabled)"
        exit 0
        ;;
esac

# Hook path: bail early when disabled.
if [ "$(read_enabled)" != "true" ]; then
    exit 0
fi

INPUT=$(cat)

MESSAGE=$(jq -r '.last_assistant_message // ""' <<< "$INPUT" 2>/dev/null)

if [ -z "$MESSAGE" ]; then
    exit 0
fi

TTS_TEXT=$(echo "$MESSAGE" | tail -5 | sed -n 's/^<!-- TTS: \(.*\) -->$/\1/p' | tail -1)

if [ -z "$TTS_TEXT" ]; then
    exit 0
fi

# nohup + disown fully detach `say` so it keeps speaking after the hook exits.
nohup say "$TTS_TEXT" >/dev/null 2>&1 &
disown

exit 0
