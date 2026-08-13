# robbkidd-clodding

Some of my maybe-useful Claude reins, plus a marketplace listing for the
external plugins I actually use.

## Install

```bash
/plugin marketplace add robbkidd/clodding
```

Then install whichever plugins you want:

```bash
/plugin install tts@robbkidd-clodding
/plugin install guard@robbkidd-clodding
/plugin install prose@robbkidd-clodding
```

Local dev, before pushing:

```bash
/plugin marketplace add file:///absolute/path/to/clodding
```

## Plugins

### tts — Attention-Getting Text-to-Speech (macOS)

Instead of a beep when the bot has achieved some goal and awaits further
instructions (the Stop state), have the bot speak a very short summary of
what transpired.

- **hooks/tts-summary** :: Stop hook that speaks aloud a `<!-- TTS: ... -->`
  line from each response. Disabled by default.
  - Requires:
    - macOS `say`
    - `jq`, for reading/writing the toggle state.
    - An addition to your CLAUDE.md to instruct Claude to produce a TTS
      summary. See the sample section below.
- **skills/tts-toggle** :: mute/unmute the TTS hook mid-session.

#### Sample CLAUDE.md section

Add something like this to your own CLAUDE.md:

```markdown
## Spoken Summary

End every response with a text-to-speech summary on its own line in this exact format:

    <!-- TTS: one concise sentence summarizing the response -->

Keep it under 20 words. Plain language, no markdown, no code.
Spell out acronyms as space-separated capital letters so macOS `say` pronounces each letter
individually (e.g., write "T T S" not "TTS", "A P I" not "API", "C L I" not "CLI").
```

### guard — Stay off main, stay in scope

- **hooks/branch-guard** :: `PreToolUse` hook that denies `Edit`/`Write`/`NotebookEdit`
  while the target repo sits on its default branch, so work starts on a
  branch instead of arriving there at commit time. Exempts `./tmp/` scratch
  files.
- **hooks/find-guard** :: `PreToolUse` hook that denies any `Bash` `find`
  command rooted at `/`, nudging toward a narrower starting point instead
  (`go env GOMODCACHE`, `git rev-parse --show-toplevel`, etc).
  - ⚠️ This "`PreToolUse` with a `Bash` matcher" hook likely [won't fire automatically](https://github.com/anthropics/claude-code/issues/16288) after install.
  - Workaround:
    - symlink `hooks/find-guard/find-guard.sh` into `~/.claude/hooks/find-guard/`
    - in your own `settings.json`: add a `PreToolUse` entry with matcher `"Bash"` pointing at that symlink
  - A `SessionStart` hook will check for drift in this wiring and will inform Claude on how to fix it, but it ought not to nag you about it unprompted.

### prose — Stop it with the blather, Claude

- **skills/make-fit-for-human-consumption** :: de-Claude editing pass to make
  proofreading bot-generated drafts tolerable.

## Also in this marketplace

A few plugins from elsewhere that I use regularly, gathered here for
one-stop installing:

- **i-have-adhd** ([ayghri/i-have-adhd](https://github.com/ayghri/i-have-adhd))
- **learning-opportunities** ([DrCatHicks/learning-opportunities](https://github.com/DrCatHicks/learning-opportunities))
- **simple-english** ([AminBlg/SimpleEnglish](https://github.com/AminBlg/SimpleEnglish))
- **claude-hud** ([jarrodwatts/claude-hud](https://github.com/jarrodwatts/claude-hud))
