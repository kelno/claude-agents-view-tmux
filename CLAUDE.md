This repository is AI-managed. These rules are for its owner's own agents and don't apply to anyone else's.

## Tenets

Set by the owner. Only the owner adds, changes or removes one.

1. Wrap agent view, never recreate it. Agent view draws the list and keeps all its features, and avwrap only changes what happens when a session is opened.
2. avwrap fills two slots, the list on the left and the opened session on the right. How they're laid out is the user's to arrange.
3. One tmux session with a fixed name, so the user can always come back to it, created when it doesn't exist.
4. Every way agent view opens a session opens it on the right: Enter, the right arrow and a click.

## Decisions

Made by agents while building it, not tenets, so they can change.

- Input is caught by tmux bindings and the screen is read, because agent view (Claude Code 2.1.337) opens a session inside its own process, with no hook, setting or command to replace. If Claude Code adds a hook for it, use that instead.
- When avwrap isn't sure what a key or click is on, it passes it to agent view, which then opens the session in place. Opening the wrong session would be worse.
- avwrap runs on its own tmux server, so its root-table bindings and `mouse on` never reach the user's other tmux sessions.
- Sessions are looked up with `claude agents --json --all`, since plain `--json` leaves out some finished sessions that agent view still lists, and `claude attach` brings those back.
- Pressing the left arrow in the right pane gives a second agent view there. That's `claude attach`'s own behaviour, left as is.

## Checks

There are no tests. After a change, try it in a throwaway tmux server: Enter, the right arrow and a click on a session row open it on the right, and typing a new task, headers and the right pane behave as in plain agent view. `uvx ruff check` and `uvx ruff format` keep the script clean.
