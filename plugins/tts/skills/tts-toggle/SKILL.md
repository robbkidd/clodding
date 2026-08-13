---
name: tts-toggle
description: Toggle the spoken TTS summary hook on/off. Use when the user wants to mute, unmute, pause, resume, enable, or disable spoken response summaries during a Claude Code session.
user-invocable: true
---

# tts-toggle

Toggle the spoken TTS summary (the `say` hook that reads each response's `<!-- TTS: ... -->` block aloud).

## Toggle

Run with the Bash tool:

```bash
bash "${CLAUDE_PLUGIN_ROOT}"/hooks/tts-summary/tts.sh --toggle
```

Report the output to the user. The command prints one of:
- `TTS summary: enabled` — summaries will be spoken
- `TTS summary: disabled` — summaries are muted

## Explicit on/off/status

When the user names a specific state instead of "toggle", use the matching flag:

```bash
bash "${CLAUDE_PLUGIN_ROOT}"/hooks/tts-summary/tts.sh --on      # force enable
bash "${CLAUDE_PLUGIN_ROOT}"/hooks/tts-summary/tts.sh --off     # force disable
bash "${CLAUDE_PLUGIN_ROOT}"/hooks/tts-summary/tts.sh --status  # report current state
```

## Notes

- State lives in `hooks/tts-summary/config.json` inside this plugin (`{"enabled": true|false}`).
- Takes effect on the next response — the Stop hook re-reads config each fire, so no session restart needed.
- This is a master switch. When disabled the hook exits early and `say` never runs.
