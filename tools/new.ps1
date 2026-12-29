param([string]$Name)
. "$PSScriptRoot\common.ps1"

if (-not $Name) { $Name = Read-Host 'Name for the new project (for example RecipeBox)' }
if ($Name -notmatch '^[A-Za-z][A-Za-z0-9]*$') { Stop-With 'Use letters and numbers only, starting with a letter.' }
if (@('Core', 'Play', 'Tests', 'Swift', 'SwiftUI', 'Foundation') -contains $Name) { Stop-With "Swift already uses the name $Name. Pick another." }
$target = Join-Path (Join-Path $Root 'projects') $Name
if (Test-Path $target) { Stop-With "$Name already exists." }

Copy-Item (Join-Path $PSScriptRoot 'template') $target -Recurse
$plain = New-Object System.Text.UTF8Encoding($false)
Get-ChildItem $target -Recurse -File | ForEach-Object {
  $text = [IO.File]::ReadAllText($_.FullName).Replace('TEMPLATE', $Name)
  [IO.File]::WriteAllText($_.FullName, $text, $plain)
}
Write-Host "Made projects\$Name" -ForegroundColor Green
if (Test-Tool 'code') { code (Join-Path (Join-Path $target 'App') 'ContentView.swift') }
