[CmdletBinding()]
param(
 [Parameter(Mandatory)][string]$CliPath,
 [Parameter(Mandatory)][string]$PackagePath,
 [Parameter(Mandatory)][string]$OrchestratorUrl,
 [Parameter(Mandatory)][string]$Account,
 [Parameter(Mandatory)][string]$Tenant,
 [Parameter(Mandatory)][string]$Folder,
 [Parameter(Mandatory)][string]$ApplicationId,
 [Parameter(Mandatory)][string]$ApplicationSecret,
 [string]$ApplicationScope='OR.Folders OR.Execution OR.Assets OR.Jobs'
)
$ErrorActionPreference='Stop'
if(-not(Test-Path -LiteralPath $PackagePath)){throw 'Package not found'}
& $CliPath package deploy $PackagePath $OrchestratorUrl $Tenant `
 --accountForApp $Account --applicationId $ApplicationId `
 --applicationSecret $ApplicationSecret --applicationScope $ApplicationScope `
 --organizationUnit $Folder --traceLevel Information
if($LASTEXITCODE -ne 0){throw "Deploy failed: $LASTEXITCODE"}
