# Point Documents, Desktop, Pictures, etc. back at C:\Users\<you>\... instead
# of OneDrive. OneDrive's folder backup ("Known Folder Move") rewrites these
# registry entries and leaves them pointing at OneDrive even after OneDrive is
# gone, which breaks anything that asks Windows where Documents is (PowerShell
# can't find its profile, for one).
#
# Idempotent and per-user (no admin). Also lets your own local scripts run so
# the PowerShell profile from these dotfiles can load. Sign out and back in
# afterwards so Explorer and running services pick up the change.
param(
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$keyPath = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
$expandedKeyPath = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders'
$key = Get-Item -LiteralPath $keyPath

# %OneDrive%\Documents, %OneDriveConsumer%\..., C:\Users\Tyler\OneDrive\..., C:\Users\Tyler\OneDrive - Org\...
$oneDrivePrefix = '^(%OneDrive(Consumer|Commercial)?%|[A-Za-z]:\\Users\\[^\\]+\\OneDrive[^\\]*)'

$changed = 0
foreach ($name in $key.GetValueNames()) {
    $raw = $key.GetValue($name, $null, 'DoNotExpandEnvironmentNames')
    if ($raw -isnot [string] -or $raw -notmatch $oneDrivePrefix) { continue }

    $new = $raw -replace $oneDrivePrefix, '%USERPROFILE%'
    $expanded = [Environment]::ExpandEnvironmentVariables($new)
    "$name`n  $raw`n  -> $new"
    $changed++
    if ($DryRun) { continue }

    if (-not (Test-Path -LiteralPath $expanded)) {
        New-Item -ItemType Directory -Path $expanded | Out-Null
    }
    Set-ItemProperty -LiteralPath $keyPath -Name $name -Value $new -Type ExpandString
    if ((Get-Item -LiteralPath $expandedKeyPath).GetValueNames() -contains $name) {
        Set-ItemProperty -LiteralPath $expandedKeyPath -Name $name -Value $expanded
    }
}

if ($changed -eq 0) {
    "No folders point at OneDrive"
}
elseif (-not $DryRun) {
    "Updated $changed folder(s). Sign out and back in to apply."
    "If OneDrive is still installed, turn off Settings > Sync and backup > Manage backup,"
    "or uninstall it (winget uninstall Microsoft.OneDrive), so it doesn't redirect them again."
}

if (-not $DryRun -and (Get-ExecutionPolicy -Scope CurrentUser) -notin @('RemoteSigned', 'Unrestricted', 'Bypass')) {
    "Allowing local scripts for your account (RemoteSigned) so the PowerShell profile can load"
    Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
}
