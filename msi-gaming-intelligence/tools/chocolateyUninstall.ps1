$ErrorActionPreference = 'Stop'
$packageName = $env:ChocolateyPackageName
$softwareName = 'Gaming Intelligence*'

[array]$key = Get-UninstallRegistryKey -SoftwareName $softwareName
if ($key.Count -eq 1) {
  $uninstallString = $key[0].UninstallString
  Uninstall-ChocolateyPackage -PackageName $packageName -FileType 'EXE' -SilentArgs '/VERYSILENT /NORESTART' -File $uninstallString
} elseif ($key.Count -gt 1) {
  Write-Warning "Multiple matches found for '$softwareName'. Skipping automatic uninstall."
}