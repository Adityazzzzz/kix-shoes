
# Capture all staged files
$files = @(git diff --cached --name-only)

if ($files.Count -eq 0) {
    Write-Host "No staged files found!" -ForegroundColor Red
    exit 1
}

Write-Host "Found $($files.Count) files."

# IMPORTANT: Unstage ALL files first
git reset

if ($LASTEXITCODE -ne 0) {
    exit 1
}

$count = 0

foreach ($file in $files) {

    # Stage only the current file
    git add -- "$file"

    if ($LASTEXITCODE -ne 0) {
        Write-Host "Failed staging: $file"
        exit 1
    }

    # Safety check: exactly one file must be staged
    $staged = @(git diff --cached --name-only)

    if ($staged.Count -ne 1) {
        Write-Host "Unexpected staged files! Aborting." -ForegroundColor Red
        exit 1
    }

    # Commit individually
    git commit -m "Add $file"

    if ($LASTEXITCODE -ne 0) {
        Write-Host "Commit failed: $file" -ForegroundColor Red
        exit 1
    }

    $count++
    Write-Host "[$count/$($files.Count)] Committed: $file" -ForegroundColor Green
}

Write-Host "`nCompleted: $count individual commits!" -ForegroundColor Cyan
