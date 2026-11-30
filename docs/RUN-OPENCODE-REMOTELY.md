# Run OpenCode remotely when your Mac is closed

This is the missing piece that auth refresh alone cannot solve.

## The honest rule

On macOS:

- **locked screen** does not necessarily stop work
- **closed lid** usually puts the machine to sleep

Once the Mac is asleep, a process running on that Mac cannot keep working. That includes OpenCode itself.

So if your goal is:

> "I want OpenCode to keep going even when my MacBook is closed"

the practical answer is:

1. keep the Anthropic auth chain alive remotely with [`REMOTE-VPS.md`](./REMOTE-VPS.md)
2. run OpenCode on the remote machine inside `tmux`

## Recommended setup

- use `install-vps-daemon.sh` to keep the Anthropic OAuth chain alive on the VPS
- install OpenCode on that VPS too
- run OpenCode inside a `tmux` session
- reconnect from your Mac whenever you want

## Basic remote workflow

SSH into the remote machine and start a persistent session:

```bash
tmux new -As opencode
```

Inside that session, run OpenCode normally:

```bash
opencode
```

Detach from tmux without killing it:

- press `Ctrl-b` then `d`

Later, reconnect with:

```bash
tmux attach -t opencode
```

That is what makes the work survive your Mac closing.

## Convenience launcher from this repo

This repo includes a small helper:

```bash
./run-opencode-remote.sh <ssh-host>
```

Example:

```bash
./run-opencode-remote.sh root@your-vps.example.com
```

It SSHes in and starts or re-attaches to a tmux session named `opencode`.

## Suggested split of responsibilities

- **Local Mac, locked but awake**:
  - fine to run OpenCode locally
  - recurring-local or VPS-offload auth both work

- **Local Mac, lid closed**:
  - do not expect local OpenCode to keep running
  - use VPS-offload for auth
  - use remote OpenCode in `tmux` for actual continued execution

## Minimal checklist

1. `claude auth login` once locally
2. `bash ./install-vps-daemon.sh <ssh-host>`
3. `bash ./fix-opencode.sh`
4. install OpenCode on the VPS if not already installed
5. run `./run-opencode-remote.sh <ssh-host>`

At that point:

- your auth chain is maintained remotely
- your OpenCode session is maintained remotely
- closing your Mac no longer kills the actual work
