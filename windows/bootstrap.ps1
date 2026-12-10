$ErrorActionPreference = "Stop"

& (Join-Path $PSScriptRoot "scripts\remove-onedrive-folders.ps1")

mise dot apply --yes

& (Join-Path $PSScriptRoot "scripts\install-bash-preexec.ps1")

mise bootstrap repos apply
mise bootstrap settings apply git
mise run bootstrap:vscode-extensions
