# Microsoft Store package (MSIX)

Dangal in the Microsoft Store is the ordinary Windows build (`Dangal.exe` from the
"Windows Desktop" export) wrapped in an `.msix` package. The installer, the Linux packages
and the snap are built exactly as before; this is one more output next to them.

## Where the package comes from

Every "Build and release" run on GitHub also builds the package (job **msix**) and keeps it on
the run page under **Artifacts → msix-package** (`Dangal_<version>.0_x64.msix`). It is never
attached to a GitHub release and never sent to the Store from here.

To package the Windows export of an earlier run again, start the **Microsoft Store package**
workflow by hand and give it that run's number.

The package is **unsigned** on purpose. Microsoft signs it during Store certification, so there
is no certificate or secret in this repository. An unsigned package cannot be installed by
double-clicking it; that is expected.

## Submitting (done by the maintainer, by hand)

Partner Center → Dangal → start a submission → **Packages** → upload the `.msix` → fill in the
listing, age rating and privacy answers → submit for certification.

## What is in here

| File | What it is |
|---|---|
| `AppxManifest.xml` | The package description. The identity values come from Partner Center and must not change. |
| `Assets/` | Store and tile pictures, made from `icon.png`. |
| `make_tiles.gd` | Makes `Assets/` again when the icon changes (how to run it is at the top of the file). |
| `build-msix.ps1` | Builds the package with `makepri` and `makeappx` from the Windows SDK. |
| `test-msix.ps1` | CI only: installs a signed copy on the throwaway runner and runs the game from it. |

## Facts worth knowing

- **Version**: taken from `config/version` in `project.godot` with `.0` added (1.1.1 → 1.1.1.0).
  The Store refuses a version it has already seen, so every submission needs a new game version.
- **Capabilities**: only `runFullTrust`, which every packaged desktop program needs. The game
  has no network code, so no network capability is declared.
- **Settings**: the game keeps `settings.cfg` in Godot's user folder. Inside the package Windows
  redirects that to the app's own private folder
  (`%LOCALAPPDATA%\Packages\QuietByteHQ.Dangal_…\LocalCache\Roaming\Godot\app_userdata\Dangal`).
  It is kept across launches and updates and removed when the app is uninstalled.
- **Updates**: the game has no update check of its own; the Store updates Store installs.
