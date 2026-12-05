[CmdletBinding()]
param(
 [Parameter(Mandatory)][string]$CliPath,
 [Parameter(Mandatory)][string]$ProjectPath,
 [Parameter(Mandatory)][string]$OutputDirectory,
 [Parameter(Mandatory)][string]$Version
)
$ErrorActionPreference='Stop'
if($Version -notmatch '^\d+\.\d+\.\d+(?:\.\d+)?$'){throw 'Invalid version'}
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
# Validate --version flag against pinned CLI before enabling build.
& $CliPath package pack $ProjectPath --output $OutputDirectory --version $Version
if($LASTEXITCODE -ne 0){throw "Pack failed: $LASTEXITCODE"}
$packages=@(Get-ChildItem -Path $OutputDirectory -Filter '*.nupkg')
if($packages.Count -ne 1){throw "Expected one package, found $($packages.Count)"}
$packages[0].FullName
