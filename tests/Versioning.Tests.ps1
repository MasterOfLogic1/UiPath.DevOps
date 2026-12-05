Describe 'Numeric version allocation' {
 It 'sorts 1.0.10 higher than 1.0.9' {
  & "$PSScriptRoot/../scripts/Get-NextPackageVersion.ps1" -ExistingVersions @('1.0.9','1.0.10','1.0.3') | Should -Be '1.0.11'
 }
 It 'supports four-part existing versions' {
  & "$PSScriptRoot/../scripts/Get-NextPackageVersion.ps1" -ExistingVersions @('1.2.3.4','1.2.2') | Should -Be '1.2.4'
 }
 It 'uses base version with no existing releases' {
  & "$PSScriptRoot/../scripts/Get-NextPackageVersion.ps1" -ExistingVersions @() -BaseVersion '1.0.0' | Should -Be '1.0.0'
 }
}
