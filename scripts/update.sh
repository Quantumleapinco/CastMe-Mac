#!/usr/bin/env bash
# CastMe updater: installs the newest GitHub release into /Applications.
# Run by the LaunchAgent (hourly + at login) and by install.sh. Safe to run by hand.
set -euo pipefail
REPO="Quantumleapinco/CastMe-Mac"
APP="/Applications/CastMe.app"
SUPPORT="$HOME/Library/Application Support/CastMe"
LOG="$SUPPORT/update.log"
mkdir -p "$SUPPORT"
log() { echo "$(date '+%F %T') $*" >> "$LOG"; }

# keep the updater itself fresh
if curl -fsSL "https://raw.githubusercontent.com/$REPO/main/scripts/update.sh" -o "$SUPPORT/update.sh.new" 2>/dev/null \
   && head -1 "$SUPPORT/update.sh.new" | grep -q '^#!'; then
  mv "$SUPPORT/update.sh.new" "$SUPPORT/update.sh"; chmod +x "$SUPPORT/update.sh"
else
  rm -f "$SUPPORT/update.sh.new"
fi

if curl -fsSL "https://raw.githubusercontent.com/$REPO/main/scripts/permissions.sh" -o "$SUPPORT/permissions.sh.new" 2>/dev/null    && head -1 "$SUPPORT/permissions.sh.new" | grep -q '^#!'; then
  mv "$SUPPORT/permissions.sh.new" "$SUPPORT/permissions.sh"; chmod +x "$SUPPORT/permissions.sh"
else
  rm -f "$SUPPORT/permissions.sh.new"
fi

JSON="$(curl -fsSL -H 'Accept: application/vnd.github+json' "https://api.github.com/repos/$REPO/releases/latest")" || { log "no network / API error"; exit 0; }
TAG="$(printf '%s' "$JSON" | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name": *"v?([^"]+)".*/\1/')"
URL="$(printf '%s' "$JSON" | grep '"browser_download_url"' | grep -m1 '\.zip"' | sed -E 's/.*"(https[^"]+)".*/\1/')"
[ -n "$TAG" ] && [ -n "$URL" ] || { log "no release found"; exit 0; }

CUR="none"
[ -d "$APP" ] && CUR="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$APP/Contents/Info.plist" 2>/dev/null || echo none)"
if [ "$CUR" = "$TAG" ]; then log "up to date ($CUR)"; exit 0; fi

# never replace the app while a stream is running; try again next hour
if pgrep -x CastMe >/dev/null 2>&1; then log "CastMe running, update $TAG postponed"; exit 0; fi

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
log "updating $CUR -> $TAG"
curl -fsSL "$URL" -o "$TMP/CastMe.zip"
ditto -x -k "$TMP/CastMe.zip" "$TMP/out"
[ -d "$TMP/out/CastMe.app" ] || { log "bad archive"; exit 1; }
rm -rf "$APP.old"; [ -d "$APP" ] && mv "$APP" "$APP.old"
mv "$TMP/out/CastMe.app" "$APP"
rm -rf "$APP.old"
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true
log "installed $TAG"
