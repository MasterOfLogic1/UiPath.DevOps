[CmdletBinding()]
param(
 [Parameter(Mandatory)][string]$PackageUrl,
 [Parameter(Mandatory)][string]$ExpectedSha256,
 [string]$Destination=(Join-Path $env:RUNNER_TEMP 'uipath-cli')
)
$ErrorActionPreference='Stop'
if($ExpectedSha256 -notmatch '^[0-9a-fA-F]{64}$'){throw 'Provide approved SHA256'}
New-Item -ItemType Directory -Force -Path $Destination | Out-Null
$package=Join-Path $Destination 'uipath-cli.nupkg'
Invoke-WebRequest -Uri $PackageUrl -OutFile $package
if((Get-FileHash $package -Algorithm SHA256).Hash -ine $ExpectedSha256){throw 'CLI SHA256 mismatch'}
$expanded=Join-Path $Destination 'extracted'
Expand-Archive -LiteralPath $package -DestinationPath $expanded -Force
$exe=Get-ChildItem -Path $expanded -Filter 'uipcli.exe' -Recurse | Select-Object -First 1
if(-not $exe){throw 'uipcli.exe not found'}
$exe.FullName
