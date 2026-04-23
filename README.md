# weimai-camera.apk archive

This repository stores `微脉相机.apk` as GitHub-safe split parts so cloud agents can clone the repo and rebuild the APK locally.

## Files

- Original filename: `微脉相机.apk`
- Rebuilt filename: `weimai-camera.apk`
- Original size: `246817889` bytes
- Original SHA256: `dc4f40e4c475294da21859a0efe1febf0b31aa30406e9a0f315f48881a3333a2`
- Split count: `6`
- Split size target: `47185920` bytes

## Pull and Rebuild

```powershell
git clone https://github.com/dsxx134/weimai-camera-apk-archive.git
cd weimai-camera-apk-archive
python ./rebuild.py
```

On Windows PowerShell:

```powershell
./rebuild.ps1
```

Both rebuild scripts verify every part checksum before writing the final APK, then verify the rebuilt file against the original SHA256.

## Manual Check

```powershell
Get-FileHash -Algorithm SHA256 ./weimai-camera.apk
```

Expected:

```text
dc4f40e4c475294da21859a0efe1febf0b31aa30406e9a0f315f48881a3333a2
```
