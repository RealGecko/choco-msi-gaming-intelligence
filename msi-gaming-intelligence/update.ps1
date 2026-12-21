import-module au

$url = 'https://download-2.msi.com/uti_exe/monitor/Gaming-Intelligence-x64.zip'

function global:au_SearchReplace {
  @{
    ".\tools\chocolateyInstall.ps1" = @{
      "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
      "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
    }
  }
}

function global:au_BeforeUpdate {
  $nuspecPath = Resolve-Path ".\msi-gaming-intelligence.nuspec"
  [xml]$xml = Get-Content $nuspecPath -Raw -Encoding UTF8
  $xml.package.metadata.releaseNotes = $Latest.ReleaseNotes
  $xml.Save($nuspecPath)
}

function global:au_AfterUpdate {
  if ($env:GITHUB_TOKEN -and (Get-Command komac -ErrorAction SilentlyContinue)) {
    komac update MSI.GamingIntelligence `
      --version $Latest.Version `
      --urls $Latest.URL64 `
      --submit

    if ($LASTEXITCODE -ne 0) {
      throw "komac failed with exit code $LASTEXITCODE"
    }
  }
}

function global:au_GetLatest {
  $tempZip = Join-Path $env:TEMP 'Gaming-Intelligence-x64.zip'
  $tempDir = Join-Path $env:TEMP 'Gaming-Intelligence-extract'

  Invoke-WebRequest -Uri $url -OutFile $tempZip -UseBasicParsing
  $hash = (Get-FileHash $tempZip -Algorithm SHA256).Hash

  Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue
  Expand-Archive -Path $tempZip -DestinationPath $tempDir -Force
  $exe = Get-ChildItem $tempDir -Filter '*.exe' -Recurse | Select-Object -First 1
  $version = $exe.VersionInfo.ProductVersion.Trim() -replace '[^\d\.]', ''

  # Fetch release notes from MSI API
  $msiApiUrl = 'https://r.jina.ai/https://pl.msi.com/api/v1/product/support/panel?product=MPG-271QRX-QD-OLED&type=utility&os=Win11%2064'
  $releaseNotes = ''
  
  try {
    $raw = Invoke-RestMethod -Uri $msiApiUrl -Method Get -TimeoutSec 15
    $jsonText = ($raw -split "Markdown Content:\r?\n", 2)[-1].Trim()
    $apiResponse = $jsonText | ConvertFrom-Json
  
    $utilityDownload = $apiResponse.result.downloads.Utility |
      Where-Object { $_.download_file -like '*Gaming-Intelligence-x64.zip' -and $_.download_version -eq $version } |
      Select-Object -First 1
  
    if ($utilityDownload) {
      $releaseNotes = $utilityDownload.download_description
    }
  } catch {
    Write-Warning "Failed to fetch release notes via Jina: $($_.Exception.Message)"
  }

  @{
    URL64        = $url
    Version      = $version
    Checksum64   = $hash
    ChecksumType = 'sha256'
    ReleaseNotes = $releaseNotes
  }
}

update -ChecksumFor none -NoReadme
