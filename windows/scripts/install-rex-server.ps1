# Install a Rex server (https://www.superlogical.com/rex) on Windows and run it
# as a service that joins the tailnet through Rex's built-in Tailscale, so Rex
# for Mac can connect even though Windows itself isn't on the tailnet.
#
# Run from an administrator terminal: adding the WinGet source and installing
# the service both need it. After the first run, open the Tailscale sign-in
# link that `rex server status` prints, then add the host on the Mac as
# https://<hostname>.<tailnet>.ts.net (Settings > Remote Hosts).
param(
    [string]$TailscaleHostname = "$($env:COMPUTERNAME.ToLower())-windows"
)

$ErrorActionPreference = "Stop"

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Run this from a terminal opened with Run as administrator"
}

if (-not (Get-Command rex -ErrorAction SilentlyContinue)) {
    if (-not (winget source list | Select-String -Pattern '^rex\s' -Quiet)) {
        "Adding the Rex WinGet source..."
        winget source add --name rex --arg https://pkgs.superlogical.com/rex/winget --type Microsoft.Rest --explicit
    }

    "Installing Rex server..."
    winget install Superlogical.RexServer --source rex --accept-package-agreements --accept-source-agreements

    # Pick up the PATH change in this session.
    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
    if (-not (Get-Command rex -ErrorAction SilentlyContinue)) {
        throw "rex not found on PATH after install; open a new administrator terminal and run this again"
    }
}
else {
    "Rex already installed; upgrade with: winget upgrade --id Superlogical.RexServer --source rex"
}

# Safe to re-run: `-- <flags>` replaces the service's server flags.
"Installing Rex server service (Tailscale hostname: $TailscaleHostname)..."
rex server install -- --tailscale --tailscale-hostname $TailscaleHostname

rex server status
""
"If status shows a Tailscale sign-in link, open it once to add this device to the tailnet."
"Then on the Mac: Rex > Settings > Remote Hosts > Add Remote Host..."
"  URL: https://$TailscaleHostname.<tailnet>.ts.net"
