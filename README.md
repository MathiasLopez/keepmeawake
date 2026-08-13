# keepmeawake

A tiny, dependency-free CLI to keep your Mac awake — indefinitely or for a set number of minutes — with `start` / `status` / `stop` control.

It's a friendly wrapper around macOS's built-in [`caffeinate`](https://ss64.com/mac/caffeinate.html). Plain `caffeinate` runs in the foreground and forgets everything the moment you close the terminal; `keepmeawake` runs it in the background, remembers the PID and the countdown, and lets you check or cancel it later from any shell.

## Features

- ☕️ Keep the Mac awake **indefinitely** or for **N minutes**.
- 📊 `status` shows the running PID and the time remaining.
- 🛑 `stop` cancels it cleanly.
- 🧹 Self-healing state: if the background process already ended, the next command notices and cleans up.
- 🪶 No dependencies beyond macOS itself — pure `bash` + `caffeinate`.

## Requirements

- **macOS** (any recent version). `caffeinate` ships with the OS.
- `bash` (the system `/bin/bash` 3.2 is enough — no bash 4+ features are used).

The script checks for `caffeinate` on startup and exits with a clear message if it isn't found.

## Installation

Clone the repo (or just download `keepmeawake.sh`) and put it on your `PATH` under the name `keepmeawake`.

```bash
git clone https://github.com/<your-user>/keepmeawake.git
cd keepmeawake
chmod +x keepmeawake.sh
```

Then pick one of the following.

**Option A — install script** (easiest)

```bash
./install.sh
```

It symlinks `keepmeawake` into `/usr/local/bin` (or `~/.local/bin` if that isn't writable), makes the script executable, and warns you if the chosen directory isn't on your `PATH`. Uninstall any time with `./install.sh --uninstall`.

**Option B — symlink manually into a directory already on your `PATH`**

```bash
# /usr/local/bin exists on most Macs and is on PATH
ln -s "$PWD/keepmeawake.sh" /usr/local/bin/keepmeawake
```

If `/usr/local/bin` isn't writable, use a personal bin dir:

```bash
mkdir -p "$HOME/.local/bin"
ln -s "$PWD/keepmeawake.sh" "$HOME/.local/bin/keepmeawake"
# make sure it's on PATH (add to ~/.zshrc if needed):
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
```

**Option C — shell alias** (no symlink)

```bash
echo "alias keepmeawake='$PWD/keepmeawake.sh'" >> ~/.zshrc
source ~/.zshrc
```

Verify it's installed:

```bash
keepmeawake status
```

Using a symlink or alias means `git pull` updates the tool in place — no reinstall needed.

## Usage

```
keepmeawake            Keep the Mac awake indefinitely
keepmeawake <minutes>  Keep the Mac awake for N minutes
keepmeawake status     Show current status (PID + time remaining)
keepmeawake stop       Stop keeping the Mac awake
```

### Examples

```bash
# Stay awake until you stop it
$ keepmeawake
✓ Mac will stay awake indefinitely.
  PID: 48213

# Stay awake for 90 minutes
$ keepmeawake 90
✓ Mac will stay awake for 90 minutes.
  PID: 48231

# Check how much time is left
$ keepmeawake status
✓ keepmeawake is running
  PID: 48231
  Time remaining: 1h 27m

# Stop early
$ keepmeawake stop
✓ keepmeawake stopped.
```

Only one session runs at a time — starting again while one is active just shows its status.

## How it works

`keepmeawake` launches `caffeinate` in the background and records a little state under `~/.keepmeawake/`:

| File | Contents |
|------|----------|
| `pid` | PID of the background `caffeinate` process |
| `start` | Unix timestamp when it started |
| `duration` | Requested duration in seconds (`0` = indefinite) |

- `status` reads those files and computes the remaining time. Before trusting the PID it verifies the process is still alive **and** is actually `caffeinate` (guarding against the OS recycling the PID for an unrelated process).
- `stop` sends `SIGTERM` to that PID and clears the state.
- When a timed session ends on its own, the state files are left behind but the next command detects the dead process and removes them automatically.

Under the hood the awake session is:

```
caffeinate -dimsu            # indefinite
caffeinate -dimsu -t <secs>  # timed
```

| Flag | Meaning |
|------|---------|
| `-d` | Prevent the **display** from sleeping |
| `-i` | Prevent the system from **idle** sleeping |
| `-m` | Prevent the **disk** from idle sleeping |
| `-s` | Prevent the system from sleeping (on AC power) |
| `-u` | Declare the **user** is active |
| `-t` | Timeout in **seconds** |

## Caveats

- Closing the laptop lid on **battery** power can still force sleep regardless of `caffeinate`; this is expected macOS behavior.
- State lives per-user in `$HOME/.keepmeawake`, so one session per user account.

## Uninstall

If you installed with the script:

```bash
./install.sh --uninstall
rm -rf ~/.keepmeawake   # remove leftover state
```

Manual install (symlink or alias):

```bash
# remove the symlink (or delete the alias line from ~/.zshrc)
rm -f /usr/local/bin/keepmeawake   # or ~/.local/bin/keepmeawake

# remove leftover state
rm -rf ~/.keepmeawake
```

## License

MIT — see [LICENSE](LICENSE). <!-- add a LICENSE file before publishing -->
