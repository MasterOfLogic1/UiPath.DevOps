[CmdletBinding()]
param(
 [Parameter(Mandatory)][string]$OrchestratorUrl,
 [Parameter(Mandatory)][string]$BearerToken,
 [Parameter(Mandatory)][string]$PackageId
)
$ErrorActionPreference='Stop'
# Candidate endpoint: verify against tenant package feed/API before use.
$escaped=$PackageId.Replace("'","''")
$uri="$($OrchestratorUrl.TrimEnd('/'))/odata/Processes/UiPath.Server.Configuration.OData.GetProcessVersions(processId='$escaped')"
$response=Invoke-RestMethod -Uri $uri -Method Get -Headers @{ Authorization="Bearer $BearerToken" }
@($response.value | ForEach-Object { $_.Version } | Where-Object { $_ })
