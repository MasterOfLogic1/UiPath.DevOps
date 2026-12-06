[CmdletBinding()]
param(
 [Parameter(Mandatory)][string]$ManifestPath,
 [Parameter(Mandatory)][string]$EnvironmentPath
)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$m=Get-Content -LiteralPath $ManifestPath -Raw|ConvertFrom-Json
$c=Get-Content -LiteralPath $EnvironmentPath -Raw|ConvertFrom-Json
if($m.schemaVersion -ne '1.0'){throw 'Unsupported schemaVersion'}
if($c.environment -notin @('development','uat','production')){throw 'Invalid environment'}
if([string]::IsNullOrWhiteSpace($c.folder)){throw 'Environment folder required'}
$names=@()
foreach($group in @(
 @{Type='Queue';Items=@($m.queues)},
 @{Type='Bucket';Items=@($m.storageBuckets)},
 @{Type='Trigger';Items=@($m.triggers)}
)){
 foreach($item in $group.Items){
  if($null -eq $item){continue}
  $p=$item.PSObject.Properties['name']
  if($null -eq $p -or [string]::IsNullOrWhiteSpace([string]$p.Value)){throw "$($group.Type) missing name"}
  $names+=[string]$p.Value
 }
}
$duplicates=@($names|Group-Object|Where-Object {$_.Count -gt 1})
if($duplicates.Count){throw "Duplicate resource name(s): $(($duplicates.Name) -join ', ')"}
foreach($a in @($c.assets)){
 if($null -eq $a){continue}
 $name=$a.PSObject.Properties['name']
 $type=$a.PSObject.Properties['type']
 if($null -eq $name -or [string]::IsNullOrWhiteSpace([string]$name.Value)){throw 'Asset missing name'}
 if($null -eq $type){throw "Asset '$($name.Value)' missing type"}
 if($type.Value -eq 'Credential'){
  $secret=$a.PSObject.Properties['secretRef']
  if($null -eq $secret -or [string]::IsNullOrWhiteSpace([string]$secret.Value)){throw "Credential '$($name.Value)' missing secretRef"}
  if($a.PSObject.Properties['value']){throw "Credential '$($name.Value)' contains plaintext value"}
 }
}
Write-Host "Validated $($c.environment) folder $($c.folder), $($names.Count) named resources"
