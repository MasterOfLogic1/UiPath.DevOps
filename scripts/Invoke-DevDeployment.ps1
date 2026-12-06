[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'

function Required([string]$key) {
  $value=[Environment]::GetEnvironmentVariable($key)
  if([string]::IsNullOrWhiteSpace($value)){throw "Missing deployment setting: $key"}
  $value
}
function Api([string]$method,[string]$path,$body=$null) {
  $url="$script:orch/$($path.TrimStart('/'))"
  if($null -eq $body){return Invoke-RestMethod -Uri $url -Method $method -Headers $script:headers -ErrorAction Stop}
  Invoke-RestMethod -Uri $url -Method $method -Headers $script:headers -ContentType 'application/json' -Body ($body|ConvertTo-Json -Depth 20) -ErrorAction Stop
}
function FindResource([string]$entity,[string]$name){
  $filter=[uri]::EscapeDataString("Name eq '"+$name.Replace("'","''")+"'")
  $result=Api 'GET' "odata/$entity" + '' # endpoint assembled below to avoid parsing ambiguities
}
function FindNamed([string]$entity,[string]$name) {
  $filter=[uri]::EscapeDataString("Name eq '"+$name.Replace("'","''")+"'")
  $path="odata/$entity" + '?' + '$filter=' + $filter
  $result=Api 'GET' $path
  @($result.value | Where-Object { $_.Name -eq $name })
}
function CheckCli([string]$step){if($LASTEXITCODE -ne 0){throw "$step failed, exit $LASTEXITCODE"}}
$manifestPath=Required 'UIP_MANIFEST_PATH'
$envPath=Required 'UIP_ENVIRONMENT_PATH'
$projectPath=Required 'UIP_PROJECT_PATH'
& (Join-Path $PSScriptRoot 'Validate-Configuration.ps1') -ManifestPath $manifestPath -EnvironmentPath $envPath
$manifest=Get-Content -Raw -LiteralPath $manifestPath|ConvertFrom-Json
$config=Get-Content -Raw -LiteralPath $envPath|ConvertFrom-Json
if($config.environment -ne 'development'){throw 'DEV operation requires a development environment JSON'}
$project=Get-Content -Raw -LiteralPath $projectPath|ConvertFrom-Json
if(-not $project.name){throw 'UiPath project.json has no name'}
$packageId=[string]$project.name
$cloud=(Required 'UIP_ORCH_URL').TrimEnd('/')
$account=Required 'UIP_ORCH_ACC'
$tenant=Required 'UIP_ORCH_TENANT'
$clientId=Required 'UIP_APP_ID'
$clientSecret=Required 'UIP_APP_SECRET'
$scope=Required 'UIP_APP_SCOPE'
$cliUrl=Required 'UIP_CLI_URL'
$sha=(Required 'UIP_CLI_SHA256').ToUpperInvariant()
if($sha -notmatch '^[A-F0-9]{64}$'){throw 'Invalid CLI SHA256'}
Write-Host "DEV only: $account / $tenant / $($config.folder)"
# UiPath Cloud external-app token endpoint. Verify in your organisation.
$tokenUri="$cloud/$account/identity_/connect/token"
$auth=Invoke-RestMethod -Uri $tokenUri -Method Post -ContentType 'application/x-www-form-urlencoded' -Body @{
  grant_type='client_credentials';client_id=$clientId;client_secret=$clientSecret;scope=$scope
}
if(-not $auth.access_token){throw 'OAuth authentication failed: token not returned'}
$script:orch="$cloud/$account/$tenant/orchestrator_"
$script:headers=@{Authorization="Bearer $($auth.access_token)";Accept='application/json'}
$folders=Api 'GET' 'odata/Folders'
$matched=@($folders.value | Where-Object {
  ($_.PSObject.Properties['FullyQualifiedName'] -and $_.FullyQualifiedName -eq $config.folder) -or
  ($_.PSObject.Properties['DisplayName'] -and $_.DisplayName -eq $config.folder)
})
if($matched.Count -ne 1){throw "Folder '$($config.folder)' not uniquely accessible in DEV"}
$script:headers['X-UIPATH-OrganizationUnitId']=[string]$matched[0].Id
Write-Host 'Connected to DEV Orchestrator.'

# Published package version query; adjust for tenant feed if necessary.
$escaped=[uri]::EscapeDataString("processId='"+$packageId.Replace("'","''")+"'")
$versionsPath="odata/Processes/UiPath.Server.Configuration.OData.GetProcessVersions($escaped)"
try{
  $existingResponse=Api 'GET' $versionsPath
  $versions=@($existingResponse.value | ForEach-Object { $_.Version } | Where-Object { $_ })
}catch{
  $httpStatus=$_.Exception.Response.StatusCode.value__
  if($httpStatus -eq 404){$versions=@()}else{throw}
}
$version=& (Join-Path $PSScriptRoot 'Get-NextPackageVersion.ps1') -ExistingVersions $versions -BaseVersion '1.0.0'
Write-Host "Package $packageId next version: $version"

# Acquire pinned UiPath CLI; do not execute unverified binary.
$cliDir=Join-Path $env:RUNNER_TEMP 'approved-uipath-cli'
New-Item -ItemType Directory -Force $cliDir | Out-Null
$archive=Join-Path $cliDir 'cli.nupkg'
Invoke-WebRequest -Uri $cliUrl -OutFile $archive
if((Get-FileHash $archive -Algorithm SHA256).Hash -ne $sha){throw 'Approved CLI checksum mismatch'}
$expanded=Join-Path $cliDir 'extracted'
Expand-Archive -LiteralPath $archive -DestinationPath $expanded -Force
$cli=Get-ChildItem -Path $expanded -Recurse -Filter 'uipcli.exe' | Select-Object -First 1
if(-not $cli){throw 'Cannot find uipcli.exe'}
$output=Join-Path $env:GITHUB_WORKSPACE 'output'
New-Item -ItemType Directory -Force $output | Out-Null
& $cli.FullName package pack (Resolve-Path $projectPath).Path -o $output -v $version --traceLevel Information
CheckCli 'Pack'
$packages=@(Get-ChildItem -LiteralPath $output -Filter '*.nupkg')
if($packages.Count -ne 1){throw "Expected one package, got $($packages.Count)"}
$package=$packages[0].FullName

# Create missing resources, preserve everything that exists.
foreach($q in $manifest.queues){
  if(@(FindNamed 'QueueDefinitions' $q.name).Count -gt 0){continue}
  $body=@{Name=$q.name;AcceptAutomaticallyRetry=[bool]$q.autoRetry;MaxNumberOfRetries=[int]$q.maxRetries;EnforceUniqueReference=[bool]$q.enforceUniqueReference}
  Api 'POST' 'odata/QueueDefinitions' $body|Out-Null
  Write-Host "Created queue: $($q.name)"
}
foreach($bucket in $manifest.storageBuckets){
  if(@(FindNamed 'Buckets' $bucket.name).Count -gt 0){continue}
  Api 'POST' 'odata/Buckets' @{Name=$bucket.name;StorageProvider='Orchestrator'}|Out-Null
  Write-Host "Created bucket: $($bucket.name)"
}
$credentials=@{}
if($env:UIP_ASSET_CREDENTIALS_JSON){
  $map=$env:UIP_ASSET_CREDENTIALS_JSON|ConvertFrom-Json
  foreach($p in $map.PSObject.Properties){$credentials[$p.Name]=$p.Value}
}
foreach($asset in $config.assets){
  if(@(FindNamed 'Assets' $asset.name).Count -gt 0){continue}
  $body=@{Name=$asset.name;ValueScope='Global';ValueType=$asset.type}
  switch($asset.type){
    'Text' {$body.StringValue=[string]$asset.value}
    'Integer' {$body.IntValue=[int]$asset.value}
    'Bool' {$body.BoolValue=[bool]$asset.value}
    'Credential' {
      $ref=[string]$asset.secretRef
      if(-not $credentials.ContainsKey($ref)){throw "Credential '$($asset.name)' reference '$ref' is unresolved"}
      $c=$credentials[$ref]
      if(-not $c.username -or -not $c.password){throw "Missing username/password for '$ref'"}
      $body.CredentialUsername=[string]$c.username
      $body.CredentialPassword=[string]$c.password
    }
    default {throw "Unsupported asset type '$($asset.type)'"}
  }
  Api 'POST' 'odata/Assets' $body|Out-Null
  Write-Host "Created asset: $($asset.name)"
}
& $cli.FullName package deploy $package $cloud $tenant `
  --accountForApp $account --applicationId $clientId --applicationSecret $clientSecret `
  --applicationScope $scope --organizationUnit $config.folder --traceLevel Information
CheckCli 'Deploy'
Write-Host "DEV package published: $packageId $version"
foreach($trigger in $manifest.triggers){
  if(@(FindNamed 'ProcessSchedules' $trigger.name).Count -gt 0){continue}
  $release=@(FindNamed 'Releases' $trigger.processName)
  if($release.Count -ne 1){throw "Trigger '$($trigger.name)' cannot resolve process '$($trigger.processName)' uniquely"}
  Api 'POST' 'odata/ProcessSchedules' @{
    Name=$trigger.name;Enabled=$false;ReleaseId=[int]$release[0].Id
    StartProcessCron=[string]$trigger.cronExpression;TimeZoneId=[string]$trigger.timeZone;StartStrategy=0
  }|Out-Null
  Write-Host "Created disabled trigger: $($trigger.name)"
}
$check=Api 'GET' $versionsPath
if(@($check.value|Where-Object {$_.Version -eq $version}).Count -eq 0){throw "Version $version not found following deploy"}
Write-Host "DEV deployment verified: $packageId $version"
