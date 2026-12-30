. "$PSScriptRoot\common.ps1"

# 1. Programs
$programs = @(
  @{ Tool = 'git';  Id = 'Git.Git';                    Name = 'Git' },
  @{ Tool = 'gh';   Id = 'GitHub.cli';                 Name = 'GitHub command line' },
  @{ Tool = 'code'; Id = 'Microsoft.VisualStudioCode'; Name = 'Visual Studio Code' }
)
foreach ($p in $programs) {
  if (Test-Tool $p.Tool) { Write-Host "$($p.Name): already installed"; continue }
  Say "Installing $($p.Name)..."
  winget install --id $p.Id --exact --source winget
  Update-Path
  if (-not (Test-Tool $p.Tool)) { Stop-With "$($p.Name) is not ready yet. Close this window, open setup.cmd again, and it will carry on." }
}

# 2. GitHub sign-in. The workflow permission lets you push the cloud Mac file.
gh auth status --hostname github.com | Out-Null
if ($LASTEXITCODE -ne 0) {
  Say 'Sign in to GitHub in the browser window that opens.'
  gh auth login --hostname github.com --git-protocol https --web --scopes workflow
} else {
  $scopes = (gh api -i user | Select-String -Pattern '^X-Oauth-Scopes:' | Select-Object -First 1)
  if ("$scopes" -notmatch 'workflow') {
    Say 'GitHub needs one more permission: updating workflows.'
    gh auth refresh --hostname github.com --scopes workflow
  }
}
if ($LASTEXITCODE -ne 0) { Stop-With 'GitHub sign-in did not finish. Open setup.cmd again to retry.' }
gh auth setup-git

# 3. Repository
if (-not (Test-Path '.git')) { git init --initial-branch=main | Out-Null }
$me = gh api user | ConvertFrom-Json
git config user.name $me.login
git config user.email "$($me.id)+$($me.login)@users.noreply.github.com"
if ((git remote) -notcontains 'origin') {
  # Already on GitHub? Connect to it instead of making another one.
  $found = gh repo list $me.login --limit 1000 --json name --jq '.[].name'
  if ($found -contains 'swift-cloud-mac') {
    Say 'Connecting to your swift-cloud-mac repository...'
    git remote add origin "https://github.com/$($me.login)/swift-cloud-mac.git"
    git fetch origin main
    if ($LASTEXITCODE -ne 0) { git remote remove origin; Stop-With 'Could not reach the repository. Open setup.cmd again to retry.' }
    # GitHub has the newest work. Keep this folder's copy on a side branch, just in case.
    git add -A
    git commit --quiet -m 'This folder before setup'
    git branch -M before-setup
    git checkout --quiet -B main origin/main
    if ($LASTEXITCODE -ne 0) { git remote remove origin; Stop-With 'Could not load the newest version from GitHub. The message above says why.' }
  }
}
git add -A
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) { git commit -m 'Start Swift Cloud Mac' | Out-Null }

if ((git remote) -notcontains 'origin') {
  Write-Host ''
  Write-Host "This creates a PUBLIC repository named swift-cloud-mac on the account $($me.login)."
  Write-Host 'Public is what makes the cloud Mac free. Anyone can read the code you put in it.'
  $answer = Read-Host 'Create it? Type yes to continue'
  if ($answer -ne 'yes') { Stop-With 'Nothing was created on GitHub. Open setup.cmd again whenever you want.' }
  gh repo create swift-cloud-mac --public --source . --remote origin
  if ($LASTEXITCODE -ne 0) { Stop-With 'GitHub could not create the repository. If you already have one named swift-cloud-mac, rename it first.' }
}
git push -u origin HEAD
if ($LASTEXITCODE -ne 0) { Stop-With 'The upload to GitHub failed. The message above says why.' }

code --install-extension swiftlang.swift-vscode
code $Root
Write-Host ''
Write-Host 'Ready. Open projects\FocusTimer\App\ContentView.swift and press Control + Shift + B.' -ForegroundColor Green
