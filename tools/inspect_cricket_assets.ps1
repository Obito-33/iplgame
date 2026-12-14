# Inspect downloaded GLB files for meshes, materials, skeletons and embedded animations.
# Run from repository root:
# powershell -ExecutionPolicy Bypass -File .\tools\inspect_cricket_assets.ps1

$ErrorActionPreference = "Stop"
$assetDir = Join-Path (Get-Location) "assets\3d"
$files = @("cricket-batsman.glb", "cricket-bowler.glb", "cricket-stadium.glb")

foreach ($name in $files) {
    $path = Join-Path $assetDir $name
    if (-not (Test-Path $path)) {
        Write-Host "$name : MISSING" -ForegroundColor Yellow
        continue
    }

    $bytes = [System.IO.File]::ReadAllBytes($path)
    if ($bytes.Length -lt 20) {
        Write-Host "$name : INVALID (too small)" -ForegroundColor Red
        continue
    }

    $magic = [System.Text.Encoding]::ASCII.GetString($bytes, 0, 4)
    if ($magic -ne "glTF") {
        Write-Host "$name : INVALID GLB header ($magic)" -ForegroundColor Red
        continue
    }

    $version = [BitConverter]::ToUInt32($bytes, 4)
    $jsonLength = [BitConverter]::ToUInt32($bytes, 12)
    $jsonType = [BitConverter]::ToUInt32($bytes, 16)
    if ($version -ne 2 -or $jsonType -ne 0x4E4F534A -or (20 + $jsonLength) -gt $bytes.Length) {
        Write-Host "$name : INVALID GLB structure" -ForegroundColor Red
        continue
    }

    $jsonText = [System.Text.Encoding]::UTF8.GetString($bytes, 20, [int]$jsonLength).Trim([char]0, [char]32)
    $doc = $jsonText | ConvertFrom-Json
    $meshCount = @($doc.meshes).Count
    $materialCount = @($doc.materials).Count
    $skinCount = @($doc.skins).Count
    $animationCount = @($doc.animations).Count
    $nodeCount = @($doc.nodes).Count
    $sizeMb = [Math]::Round($bytes.Length / 1MB, 2)

    Write-Host ""
    Write-Host "$name  ($sizeMb MB)" -ForegroundColor Cyan
    Write-Host "  GLB version : $version"
    Write-Host "  Nodes       : $nodeCount"
    Write-Host "  Meshes      : $meshCount"
    Write-Host "  Materials   : $materialCount"
    Write-Host "  Skins/rigs  : $skinCount"
    Write-Host "  Animations  : $animationCount"
    if ($name -ne "cricket-stadium.glb" -and ($skinCount -eq 0 -or $animationCount -eq 0)) {
        Write-Host "  NOTE: This character asset is not a complete rigged + animated model." -ForegroundColor Yellow
    }
}
