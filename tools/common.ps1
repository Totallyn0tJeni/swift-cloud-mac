$Root = Split-Path $PSScriptRoot -Parent
Set-Location $Root

function Stop-With($Message) { Write-Host ""; Write-Host $Message -ForegroundColor Red; exit 1 }
function Say($Message) { Write-Host $Message -ForegroundColor Cyan }
function Update-Path {
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}
function Test-Tool($Name) { return [bool](Get-Command $Name -ErrorAction SilentlyContinue) }
function Get-Projects { return @(Get-ChildItem (Join-Path $Root 'projects') -Directory | ForEach-Object { $_.Name }) }
