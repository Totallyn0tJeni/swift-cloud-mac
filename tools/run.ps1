param([string]$Project, [string]$From, [switch]$Phone)
. "$PSScriptRoot\common.ps1"

foreach ($tool in 'git', 'gh') { if (-not (Test-Tool $tool)) { Stop-With 'Open setup.cmd first.' } }
if ((git remote) -notcontains 'origin') { Stop-With 'Open setup.cmd first.' }

# Which project: named, or the one that the open file belongs to, or the only one
$all = @(Get-Projects)
if (-not $Project -and $From -match '[\\/]projects[\\/]([^\\/]+)') { $Project = $Matches[1] }
if (-not $Project -and $all.Count -eq 1) { $Project = $all[0] }
if (-not $Project) { $Project = Read-Host "Which project? ($($all -join ', '))" }
if ($all -notcontains $Project) { Stop-With "There is no project named '$Project'. You have: $($all -join ', ')" }

Say "Sending $Project to GitHub..."
git add -A
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) { git commit -m "Update $Project" | Out-Null }
git push -u origin HEAD
if ($LASTEXITCODE -ne 0) { Stop-With 'The upload to GitHub failed. The message above says why.' }

$branch = git rev-parse --abbrev-ref HEAD
$ticket = [guid]::NewGuid().ToString('N').Substring(0, 8)
if ($Phone) { Say 'Starting the cloud Mac and iPhone (about 10 minutes)...' } else { Say 'Starting the cloud Mac (about 3 minutes)...' }
$started = $false
foreach ($try in 1..5) {
  gh workflow run mac.yml --ref $branch -f "project=$Project" -f "iphone=$($Phone.IsPresent.ToString().ToLower())" -f "ticket=$ticket"
  if ($LASTEXITCODE -eq 0) { $started = $true; break }
  Start-Sleep -Seconds 5
}
if (-not $started) { Stop-With 'GitHub would not start the Mac. The message above says why.' }

$run = $null
foreach ($try in 1..20) {
  Start-Sleep -Seconds 3
  $runs = gh run list --workflow mac.yml --limit 20 --json 'databaseId,displayTitle,url' | ConvertFrom-Json
  $run = $runs | Where-Object { $_.displayTitle -like "*$ticket*" } | Select-Object -First 1
  if ($run) { break }
}
if (-not $run) { Stop-With 'The run did not appear. Look at the Actions tab of your repository.' }
Write-Host $run.url

gh run watch $run.databaseId --interval 10 --exit-status
$passed = ($LASTEXITCODE -eq 0)

$folder = Join-Path (Join-Path $Root 'results') $Project
if (Test-Path $folder) { Remove-Item $folder -Recurse -Force }
gh run download $run.databaseId --name result --dir $folder
if ($LASTEXITCODE -ne 0) { Stop-With "There are no results to download. See $($run.url)" }

$errors = Join-Path $folder 'errors.txt'
if (-not $passed -and (Test-Path $errors)) { Write-Host ''; Get-Content $errors | ForEach-Object { Write-Host $_ -ForegroundColor Red } }
$page = Join-Path $folder 'index.html'
if (Test-Path $page) { Invoke-Item $page }
if ($passed) { Write-Host "$Project works." -ForegroundColor Green } else { Stop-With "$Project has something to fix." }
