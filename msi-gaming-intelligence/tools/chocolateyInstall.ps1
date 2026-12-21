$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$zipArgs = @{
  packageName   = $env:ChocolateyPackageName
  url           = 'https://download-2.msi.com/uti_exe/monitor/Gaming-Intelligence-x64.zip'
  unzipLocation = $toolsDir
  checksum      = '06EEAA63FD1CA514BA61E5874A93130DCCCA9EB5F4C7B96FD42462069948BB91'
  checksumType  = 'sha256'
}
Install-ChocolateyZipPackage @zipArgs

$exeFile = Get-ChildItem -Path $toolsDir -Filter '*.exe' -Recurse | Select-Object -First 1 -ExpandProperty FullName
Install-ChocolateyInstallPackage -PackageName $env:ChocolateyPackageName -FileType 'EXE' -SilentArgs '/VERYSILENT /NORESTART' -File $exeFile
