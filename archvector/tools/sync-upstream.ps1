# Pull TraceDraw updates into our main branch (merge, never rebase: keeps both histories intact).
# Usage: powershell -File archvector\tools\sync-upstream.ps1   (run from the repo root, clean working tree)
$ErrorActionPreference = 'Stop'
if (git status --porcelain) { throw 'Working tree not clean: commit or stash first.' }
git fetch upstream --tags
$new = (git rev-list --count main..upstream/main)
Write-Host "Incoming upstream commits: $new"
if ($new -eq 0) { Write-Host 'Already up to date.'; return }
git branch -f upstream-sync upstream/main
git merge --no-ff upstream/main -m "Merge upstream TraceDraw ($new commits)"
if ($LASTEXITCODE -ne 0) {
  Write-Host 'Conflicts. Files:'; git diff --name-only --diff-filter=U
  Write-Host 'Resolve (our side only for the files listed in archvector/BRANDING-TOUCHPOINTS.md), then: git commit; cargo check'
  exit 1
}
Write-Host 'Merged. Now run: cargo check --workspace   (then the app and a quick manual check).'
