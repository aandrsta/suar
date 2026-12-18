# Suar launcher

To update the launcher, replace `assets/brand/logo.png` with a square transparent PNG. From Windows PowerShell in the project root, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\scripts\update-launcher.ps1
```

This regenerates the five Android mipmap densities. The manifest uses `@mipmap/ic_launcher`. Android 8+ combines the transparent foreground with the background in `res/values/colors.xml`. The script does not build or install the app.

Original transparent foreground generated with the built-in image_gen tool. The launcher uses the same artwork over a navy background. Android resources are in `android/app/src/main/res/`.

## Prompt

Create one original 1:1 Android launcher icon foreground sprite for Suar, a pixel art DevOps RPG. Transparent background. A single very bold, chunky, charming red and ivory striped lighthouse, front view on a tiny dark rocky islet with two chunky mint-turquoise wave crests curled at its foot. A very prominent glowing amber golden square lantern under the cherry red cap roof, with short gold pixel light beams to either side and two tiny pixel sparkles. A large dark navy panel on the tower displays a clearly shaped luminous mint terminal prompt symbol >_ as its only marking. Nostalgic carefully hand-pixelled 16-bit game item with a simple strong stepped silhouette, deep navy outlines, limited flat color clusters, crisp square pixel grid and high contrast at 48px. Centered compact composition roughly as wide as tall with balanced margins. Transparent all around. No background color, no sky, no scenery beyond the one small base, no tile, no frame, no lettering, no watermark, no text apart from >_, no soft glows, no gradients.
