Describe 'Deployment manifest validation' {
  It 'accepts empty queues buckets and triggers' {
    $directory=Join-Path $TestDrive 'empty'
    New-Item -ItemType Directory -Path $directory -Force | Out-Null
    $m=Join-Path $directory 'manifest.json'
    $c=Join-Path $directory 'development.json'
    '{"schemaVersion":"1.0","queues":[],"storageBuckets":[],"triggers":[]}' | Set-Content -LiteralPath $m
    '{"environment":"development","folder":"RCM","enableTriggers":false,"assets":[]}' | Set-Content -LiteralPath $c
    { & "$PSScriptRoot/../scripts/Validate-Configuration.ps1" -ManifestPath $m -EnvironmentPath $c } | Should -Not -Throw
  }
  It 'rejects an asset with no name' {
    $directory=Join-Path $TestDrive 'invalid'
    New-Item -ItemType Directory -Path $directory -Force | Out-Null
    $m=Join-Path $directory 'manifest.json'
    $c=Join-Path $directory 'development.json'
    '{"schemaVersion":"1.0","queues":[],"storageBuckets":[],"triggers":[]}' | Set-Content -LiteralPath $m
    '{"environment":"development","folder":"RCM","enableTriggers":false,"assets":[{"type":"Text","value":"example"}]}' | Set-Content -LiteralPath $c
    { & "$PSScriptRoot/../scripts/Validate-Configuration.ps1" -ManifestPath $m -EnvironmentPath $c } | Should -Throw '*missing name*'
  }
}
