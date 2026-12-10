$ErrorActionPreference = "Stop"

& (Join-Path $PSScriptRoot "scripts\remove-onedrive-folders.ps1")

mise dot apply --yes

& (Join-Path $PSScriptRoot "scripts\install-bash-preexec.ps1")

# Windows runs these parts of `mise bootstrap` on their own: the Neovim config
# checkout ([bootstrap.repos]) and global git config ([bootstrap.settings.git]).
mise bootstrap repos apply
mise bootstrap settings apply git
mise run bootstrap:vscode-extensions
