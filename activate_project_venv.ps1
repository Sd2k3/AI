# Activate the hackathon-rag-app project virtual environment
# Usage: .\activate_project_venv.ps1

$scriptDir = Split-Path -Path $MyInvocation.MyCommand.Path -Parent
$projectRoot = Join-Path $scriptDir 'hackathon-rag-app'
$venvActivate = Join-Path $projectRoot 'venv\Scripts\Activate.ps1'

if (-Not (Test-Path $venvActivate)) {
    Write-Error "Could not find project venv activation script at: $venvActivate"
    Write-Error "Make sure the project exists and the virtual environment has been created."
    exit 1
}

Set-Location $projectRoot
Write-Host "Activating project venv from: $venvActivate" -ForegroundColor Cyan
. $venvActivate
Write-Host "Project venv activated. Current directory: $(Get-Location)" -ForegroundColor Green
