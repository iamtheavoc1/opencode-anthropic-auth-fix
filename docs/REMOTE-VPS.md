# Remote refresh tutorial

Use this mode when you want the Anthropic OAuth refresh chain to stay alive even while your laptop is asleep, shut down, or offline.

Important: this document is about **keeping the token chain alive remotely**. If you want the **OpenCode process itself** to keep running while your Mac lid is closed, also read [`RUN-OPENCODE-REMOTELY.md`](./RUN-OPENCODE-REMOTELY.md).

The general architecture is:

1. A small Linux VPS runs the recurring refresh job every 30 minutes.
2. The VPS stores the latest Anthropic access+refresh pair.
3. Your laptop does **not** run a local daemon while asleep.
4. Your laptop pulls the current token pair on demand before `claude` runs.

This repo already includes the two scripts you need:

- `install-vps-daemon.sh` — provisions the remote refresher and token server
- `fix-opencode.sh` — installs the local wrapper/doctor that pulls from the VPS

## Requirements

- Any Linux VPS with `sudo`
- SSH access from your laptop
- Tailscale on both machines, in the same tailnet
- A working local Anthropic OAuth session first (`claude auth login` once)

## Step 1 — prepare local auth

If you have never logged into Claude Code on this machine, do that first:

```bash
claude auth login
```

That gives the installer a real local OAuth pair to migrate.

## Step 2 — provision the VPS

From this repo on your laptop:

```bash
bash ./install-vps-daemon.sh <ssh-host>
```

Example:

```bash
bash ./install-vps-daemon.sh root@your-vps.example.com
```

What the script does:

- installs `node`, `jq`, `age`, and `tailscale` when needed
- creates the `ocauth` service account
- deploys a recurring refresh service + timer
- deploys a small bearer-protected token server bound to the Tailscale IP
- migrates your current local Anthropic OAuth pair to the VPS
- writes local connection details into `~/.local/share/opencode-anthropic-auth/.vps-config`

## Step 3 — install the local side

After the VPS script finishes, install the local wrapper/doctor:

```bash
bash ./fix-opencode.sh
```

Because `.vps-config` now exists, the installer auto-detects VPS-offload mode.

In that mode the laptop:

- skips the local LaunchAgent / cron refresher
- installs `pull-from-vps.sh`
- uses the `claude()` wrapper to pull a fresh pair before invocation
- retries once after an auth failure

This solves the auth-refresh problem for a closed laptop. It does **not** make a locally-running OpenCode process survive Mac sleep. For that, run OpenCode on the VPS inside `tmux`.

## Step 4 — verify

Run:

```bash
./doctor.sh status --json
claude -p "Reply with OK and nothing else."
```

If the local doctor reports `mode: vps-offload`, you are on the remote-refresh path.

## If the token chain still dies

There is one unavoidable rule: if Anthropic has already revoked or lost the refresh chain, the VPS cannot invent a new refresh token. You must do one fresh login.

Use this order:

```bash
claude auth login
~/.local/share/opencode-anthropic-auth/recover.sh
./doctor.sh refresh --force
```

If you want to wipe the stale local entry first:

```bash
./reset.sh --yes
```

Then repeat the login + recover steps.

## Cheap Hetzner example

If you want the simplest beginner path, a tiny Hetzner Cloud VM works well.

1. Create a low-cost Debian/Ubuntu VM (for example a CX11-class box).
2. Add your SSH key during provisioning.
3. SSH in once manually to confirm access.
4. Install Tailscale on the VPS and on your laptop, then make sure both appear in the same tailnet.
5. From your laptop, run:

```bash
bash ./install-vps-daemon.sh root@<hetzner-ip-or-hostname>
bash ./fix-opencode.sh
```

6. Verify with:

```bash
./doctor.sh status
claude -p "Reply with OK and nothing else."
```

That is enough to keep refreshes alive remotely without leaving your laptop awake 24/7.
