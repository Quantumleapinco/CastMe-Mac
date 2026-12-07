#!/usr/bin/env bash
# Low-latency defaults for Moonlight/CastMe via QSettings.
# Domain is DERIVED from upstream main.cpp (org domain moonlight-stream.com, app "Moonlight")
# using Qt's macOS naming rule; it was NOT verified on a real Mac. Check with:
#   defaults domains | tr ',' '\n' | grep -i moonlight
# Quit the app before running. Override: DOMAIN=... ./set-defaults.sh
set -euo pipefail
DOMAIN="${DOMAIN:-com.moonlight-stream.Moonlight}"
defaults write "$DOMAIN" videocfg -int 2        # VCC_FORCE_HEVC (0=auto,1=H264,2=HEVC,4=AV1)
defaults write "$DOMAIN" framepacing -bool false # frame pacing off
defaults write "$DOMAIN" vsync -bool false       # vsync off (lowest latency; may tear)
echo "Applied to $DOMAIN. Note: upstream has no 'unlock all FPS' key; pick 120 FPS in the app if the display supports it."
