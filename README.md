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

## Secrets (Bitwarden + fnox)

Secrets live in Bitwarden, so they're on every device, including the phone.
fnox reads them for commands (`fnox.toml` names the items, never values). The
Bitwarden session is cached encrypted with an age key (`~/.config/fnox/age.txt`),
so you type the master password once, until Bitwarden locks the vault. The
first unlock installs the key from the Bitwarden item `fnox-age` (private key
in the password field, shared with the homelab), or makes one for this machine.

```bash
bw login                                   # once per machine
mise run bw:unlock                         # unlock once; later tasks reuse it
mise run secrets:add NAME                  # hidden prompt; or --generate
mise run secrets:add NAME --generate --username me --uri https://example.com
mise run fnox:exec -- some-command         # runs with the secrets in fnox.toml
```

Values are never passed as arguments, so they stay out of shell history.

## OpenCode server

Both run `opencode serve` on `127.0.0.1:4096` and share it on the tailnet only
with Tailscale Serve (not Funnel), for the mobile app and other devices.

Password: fixed per machine, kept in the Bitwarden item
`opencode-<host>-server` (username `opencode`, `<host>` = the Tailscale name,
like `opencode-badger-server`), so the phone app logs in from Bitwarden. Run
this once on each machine; it reuses the item's password or creates the item
(`--rotate` makes a new one):

```bash
mise run opencode:password
```

macOS: `mise bootstrap` loads the `opencode-server` LaunchAgent
(`mise.macos.toml`) and runs `bootstrap:opencode-tailscale`.

```bash
launchctl kickstart -k gui/$(id -u)/dev.mise.opencode-server   # restart
tail -f ~/Library/Logs/opencode-server.log                      # logs
/Applications/Tailscale.app/Contents/MacOS/Tailscale serve --https=443 off   # stop sharing
```

Linux: `mise bootstrap` writes and starts the `opencode-server` user service
(`mise.linux.toml`, unit `dev.mise.opencode-server`). Share it once with
Tailscale Serve (Framework WSL instead routes it through Caddy; see the homelab
repo's `infrastructure/ingress/framework13-wsl`):

```bash
sudo tailscale serve --bg --https=443 http://127.0.0.1:4096
systemctl --user restart dev.mise.opencode-server   # restart
sudo tailscale serve --https=443 off                # stop sharing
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

Linux / WSL2 (server only, listening on the machine's own Tailscale connection,
like Windows, so it doesn't depend on Tailscale SSH):

```bash
mise run bootstrap:rex-server
```

Then on the Mac: Settings > Remote Hosts, add the URL the script prints
(`http://<host>.<tailnet>.ts.net:7297`, e.g. `http://framework13-wsl.<tailnet>.ts.net:7297`).

Windows (server only, listening on Windows' own Tailscale connection since
Tailscale SSH doesn't support Windows). Install Tailscale on Windows first, then
from an administrator terminal:

```powershell
mise run bootstrap:rex-server
```

On the Mac add the URL the script prints
(`http://<computername>.<tailnet>.ts.net:7297`) as a remote host. Rex on
Windows always starts PowerShell; `windows/powershell_profile.ps1` hands
interactive Rex terminals over to Git Bash.
