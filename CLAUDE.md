This repository is AI-managed. These rules are for its owner's own agents and don't apply to anyone else's.

## Tenets

Set by the owner. Only the owner adds, changes or removes one.

1. Wrap agent view, never recreate it. Agent view draws the list and keeps all its features, and avwrap only changes what happens when a session is opened.
2. avwrap fills two slots, the list on the left and the opened session on the right. When avwrap creates the session, the list is 49 columns wide and the right pane takes the rest (2026-12-16). After that, how they're laid out is the user's to arrange.
3. One tmux session with a fixed name, so the user can always come back to it, created when it doesn't exist.
4. Every way agent view opens a session opens it on the right: Enter, the right arrow, Ctrl+right arrow and a click.

## Decisions

Decisions about the code are records in `docs/decisions/`, listed in its `README.md`.

## Checks

There are no tests. After a change, try it in a throwaway tmux server (`AVWRAP_TMUX_SOCKET=<name>`), with a throwaway session listed through `--cwd`: Enter, the right arrow, Ctrl+right arrow and a single, double and triple click on a session row open it on the right, and typing a new task, headers and the right pane behave as in plain agent view, and `avwrap stop` leaves tmux's default bindings and `mouse off` on a server that keeps other sessions. `uvx ruff check` and `uvx ruff format` keep the script clean, and `nix build` checks the package.
