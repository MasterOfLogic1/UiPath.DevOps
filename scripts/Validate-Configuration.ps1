[CmdletBinding()]
param(
 [Parameter(Mandatory)][string]$ManifestPath,
 [Parameter(Mandatory)][string]$EnvironmentPath
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$m = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
$c = Get-Content -LiteralPath $EnvironmentPath -Raw | ConvertFrom-Json
if ($m.schemaVersion -ne '1.0') { throw 'Unsupported manifest schemaVersion' }
if ($c.environment -notin @('development','uat','production')) { throw 'Invalid environment' }
if ([string]::IsNullOrWhiteSpace($c.folder)) { throw 'Environment folder is required' }
$names = @($m.queues.name) + @($m.storageBuckets.name) + @($m.triggers.name)
foreach ($name in $names) { if ([string]::IsNullOrWhiteSpace($name)) { throw 'Resource name required' } }
$duplicates = @($names | Group-Object | Where-Object Count -gt 1)
if ($duplicates.Count) { throw "Duplicate resource names: $(($duplicates.Name) -join ', ')" }
foreach ($a in $c.assets) {
 if ($a.type -eq 'Credential' -and -not $a.secretRef) { throw "Credential $($a.name) requires secretRef" }
 if ($a.type -eq 'Credential' -and ($a.PSObject.Properties.Name -contains 'value')) { throw "Credential $($a.name) must not include value" }
}
Write-Host "Validation passed: $($c.environment), folder $($c.folder)"
