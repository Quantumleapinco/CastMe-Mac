# CastMe for macOS (Apple Silicon)

A rebranded build of the open-source [Moonlight Qt](https://github.com/moonlight-stream/moonlight-qt)
client (VideoToolbox hardware decode) for streaming from a Windows PC running Sunshine / CastMe.
This repo holds only build scripts and CI; see NOTICE (GPLv3).

## Requirements
- Mac with Apple Silicon (M1/M2+), recent macOS, Xcode Command Line Tools (`xcode-select --install`)
- Homebrew (the script installs `qt`)
- Upstream docs name Xcode 15+ and Qt 6.11+ (README on master); `brew install qt` gives the current Qt 6.

## Install (auto-updating)
Paste in Terminal on the Mac:
```
curl -fsSL https://raw.githubusercontent.com/Quantumleapinco/CastMe-Mac/main/scripts/install.sh | bash
```
Installs CastMe into /Applications and a LaunchAgent that checks for a new release hourly and at login
(skips while CastMe is running). Every push to `main` builds and publishes a release via CI.
Log: `~/Library/Application Support/CastMe/update.log`. Remove: `launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/com.castme.update.plist`.

## Keyboard and mouse permissions
macOS requires Accessibility and Input Monitoring for CastMe. Open **CastMe Permissions** (installed next to CastMe in
/Applications) or run `bash scripts/permissions.sh`; it opens each pane in turn. macOS does not let any program grant
these automatically.

## Quick start (build from source instead)
```
git clone https://github.com/Quantumleapinco/CastMe-Mac.git && cd CastMe-Mac
./scripts/build.sh
open dist/CastMe.app
```
Output: `dist/CastMe.app`, plus a DMG and zip in `dist/`. Optional: `./scripts/set-defaults.sh` (quit app first).
Or download a prebuilt DMG from the GitHub Releases page (built by `.github/workflows/build-mac.yml` on `v*` tags).

## Gatekeeper
The app is ad-hoc signed, not notarized. If macOS blocks it:
```
xattr -dr com.apple.quarantine dist/CastMe.app   # or /Applications/CastMe.app
```

## Pairing
1. Open CastMe, add the PC (auto-discovered, or add by IP).
2. Moonlight shows a 4-digit PIN.
3. Enter the PIN in the CastMe Windows dashboard. Then launch a stream.

## 4K TV over HDMI
- Use wired Ethernet on both ends; enable TV Game Mode.
- Check what the Mac/HDMI adapter supports: many setups do 4K60 or 1080p120, not 4K120. Pick resolution/FPS accordingly; HEVC is preferred.
- Start with ~50-80 Mbps for 4K60 and lower if you see drops.

## Troubleshooting
- Windows firewall: TCP 47984/47989/48010, UDP 47998-48000 (and 47999/48000 range) must be open.
- Discovery uses mDNS (`_nvstream._tcp`); if the PC is not listed, add it by IP. Client and PC should be on the same subnet.
- Stutter: wired network, lower bitrate, try 1080p.

## Defaults (set-defaults.sh)
Sets `videocfg=2` (force HEVC), `framepacing=false`, `vsync=false` in domain `com.moonlight-stream.Moonlight`.
Key names and values were read from upstream `streamingpreferences.h/.cpp`.

## Unverified (not built or tested; written on Windows)
- Nothing here has been run on a Mac or in CI. The scripts passed `bash -n` only.
- The QSettings plist domain `com.moonlight-stream.Moonlight` is derived from upstream main.cpp (org domain/app name) via Qt's naming rule, not observed. Check `defaults domains`.
- Upstream has no "unlock all FPS" setting key (only `unlockbitrate`); not set. Frame pacing already defaults to off upstream.
- `setup-deps.py` behavior, qmake arm64 flags (`QMAKE_APPLE_DEVICE_ARCHS`), and `brew install qt` sufficiency were taken from upstream docs/generate-dmg.sh but not executed. Upstream's script also uses `create-dmg`; this repo uses `hdiutil` instead.
- Info.plist edit via PlistBuddy and ad-hoc re-signing after rename are untested.
