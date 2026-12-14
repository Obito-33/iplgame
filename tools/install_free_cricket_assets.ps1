# Downloads free CC0 cricket GLB assets into the Godot project.
# Run from the repository root:
# powershell -ExecutionPolicy Bypass -File .\tools\install_free_cricket_assets.ps1

$ErrorActionPreference = "Stop"
$assetDir = Join-Path (Get-Location) "assets\3d"
New-Item -ItemType Directory -Force -Path $assetDir | Out-Null

$assets = @(
    @{
        Name = "cricket-batsman.glb"
        Url = "https://cdn.mint.gg/owned-artifacts/141880e40c38c195afbdc8359dc620b2e2509c8801a9f5c6efce3d1fd606051a"
    },
    @{
        Name = "cricket-bowler.glb"
        Url = "https://cdn.mint.gg/owned-artifacts/d3f8dbbff7bb5a2b4946d453fedf0881f926d89472c3ec51f0df016fa11de6e5"
    },
    @{
        Name = "cricket-stadium.glb"
        Url = "https://cdn.mint.gg/owned-artifacts/4c6e18d746f3a5133acb401ec407765c0409689958ab58589606d34210f90a53"
    }
)

foreach ($asset in $assets) {
    $destination = Join-Path $assetDir $asset.Name
    Write-Host "Downloading $($asset.Name)..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $asset.Url -OutFile $destination
    $download = [System.IO.File]::ReadAllBytes($destination)
    if ($download.Length -lt 10000) {
        throw "Download appears incomplete: $($asset.Name)"
    }
    $magic = [System.Text.Encoding]::ASCII.GetString($download, 0, 4)
    $version = [BitConverter]::ToUInt32($download, 4)
    if ($magic -ne "glTF" -or $version -ne 2) {
        Remove-Item -Force $destination
        throw "Downloaded file is not a valid glTF 2.0 binary: $($asset.Name)"
    }
    Write-Host "Verified GLB v$version ($([Math]::Round($download.Length / 1MB, 2)) MB): $destination" -ForegroundColor Green
}

Write-Host "All 3D assets downloaded. Reopen Godot and wait for GLB import to finish." -ForegroundColor Green
