# URCLAIM Loader

A standalone Android companion app for managing `.yourclaim` mod packages.

## Current first milestone
- Flutter Android app with a red/black URCLAIM interface.
- Import a `.yourclaim` ZIP package.
- Inspect its `manifest.json` and list package contents.
- Reject unsafe archive paths and malformed packages.
- GitHub Actions builds a release APK for 32-bit ARM and 64-bit ARM.

## Important limitation
This first milestone is a **package manager and inspector**, not yet a native Geometry Dash mod runtime. Android apps cannot simply load code into another app. Actual in-game mod execution will require a separately engineered and tested native integration with Geometry Dash. This project does not claim to execute mods or replace Geode yet.

## Package format (v1)
A `.yourclaim` file is a ZIP archive containing a root `manifest.json`:

```json
{
  "format": "yourclaim",
  "formatVersion": 1,
  "id": "example.my-mod",
  "name": "My Mod",
  "version": "1.0.0"
}
```

Additional assets may be included in the archive. The app inspects package contents but does not run executable code from imported archives.

## Build
Push to GitHub to run **Build URCLAIM Loader APK** under Actions. The workflow uploads a release APK artifact.
