[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [switch]$InstallMissing
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
    throw 'This script supports Windows only.'
}

$tools = @(
    @{ Command = 'git'; Package = 'Git.Git' }
    @{ Command = 'az'; Package = 'Microsoft.AzureCLI' }
)

$missing = @(
    foreach ($tool in $tools) {
        $command = Get-Command $tool.Command -CommandType Application -ErrorAction SilentlyContinue
        if ($command) {
            Write-Host ("FOUND: {0} ({1})" -f $tool.Command, $command.Source)
        }
        else {
            Write-Warning ("MISSING: {0}" -f $tool.Command)
            $tool
        }
    }
)

if ($missing.Count -eq 0) {
    Write-Host 'Git and Azure CLI are available. Confirm their versions in Copilot app.'
    return
}

if (-not $InstallMissing) {
    Write-Warning 'No changes were made. Use -InstallMissing to review installation of missing tools.'
    return
}

if (-not (Get-Command winget -CommandType Application -ErrorAction SilentlyContinue)) {
    throw 'winget is not available. Use the official installation links in README.md.'
}

foreach ($tool in $missing) {
    $arguments = @('install', '--exact', '--id', $tool.Package, '--source', 'winget')
    $displayCommand = 'winget ' + ($arguments -join ' ')
    Write-Host $displayCommand

    if ($PSCmdlet.ShouldProcess($tool.Package, $displayCommand)) {
        & winget @arguments
        if ($LASTEXITCODE -ne 0) {
            throw ("Installation failed for {0} (exit code {1})." -f $tool.Package, $LASTEXITCODE)
        }
        Write-Host ("Installer completed for {0}. Restart PowerShell and Copilot app, then verify the command." -f $tool.Package)
    }
}
