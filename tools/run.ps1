param([string]$Project, [string]$From, [switch]$Phone, [switch]$Check)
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
if ($LASTEXITCODE -ne 0) { git commit -m "Update $Project" -m '[skip ci]' | Out-Null }
git fetch --quiet origin
git rev-parse --verify --quiet '@{upstream}' | Out-Null
if ($LASTEXITCODE -eq 0) {
  # Bring in anything you saved in the browser
  git rebase --quiet '@{upstream}'
  if ($LASTEXITCODE -ne 0) {
    git rebase --abort
    Stop-With 'You changed the same lines here and in the browser. Nothing was lost. Ask for help joining the two versions.'
  }
}
git push -u origin HEAD
if ($LASTEXITCODE -ne 0) { Stop-With 'The upload to GitHub failed. The message above says why.' }

$branch = git rev-parse --abbrev-ref HEAD
$ticket = [guid]::NewGuid().ToString('N').Substring(0, 8)
# Projects without screens, such as LearnSwift, only need the quick check
if (-not (Test-Path (Join-Path $Root "projects/$Project/App"))) { $Check = $true }
$workflow = 'mac.yml'
$options = @('-f', "project=$Project", '-f', "ticket=$ticket")
if ($Check) { $workflow = 'check.yml' } else { $options += @('-f', "iphone=$($Phone.IsPresent.ToString().ToLower())") }
if ($Check) { Say 'Starting the quick check (about 1 minute)...' } elseif ($Phone) { Say 'Starting the cloud Mac and iPhone (about 10 minutes)...' } else { Say 'Starting the cloud Mac (about 3 minutes)...' }
$started = $false
foreach ($try in 1..5) {
  gh workflow run $workflow --ref $branch @options
  if ($LASTEXITCODE -eq 0) { $started = $true; break }
  Start-Sleep -Seconds 5
}
if (-not $started) { Stop-With 'GitHub would not start the Mac. The message above says why.' }

$run = $null
foreach ($try in 1..20) {
  Start-Sleep -Seconds 3
  $runs = gh run list --workflow $workflow --limit 20 --json 'databaseId,displayTitle,url' | ConvertFrom-Json
  $run = $runs | Where-Object { $_.displayTitle -like "*$ticket*" } | Select-Object -First 1
  if ($run) { break }
}
if (-not $run) { Stop-With 'The run did not appear. Look at the Actions tab of your repository.' }
Write-Host $run.url

gh run watch $run.databaseId --interval 10 --exit-status
$passed = ($LASTEXITCODE -eq 0)

$folder = Join-Path (Join-Path $Root 'results') $Project
if (Test-Path $folder) { Remove-Item $folder -Recurse -Force }
gh run download $run.databaseId --name "result-$Project" --dir $folder
if ($LASTEXITCODE -ne 0) { Stop-With "There are no results to download. See $($run.url)" }

$errors = Join-Path $folder 'errors.txt'
if (-not $passed -and (Test-Path $errors)) { Write-Host ''; Get-Content $errors | ForEach-Object { Write-Host $_ -ForegroundColor Red } }
$page = Join-Path $folder 'index.html'
$text = Join-Path $folder 'README.md'
if ($Check -and (Test-Path $text)) { Write-Host ''; Get-Content $text -Encoding UTF8 | ForEach-Object { Write-Host $_ } }
if (Test-Path $page) { Invoke-Item $page }
if ($passed -and (Test-Path (Join-Path $Root "projects/$Project/LESSONS.md"))) { exit 0 }
if ($passed) { Write-Host "$Project works." -ForegroundColor Green } else { Stop-With "$Project has something to fix." }
