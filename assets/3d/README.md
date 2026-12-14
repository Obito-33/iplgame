# Free cricket 3D assets

Run this from the repository root in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\install_free_cricket_assets.ps1
```

The installer downloads three CC0 GLB assets into this folder:
- `cricket-batsman.glb`
- `cricket-bowler.glb`
- `cricket-stadium.glb`

Sources:
- Cricket batsman: https://mint.gg/free-3d-models/cricket-batsman-character
- Cricket bowler: https://mint.gg/free-3d-models/cricket-bowler-character
- Cricket stadium: https://mint.gg/free-3d-models/cricket-stadium

The source pages identify these models as CC0 1.0. The batsman and bowler downloads are static meshes without skeletons or animation clips. They improve the player visuals, but they do not provide animated batting/bowling. The match scene uses the downloaded batsman, bowler and stadium when present, and retains fallback geometry when assets are not installed.
