# Inspect GLB structure and report whether embedded character animations are identifiable.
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
    if ($bytes.Length -lt 20) { Write-Host "$name : INVALID (too small)" -ForegroundColor Red; continue }
    $magic = [System.Text.Encoding]::ASCII.GetString($bytes, 0, 4)
    if ($magic -ne "glTF") { Write-Host "$name : INVALID GLB header ($magic)" -ForegroundColor Red; continue }

    $version = [BitConverter]::ToUInt32($bytes, 4)
    $jsonLength = [BitConverter]::ToUInt32($bytes, 12)
    $jsonType = [BitConverter]::ToUInt32($bytes, 16)
    if ($version -ne 2 -or $jsonType -ne 0x4E4F534A -or (20 + $jsonLength) -gt $bytes.Length) {
        Write-Host "$name : INVALID GLB structure" -ForegroundColor Red
        continue
    }

    $jsonText = [System.Text.Encoding]::UTF8.GetString($bytes, 20, [int]$jsonLength).Trim([char]0, [char]32)
    $doc = $jsonText | ConvertFrom-Json
    $meshes = @($doc.meshes)
    $materials = @($doc.materials)
    $skins = @($doc.skins)
    $animations = @($doc.animations)
    $nodes = @($doc.nodes)
    $sizeMb = [Math]::Round($bytes.Length / 1MB, 2)

    Write-Host ""
    Write-Host "$name  ($sizeMb MB)" -ForegroundColor Cyan
    Write-Host "  GLB version : $version"
    Write-Host "  Nodes       : $($nodes.Count)"
    Write-Host "  Meshes      : $($meshes.Count)"
    Write-Host "  Materials   : $($materials.Count)"
    Write-Host "  Skins/rigs  : $($skins.Count)"

    foreach ($skinIndex in 0..([Math]::Max(0, $skins.Count - 1))) {
        if ($skins.Count -gt 0) {
            $skin = $skins[$skinIndex]
            $jointCount = @($skin.joints).Count
            $skeletonName = "not named"
            if ($null -ne $skin.skeleton -and $skin.skeleton -lt $nodes.Count) {
                $skeletonName = $nodes[$skin.skeleton].name
            }
            Write-Host "  Skin $skinIndex : $jointCount joints; skeleton node: $skeletonName"
        }
    }

    Write-Host "  Animations  : $($animations.Count)"
    for ($i = 0; $i -lt $animations.Count; $i++) {
        $animation = $animations[$i]
        $animationName = $animation.name
        if ([string]::IsNullOrWhiteSpace($animationName)) { $animationName = "(unnamed)" }
        $channels = @($animation.channels)
        $samplers = @($animation.samplers)
        $targets = @()
        foreach ($channel in $channels) {
            $target = $channel.target
            $nodeName = "unknown node"
            if ($null -ne $target.node -and $target.node -lt $nodes.Count) {
                $nodeName = $nodes[$target.node].name
                if ([string]::IsNullOrWhiteSpace($nodeName)) { $nodeName = "node_$($target.node)" }
            }
            $targets += "$nodeName/$($target.path)"
        }
        Write-Host "    [$i] $animationName : $($channels.Count) channels, $($samplers.Count) samplers"
        if ($targets.Count -gt 0) { Write-Host "        Targets: $($targets -join ', ')" }
    }

    if ($name -ne "cricket-stadium.glb" -and ($skins.Count -eq 0 -or $animations.Count -eq 0)) {
        Write-Host "  WARNING: Character asset lacks a skin or animation clip." -ForegroundColor Yellow
    }
    elseif ($name -ne "cricket-stadium.glb") {
        $jointTotal = 0
        foreach ($skin in $skins) { $jointTotal += @($skin.joints).Count }
        if ($jointTotal -lt 15 -or @($animations[0].channels).Count -lt 5) {
            Write-Host "  WARNING: Rig/animation may be too simple for full cricket actions; inspect in Godot." -ForegroundColor Yellow
        }
    }
}
