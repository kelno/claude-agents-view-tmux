# claude-agents-view-tmux

*This project is vibe-coded: Claude wrote it.*

Claude Code's agent view (`claude agents`) in a tmux split. The list stays in the left pane, and the session you open shows in the right pane, instead of taking the list's place.

Agent view itself draws the list and keeps all its features. This tool changes only where an opened session shows.

## Requirements

- Claude Code with agent view (tested with 2.1.337)
- tmux 3.2 or later (tested with 3.7b)
- Python 3.10 or later, as `python3`, unless you install it with Nix

With Nix, `nix run github:kelno/claude-agents-view-tmux` runs it, and the flake's `packages.<system>.default` installs it.

## Use

```sh
./avwrap
```

It takes you to the tmux session `agents`, creating it first if it doesn't exist: from a plain terminal it attaches, and from inside tmux it switches your client there. Run it again later to come back to the same session. Options after `avwrap` go to `claude agents`, so `./avwrap --cwd ~/code` lists only the sessions started under `~/code`.

In the left pane, open a session the way you would in agent view: Enter, the right arrow, Ctrl+right arrow, or a click on its row. It opens in the right pane, and the keyboard moves there with it. Opening another session replaces it there, and the session you left keeps running.

If agent view quits in the left pane, the pane says so: Enter reopens it, and Escape or Ctrl+D closes avwrap, as `./avwrap stop` does.

`./avwrap open URL` opens a link to a background session of this PC in the right pane, and any other link in the browser `AVWRAP_BROWSER` names. A stopped session opens too, which starts it again, waiting for your message, and a session already open in a pane is brought into view there. Set it as your system's handler for web links, and a session link clicked in a Claude Code session opens on the right. A link clicked elsewhere in a terminal also needs tmux's `set -as terminal-features ',*:hyperlinks'` and a terminal that allows escape-sequence links (D-09). To have the terminal come to the front too, set `AVWRAP_RAISE` to a command that raises a window: avwrap runs it with the process id of each tmux client showing the `agents` session, or with none when no terminal shows it.

`./avwrap stop` closes the `agents` session and puts back tmux's own bindings, saved in `~/.local/state/avwrap-tmux-defaults.conf` before avwrap first changed them, and its mouse setting. Your Claude Code sessions keep running.

avwrap creates the list 49 columns wide, with the right pane taking the rest. When the window changes size, the list keeps its width and the right pane takes the change; drag the border between them and the list keeps its new width. The two panes are a normal tmux window, so resize or rearrange them as you like.

## How it works

Agent view opens a session inside its own process. There is no hook, setting or command to replace, so avwrap catches the input before agent view sees it:

1. tmux binds Enter, the right arrow, Ctrl+right arrow and the left click, including the later presses of a double or triple click.
2. In the list pane, avwrap reads the screen. If the key or click lands on exactly one session row, it looks up that session's id with `claude agents --json --all` and runs `claude attach <id>` in the right pane.
3. In every other case the input goes to agent view unchanged: typing a new task, headers, the right pane, a row it can't match.

The bindings live on your usual tmux server. Outside the list's pane they do what tmux does by default, so your other sessions behave as before, with one exception: avwrap turns on tmux's `mouse` option for the whole server, since tmux only lets a binding see clicks with it on. A click then selects the pane under it, and selecting text with the mouse needs Shift held. To keep all this off your usual server, set `AVWRAP_TMUX_SOCKET=<name>` and avwrap uses `tmux -L <name>` instead.

## Limits

Why each part is the way it is: [docs/decisions](docs/decisions/README.md).

When a session opens in place anyway, `~/.local/state/avwrap.log` says why the key or click went to agent view.

- It reads agent view's screen: the `❯` marker on the selected row, the footer, and the pane title. A Claude Code update can change those. avwrap then passes the input through, and sessions open in place as they do without it (D-01).
- Enter, → and Ctrl+→ on a selected session open it on the right unless the footer says Enter does something else there (creating a task, expanding a group). On a screen of agent view avwrap doesn't know, where Enter confirms something while a session is selected, it opens that session on the right instead (D-03).
- It matches a row to a session by name. When the pane is too narrow to show the whole name and two sessions could match, the session opens in place (D-03).
- Pressing the left arrow in the right pane opens a second agent view there, because that's what `claude attach` does (D-06).

## License

MIT
