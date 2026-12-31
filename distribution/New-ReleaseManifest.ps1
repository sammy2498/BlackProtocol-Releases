param(
 [Parameter(Mandatory=$true)][string]$GamePackage,
 [Parameter(Mandatory=$true)][string]$LauncherPackage,
 [Parameter(Mandatory=$true)][version]$GameVersion,
 [Parameter(Mandatory=$true)][version]$LauncherVersion,
 [string]$Output = "manifest.json"
)
$ErrorActionPreference = 'Stop'
function PackageInfo([string]$Path,[version]$Version) {
 $file = Get-Item -LiteralPath $Path
 if ($file.PSIsContainer -or $file.Length -eq 0) { throw "Invalid package: $Path" }
 @{version=$Version.ToString();asset=$file.Name;sha256=(Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant();bytes=$file.Length}
}
$manifest = @{schemaVersion=1;game=(PackageInfo $GamePackage $GameVersion);launcher=(PackageInfo $LauncherPackage $LauncherVersion)}
$json = $manifest | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Output),$json,(New-Object System.Text.UTF8Encoding($false)))
