# Project Memory

## Important Decisions

- Store the `246817889` byte APK as six GitHub-safe binary chunks under `chunks/`.
- Use `47185920` byte chunk targets, keeping each part below the common GitHub large-file warning threshold.
- Rebuild to the ASCII filename `weimai-camera.apk` so cloud and Linux agents avoid filename encoding surprises.
- Keep `MANIFEST.json`, `SHA256SUM.txt`, `rebuild.py`, and `rebuild.ps1` in the repo for reproducible validation.

## Project Context

- This repository is an artifact archive for `微脉相机.apk`.
- The original local source path was outside the repo and is not required after the split chunks are committed.
- Cloud agents should clone this repository and run `python ./rebuild.py` to restore the APK.

## Reusable Pattern

- For files larger than GitHub's normal single-file limit, split into deterministic `chunks/*.partNNN` files.
- Commit a manifest with original size, original SHA256, chunk sizes, and per-chunk SHA256 values.
- Provide a cross-platform Python rebuild script plus a PowerShell rebuild script for Windows operators.

## Architecture Notes

- Binary payloads live only under `chunks/`.
- Metadata and reconstruction tooling live at repository root.
- The rebuilt APK is ignored by git via `.gitignore`, keeping derived output separate from committed source artifacts.
