Describe 'Numeric UiPath package version allocation' {
  It 'sorts 1.0.10 higher than 1.0.9' {
    & "$PSScriptRoot/../scripts/Get-NextPackageVersion.ps1" -ExistingVersions @('1.0.9','1.0.10','1.0.3') | Should -Be '1.0.11'
  }
  It 'increments the fourth segment when existing packages use four components' {
    & "$PSScriptRoot/../scripts/Get-NextPackageVersion.ps1" -ExistingVersions @('1.2.3.4','1.2.2') | Should -Be '1.2.3.5'
  }
  It 'uses base version with no existing releases' {
    & "$PSScriptRoot/../scripts/Get-NextPackageVersion.ps1" -ExistingVersions @() -BaseVersion '1.0.0' | Should -Be '1.0.0'
  }
  It 'handles numeric ordering of four-component versions' {
    & "$PSScriptRoot/../scripts/Get-NextPackageVersion.ps1" -ExistingVersions @('1.2.3.9','1.2.3.10') | Should -Be '1.2.3.11'
  }
}
