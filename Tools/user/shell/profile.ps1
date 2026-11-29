# PowerShell 7 profile ($PROFILE - open it with `notepad $profile`). The single profile of record.
# Canonical: mikes-virtual-agent\Tools\user\shell\profile.ps1 - edit there, then run
# Tools\scripts\setup-workstation.ps1 to deploy. Windows PowerShell 5.1 is retired.

# Open a new PowerShell 7 window in the current folder
function popout {
    Start-Process pwsh "-NoExit -c cd '$((Get-Location).Path)'"
}

# manual fallback - the agent pulls at startup itself (cs019); use to sync without starting it
function pull-virtual-agent {
    & "$HOME\source\repos\mikes-virtual-agent\Tools\scripts\sync-workstation.ps1" -Direction In
}

# manual fallback - the agent pushes at goodbye itself (cs019); use after a failed shutdown push
function push-virtual-agent {
    & "$HOME\source\repos\mikes-virtual-agent\Tools\scripts\sync-workstation.ps1" -Direction Out
}

# Launch the virtual agent singleton
function run-virtual-agent {
    cd "$HOME\source\repos\mikes-virtual-agent"
    claude.exe "Load the virtual-agent-bootstrap skill"
}

# LF - https://github.com/gokcehan/lf
function lf-cli-explorer {
    & "$HOME\.util\lf.exe" @args
}

# Import the Chocolatey Profile that contains the necessary code to enable
# tab-completions to function for `choco`.
$ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
if (Test-Path($ChocolateyProfile)) {
  Import-Module "$ChocolateyProfile"
}

Set-Alias -Name pullagent -Value pull-virtual-agent
Set-Alias -Name pushagent -Value push-virtual-agent
Set-Alias -Name runagent -Value run-virtual-agent
Set-Alias -Name lf -Value lf-cli-explorer
