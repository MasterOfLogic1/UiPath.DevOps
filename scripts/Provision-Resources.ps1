[CmdletBinding()]
param(
 [Parameter(Mandatory)][string]$ManifestPath,
 [Parameter(Mandatory)][string]$EnvironmentPath,
 [switch]$Apply
)
$ErrorActionPreference='Stop'
$m = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
$e = Get-Content -LiteralPath $EnvironmentPath -Raw | ConvertFrom-Json
if ($Apply) { throw 'Resource provisioning is disabled until authenticated API implementation and validation.' }
Write-Host "DRY RUN: $($e.environment) folder=$($e.folder)"
foreach($q in $m.queues) { Write-Host "Queue: $($q.name)" }
foreach($b in $m.storageBuckets) { Write-Host "Bucket: $($b.name)" }
foreach($t in $m.triggers) { Write-Host "Trigger: $($t.name), enabled=$($e.enableTriggers)" }
foreach($a in $e.assets) { Write-Host "Asset: $($a.name), type=$($a.type)" }
