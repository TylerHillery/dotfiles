# Dotfiles

This repo is managed by mise.

## Fresh install

Install mise first. Mise is the bootstrap tool for the rest of this repo, so it is intentionally not managed by the repo bootstrap itself.

Windows:

```powershell
winget install jdx.mise --exact --source winget
winget install Git.Git --exact --source winget
```

macOS/Linux:

```bash
curl https://mise.run/zsh | sh
```

Enable mise's platform config environments from `.miserc.toml`, inspect the active config, then bootstrap:

```bash
git clone https://github.com/TylerHillery/dotfiles
cd dotfiles
mise config
mise bootstrap --dry-run
mise bootstrap --yes
```

On Linux, normal bootstrap installs the declared apt packages but does not
upgrade unrelated packages or purge unused ones. Run
`mise run maintenance:upgrade` or `mise run maintenance:autoremove` separately when you
want to review apt's proposed changes; both commands prompt before proceeding.

## Common commands

Inspect managed state:

```bash
mise bootstrap status
mise dot status
mise dot diff
```

Apply repo dotfiles to live targets:

```bash
mise dot apply --yes
```

On Windows, copy changed live targets back into the repo when symlinks or apps drift:

```bash
mise run dotfiles:update-differs -- --DryRun
mise run dotfiles:update-differs
```

Compare installed VS Code extensions with the shared extension list (in both directions):

```bash
mise run vscode:extensions:missing
```

## OpenCode server

Start:

```bash
systemctl --user enable --now opencode-server.service
sudo tailscale serve --bg --https=443 http://127.0.0.1:4096
```

Stop:

```bash
sudo tailscale serve --https=443 off
systemctl --user disable --now opencode-server.service
```

## Rex

[Rex](https://www.superlogical.com/rex) is the terminal: an app on the Mac and
a server (the multiplexer) on every machine. The Mac app connects to the other
machines' servers as remote hosts.

macOS (the app runs its own server):

```bash
mise run bootstrap:rex            # install Rex.app from the DMG (also part of bootstrap)
mise run bootstrap:rex-settings   # font, theme, pane style; quit Rex first
```

Keybindings live in `mac/rex/init.lua`; reload with `rex config reload`.

Linux / WSL2 (server only, reached over ssh):

```bash
mise run bootstrap:rex-server
```

Then on the Mac: Settings > Remote Hosts > Add Remote Host with
`ssh://<host>` (e.g. `ssh://framework13-wsl`).

Windows (server only, reached through Rex's built-in Tailscale since Windows
itself isn't on the tailnet). From an administrator terminal:

```powershell
mise run bootstrap:rex-server
```

Open the Tailscale sign-in link that `rex server status` prints, then on the
Mac add `https://<computername>-windows.<tailnet>.ts.net` as a remote host. The
tailnet needs MagicDNS and HTTPS certificates enabled. Pass
`-TailscaleHostname <name>` to the script to pick another device name.
