# Character asset pipeline (Godot 4.8)

This project intentionally does not load the previously downloaded cricket GLBs. Their inspection reported only one joint and one animation channel with unknown targets, so they are not accepted as player characters.

## 1. Obtain a valid base humanoid

1. Open the official [Adobe Mixamo](https://www.mixamo.com/) site and sign in with an Adobe ID.
2. Choose a generic athletic humanoid character (for example, Y Bot) rather than a real cricketer's likeness.
3. Keep the character in a neutral T-pose or A-pose.
4. Download the character as **FBX Binary**, with **Skin** included, at the default T-pose.
5. Save it as `assets/3d/players/base_humanoid.fbx`.

Adobe states that Mixamo characters and animations can be used royalty-free in personal, commercial, and non-profit projects, subject to its stated terms. See the [Mixamo FAQ](https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html). Keep a copy of the applicable terms with the project.

## 2. Obtain compatible movement clips

Download separate FBX animation files from Mixamo using the same character/skeleton:
- Idle
- Walking
- Running
- Jumping (optional)
- Standing reaction (optional)

For animation-only downloads, choose **Without Skin**. Use consistent character selection and export settings. Put the files in `assets/3d/animations/` with clear names such as `idle.fbx`, `walk.fbx`, and `run.fbx`.

Mixamo does not guarantee cricket-specific batting or bowling clips. Do not label generic punches, throws, or other unrelated motions as cricket animations. Those actions need purpose-built animation clips, authored in Blender or obtained from a suitable cricket-specific licensed source.

## 3. Inspect before integration

Run from the repository root in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\\tools\\inspect_cricket_assets.ps1
```

The current inspector checks the existing named GLBs. For the FBX files, import them in Godot first and inspect the imported scene:
- A visible skinned mesh is present.
- A `Skeleton3D` exists.
- The skeleton has a complete humanoid body hierarchy (prefer the Godot `SkeletonProfileHumanoid` mapping, up to 56 standard bones).
- The animation player contains meaningful, named clips.
- The clips animate the expected body parts rather than a single unknown target.

Do not treat a file size, GLB/FBX extension, or the presence of one skin entry as proof of a usable character.

## 4. Retarget in Godot

1. Open the imported character scene's advanced import settings.
2. Select its `Skeleton3D` and assign a `BoneMap` using `SkeletonProfileHumanoid`.
3. Review auto-mapped bones; correct missing or mismatched mappings.
4. For shared animation libraries, use Godot's retarget import options and check bone rests and animation track paths.
5. Preview every clip on the target character before using it in a match.

Godot's retargeting documentation explains that bone names and bone-rest transforms must be compatible; matching names alone is not sufficient:
https://docs.godotengine.org/en/4.8/tutorials/assets_pipeline/retargeting_3d_skeletons.html

## 5. Project acceptance checklist

A character is ready for integration only after:
- It loads without import errors in Godot 4.8.
- Its mesh is visibly skinned to a valid humanoid skeleton.
- The skeleton has at least 15 meaningful bones; a standard humanoid mapping is preferred.
- Idle, walk, and run clips visibly animate the correct body parts.
- No severe mesh deformation, floating feet, broken joints, or scale/orientation errors appear.
- The target Windows PC and Android profiles are tested separately.

Cricket actions are a separate acceptance gate:
- Batting stance and bat swing.
- Bowling run-up and delivery.
- Fielding/catching and diving.
- Running between wickets.
- Wicket and boundary celebrations.

Only clips that pass a visual preview should be connected to gameplay. Until then, the current procedural player placeholders remain in use.
