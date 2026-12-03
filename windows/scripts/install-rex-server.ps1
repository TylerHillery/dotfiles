# Install a Rex server (https://www.superlogical.com/rex) on Windows and run it
# as a service that listens on this machine's existing Tailscale connection
# (`tailnet://`), so it reuses the tailnet device Windows already has instead
# of joining as a new one. Tailscale SSH isn't supported on Windows, so Rex for
# Mac can't reach it over ssh:// the way it reaches WSL2.
#
# Run from an administrator terminal: adding the WinGet source, installing the
# service and adding the firewall rule all need it. Then add the host on the
# Mac as http://<computername>.<tailnet>.ts.net:<port> (Settings > Remote
# Hosts). It's plain HTTP inside Tailscale's encrypted tunnel, and Rex uses
# Tailscale to check who is connecting.
param(
    [int]$Port = 7297
)

$ErrorActionPreference = "Stop"

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Run this from a terminal opened with Run as administrator"
}

if (-not (Get-Command tailscale -ErrorAction SilentlyContinue)) {
    throw "Tailscale isn't installed; the tailnet listener uses this machine's Tailscale"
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

# Allow the Rex port in from the tailnet only (Tailscale's address range).
$ruleName = "Rex Server (tailnet)"
Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue | Remove-NetFirewallRule
New-NetFirewallRule -DisplayName $ruleName -Direction Inbound -Protocol TCP -LocalPort $Port `
    -RemoteAddress 100.64.0.0/10 -Action Allow | Out-Null

# Safe to re-run: `-- <flags>` replaces the service's server flags.
"Installing Rex server service (tailnet listener on port $Port)..."
rex server install -- --extra-listen "tailnet://:$Port"

rex server status

$dnsName = (tailscale status --json | ConvertFrom-Json).Self.DNSName.TrimEnd(".")
""
"On the Mac: Rex > Settings > Remote Hosts > Add Remote Host..."
"  URL: http://${dnsName}:$Port"
