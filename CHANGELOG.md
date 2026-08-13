# Changelog

## tts 0.1.0

Initial release.

**New:**
- `hooks/tts-summary` Stop hook that speaks the `<!-- TTS: ... -->` line from each response aloud, disabled by default
- `skills/tts-toggle` to mute/unmute the hook mid-session

## guard 0.1.0

Initial release.

**New:**
- `hooks/branch-guard` denies `Edit`/`Write`/`NotebookEdit` while on the repo's default branch, exempting `./tmp/`
- `hooks/find-guard` denies `Bash` `find` commands rooted at `/`

## prose 0.1.0

Initial release.

**New:**
- `skills/make-fit-for-human-consumption` de-Claude editing pass for bot-generated drafts
