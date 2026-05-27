$tag = $env:GITHUB_REF -replace 'refs/tags/'
$changelogPath = Join-Path $PSScriptRoot "CHANGELOG.md"
$outputPath = Join-Path $PSScriptRoot "RELEASE_CHANGELOG.md"

$changeLog = Get-Content $changelogPath
Out-File -FilePath $outputPath -NoNewline

$found = $false
foreach ($line in $changeLog) {
  $versionLine = $line -match '<a name="(.*)"></a>'
  if ($versionLine) {
    $version = $Matches.1
    if (-Not $found) {
      # Japanese-only fork: accept tags like "<version>-ja" in addition to
      # an exact match, so fork releases can reuse upstream changelog entries.
      if ($version -ne $tag -and $tag -notmatch "^$([regex]::Escape($version))-") {
        # version mismatch
        Write-Output "version mismatch: changelog is ${version} but tag is ${tag}"
        exit 1
      } else {
        $found = $true
        Write-Output "extracting changelog for ${version} (tag ${tag})"
        continue
      }
    } else {
      exit 0
    }
  }
  $line | Out-File -FilePath $outputPath -Append
}
