This repository is AI-managed. These rules are for its owner's own agents and don't apply to anyone else's.

## Tenets

Set by the owner. Only the owner adds, changes or removes one.

1. Wrap agent view, never recreate it. Agent view draws the list and keeps all its features, and avwrap only changes what happens when a session is opened.
2. avwrap fills two slots, the list on the left and the opened session on the right. When avwrap creates the session, the list is 49 columns wide and the right pane takes the rest (2026-12-16). After that, how they're laid out is the user's to arrange.
3. One tmux session with a fixed name, so the user can always come back to it, created when it doesn't exist.
4. Every way agent view opens a session opens it on the right: Enter, the right arrow, Ctrl+right arrow and a click.

## Decisions

Made by agents while building it, not tenets, so they can change.

- Input is caught by tmux bindings and the screen is read, because agent view (Claude Code 2.1.337) opens a session inside its own process, with no hook, setting or command to replace. If Claude Code adds a hook for it, use that instead.
- When avwrap isn't sure what a click is on, or two sessions could be the row, it passes the input to agent view, which then opens the session in place. Opening the wrong session would be worse. Enter and the arrows are the exception below.
- avwrap runs on the user's usual tmux server, so `agents` shows in `tmux ls` like any other session. Its root-table bindings check for the list's pane (`@avwrap-target`) before doing anything, and fall back to tmux's defaults elsewhere. `mouse on` does reach every session, which the owner accepted (2026-12-15). `avwrap stop` puts tmux's defaults back. `AVWRAP_TMUX_SOCKET` moves it all to another server, for tests.
- Clicks are caught on every press: tmux sends the second and third press of a quick double or triple click as SecondClick1Pane and TripleClick1Pane, never MouseDown1Pane, and DoubleClick1Pane passes the second press on again. Catching only MouseDown1Pane let a double click open the session in place (seen by the owner, 2026-12-16).
- tmux's own bindings for the keys avwrap takes over are read once, before avwrap's first bind, into `~/.local/state/avwrap-tmux-defaults.conf`, and are what avwrap does outside the list's pane and what `avwrap stop` puts back.
- Every key or click that goes to agent view instead of the right pane, and every session opened on the right, is logged in `~/.local/state/avwrap.log`, so a session opened in place can be explained afterwards. After each session it opens on the right, `avwrap watch` checks the list's pane for three seconds and logs any session that shows there, with how long after.
- The list's end is found from the "describe a task" box's two rule lines. A capture has come back without them (owner, 2026-12-16), which made a click read as below the list and opened the session in place. So `screen()` captures again briefly when they're missing, and without them every line counts, with `row_name()` telling session rows from the rest.
- The list keeps its width when the window changes size, and the right pane takes the change (owner, 2026-12-19: « Yes »), since tmux otherwise shares a resize between both panes in proportion and moving the terminal to a smaller screen shrank the list. The session's `window-resized` hook gives the list back the width kept, and its `window-layout-changed` hook keeps the list's new width whenever the layout changes at an unchanged window size, so a border the user drags sets the width kept, as tenet 2 leaves the layout to the user.
- The session is created at the size of the terminal or tmux client that will show it, because tmux scales both panes when a client of another size attaches, which turned the list's 49 columns into 127 on a 236-column screen.
- Enter and the arrows open on the right whenever exactly one session row is selected, unless agent view's footer names another use for Enter ("enter to create" while typing a task, "enter to expand" or "enter to collapse"), looked for among the footer's " · " parts, cut short included. An earlier check took Enter only when the footer said "enter to open", and broke when a running session's footer read "session still running · ctrl+x to stop · enter…" in the 49-column list, opening Chief* in place. The owner accepted the risk that an agent view screen avwrap doesn't know, where Enter confirms something while a row is selected, opens that row on the right instead (owner, 2026-12-17).
- When a session opens on the right, avwrap moves the keyboard to the right pane, as prefix + arrow would (owner, 2026-12-16), and the user clicks or switches back to the list.
- Sessions are looked up with `claude agents --json --all`, since plain `--json` leaves out some finished sessions that agent view still lists, and `claude attach` brings those back.
- A session can show in the list before `claude agents --json` lists it under the name shown: one just created from the task box shows first under its task, then under the name Claude gives it, with the list lagging behind that rename, and one started elsewhere showed about 3 s before it was listed (owner, 2026-12-18). Passing the input on opened those in place, and waiting in the foreground froze tmux on a click. So when no session matches, avwrap keeps the input from agent view and `avwrap later` reads the row again in the background every 0.5 s, for up to 15 s, opening the session on the right once it's listed. If it never is, the input is dropped and the log says so.
- Pressing the left arrow in the right pane gives a second agent view there. That's `claude attach`'s own behaviour, left as is.
- The owner's PCs get avwrap as a package, built by kelno/nixos from this repo's flake at the commit its `flake.lock` pins, the same on every PC (owner, 2026-12-17: « le package, c'est ma solution préférée »). So a pushed commit reaches them only after `nix flake update claude-agents-view-tmux` there and an apply, which NixOS Setup does.
- The tmux bindings run avwrap by the path it was started from (`/run/current-system/sw/bin/avwrap` on those PCs), through its own shebang, so they keep working when an update replaces the package and a garbage collection removes the old one.

## Checks

There are no tests. After a change, try it in a throwaway tmux server (`AVWRAP_TMUX_SOCKET=<name>`), with a throwaway session listed through `--cwd`: Enter, the right arrow, Ctrl+right arrow and a single, double and triple click on a session row open it on the right, and typing a new task, headers and the right pane behave as in plain agent view, and `avwrap stop` leaves tmux's default bindings and `mouse off` on a server that keeps other sessions. `uvx ruff check` and `uvx ruff format` keep the script clean, and `nix build` checks the package.
