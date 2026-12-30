param(
  [string]$CkxPath = "E:\cka-practice\CK-X"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$TargetExams = Join-Path $CkxPath "facilitator\assets\exams\cka"
$TargetLabsJson = Join-Path $CkxPath "facilitator\assets\exams\labs.json"

foreach ($id in @("003","004","005","006")) {
  $src = Join-Path $RepoRoot "ckx-exams\cka\$id"
  $dst = Join-Path $TargetExams $id
  if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
  Copy-Item -Recurse -Force $src $dst
  Write-Host "Installed cka/$id -> $dst"
}

$existing = Get-Content -Raw $TargetLabsJson | ConvertFrom-Json
$overlay = Get-Content -Raw (Join-Path $RepoRoot "labs-overlay.json") | ConvertFrom-Json
$existingIds = @($existing.labs | ForEach-Object { $_.id })
foreach ($lab in $overlay.labs) {
  if ($existingIds -notcontains $lab.id) {
    $existing.labs += $lab
    Write-Host "Registered $($lab.id) in labs.json"
  }
}
$existing | ConvertTo-Json -Depth 10 | Set-Content -Encoding UTF8 $TargetLabsJson
Write-Host "Done! Run 'docker compose build facilitator && docker compose up -d' inside $CkxPath"
