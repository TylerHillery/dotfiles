atuin init powershell | Out-String | Invoke-Expression

# Rex on Windows always starts PowerShell and has no setting for another shell,
# so hand interactive Rex terminals over to Git Bash. REX_BLOCK is set in every
# terminal Rex starts; REX_GITBASH stops a `powershell` typed inside bash (or
# this PowerShell after bash exits) from switching again. Non-interactive runs
# (-Command, -File, e.g. `rex run`) keep PowerShell so their commands still work.
$gitBash = 'C:\Program Files\Git\bin\bash.exe'

# `gitbash` starts Git Bash (plain `bash` here is WSL's bash.exe).
function gitbash { & $gitBash --login -i @args }

$psArgs = [Environment]::GetCommandLineArgs() | Select-Object -Skip 1
$runsCommand = $psArgs | Where-Object { $_ -match '^[-/](c|command|f|file|e|ec|encodedcommand|noninteractive)$' }
if ($env:REX_BLOCK -and -not $env:REX_GITBASH -and -not $runsCommand -and (Test-Path -LiteralPath $gitBash)) {
    $env:REX_GITBASH = 1
    # When bash exits, this PowerShell takes over (a profile's `exit` doesn't
    # close the host): `exit` in Git Bash drops to PowerShell, `gitbash` goes back.
    gitbash
}
