[CmdletBinding()]
param(
 [Parameter(Mandatory)][string]$CloudUrl,
 [Parameter(Mandatory)][string]$Account,
 [Parameter(Mandatory)][string]$Tenant,
 [Parameter(Mandatory)][string]$ClientId,
 [Parameter(Mandatory)][string]$ClientSecret,
 [Parameter(Mandatory)][string]$Scopes
)
$ErrorActionPreference='Stop'
$root=$CloudUrl.TrimEnd('/')
$result=Invoke-RestMethod -Method Post -Uri "$root/identity_/connect/token" -ContentType 'application/x-www-form-urlencoded' -Body @{grant_type='client_credentials';client_id=$ClientId;client_secret=$ClientSecret;scope=$Scopes}
if(-not $result.access_token){throw 'No token in response'}
[pscustomobject]@{OrchestratorUrl="$root/$Account/$Tenant/orchestrator_";Authorization="Bearer $($result.access_token)"}
