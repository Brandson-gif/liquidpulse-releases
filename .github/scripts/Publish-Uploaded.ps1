param([Parameter(Mandatory=$true)][string]$Repository,[string]$Commit,[switch]$PrepareOnly)
$ErrorActionPreference='Stop'
if($Repository -notmatch '^[A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9][A-Za-z0-9._-]*$'){throw 'Invalid repository.'}
$exeName='LiquidPulse-V1-External.exe'
$exe=Join-Path (Get-Location) "incoming/$exeName"
$file=Get-Item -LiteralPath $exe
if($file.Length -lt 1 -or $file.Length -gt 104857600){throw 'Invalid application size.'}
# Reads assembly metadata without running the uploaded application.
$assembly=[Reflection.AssemblyName]::GetAssemblyName($file.FullName)
if($assembly.Name -ne 'LiquidPulse-V1-External'){throw 'Unexpected application name.'}
$version=$assembly.Version.ToString()
if($version -notmatch '^\d+\.\d+\.\d+\.\d+$'){throw 'Four-part version required.'}
$tag="v$version"
$out=Join-Path (Get-Location) 'release-output'
New-Item -ItemType Directory -Force -Path $out | Out-Null
Copy-Item -LiteralPath $exe -Destination (Join-Path $out $exeName)
$hash=(Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLowerInvariant()
$manifest=[ordered]@{version=$version;url="https://github.com/$Repository/releases/download/$tag/$exeName";sha256=$hash;size=$file.Length;notes="LiquidPulse update $version"}
[IO.File]::WriteAllText((Join-Path $out 'update.json'),($manifest|ConvertTo-Json),[Text.UTF8Encoding]::new($false))
Compress-Archive -LiteralPath $exe -DestinationPath (Join-Path $out 'LiquidPulse-V1-External.zip') -Force
if($PrepareOnly){Write-Output "Prepared $version; nothing uploaded.";return}
if($Commit -notmatch '^[a-fA-F0-9]{40}$'){throw 'A valid source commit is required.'}
$releasesText=& gh api "repos/$Repository/releases?per_page=100"
if($LASTEXITCODE -ne 0){throw 'Could not read existing releases.'}
$releases=$releasesText|ConvertFrom-Json
$existing=$releases|Where-Object tag_name -eq $tag|Select-Object -First 1
if($existing -and -not $existing.draft){throw "Version $version is already published. Build a higher version."}
foreach($release in $releases){
 if(-not $release.draft -and -not $release.prerelease -and $release.tag_name -match '^v(\d+\.\d+\.\d+\.\d+)$'){
  if([version]$Matches[1] -ge [version]$version){throw 'Upload must be newer than existing stable releases.'}
 }
}
$notes=Join-Path $out 'notes.txt'
@"
LiquidPulse-V1-External $version

Download LiquidPulse-V1-External.exe or extract the ZIP.
Existing configured clients detect this release on startup or within five minutes.
Select Install update on Home to install and restart. Settings are preserved.
"@ | Set-Content -LiteralPath $notes
if(-not $existing){
 & gh release create $tag --repo $Repository --target $Commit --title "LiquidPulse-V1-External $version" --notes-file $notes --draft
 if($LASTEXITCODE -ne 0){throw 'Could not create draft release.'}
}
& gh release upload $tag (Join-Path $out $exeName) (Join-Path $out 'update.json') (Join-Path $out 'LiquidPulse-V1-External.zip') --repo $Repository --clobber
if($LASTEXITCODE -ne 0){throw 'Upload failed. Release remains a draft; rerun the workflow.'}
& gh release edit $tag --repo $Repository --draft=false --latest
if($LASTEXITCODE -ne 0){throw 'Could not publish release.'}
Write-Output "Published https://github.com/$Repository/releases/tag/$tag"
