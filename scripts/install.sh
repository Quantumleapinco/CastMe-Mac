#!/usr/bin/env bash
# One-line installer:
#   curl -fsSL https://raw.githubusercontent.com/Quantumleapinco/CastMe-Mac/main/scripts/install.sh | bash
# Installs CastMe into /Applications and keeps it updated automatically (hourly + at login).
set -euo pipefail
REPO="Quantumleapinco/CastMe-Mac"
SUPPORT="$HOME/Library/Application Support/CastMe"
AGENT="$HOME/Library/LaunchAgents/com.castme.update.plist"
mkdir -p "$SUPPORT" "$HOME/Library/LaunchAgents"
curl -fsSL "https://raw.githubusercontent.com/$REPO/main/scripts/update.sh" -o "$SUPPORT/update.sh"
chmod +x "$SUPPORT/update.sh"
"$SUPPORT/update.sh"
# "CastMe Permissions" helper app: one click opens the macOS panes CastMe needs
HELPER="/Applications/CastMe Permissions.app"
rm -rf "$HELPER"
osacompile -o "$HELPER" -e "do shell script \"/bin/bash '$SUPPORT/permissions.sh' >/dev/null 2>&1 &\"" 2>/dev/null || true
cat > "$AGENT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>com.castme.update</string>
<key>ProgramArguments</key><array><string>/bin/bash</string><string>$SUPPORT/update.sh</string></array>
<key>RunAtLoad</key><true/>
<key>StartInterval</key><integer>3600</integer>
</dict></plist>
PLIST
launchctl bootout "gui/$(id -u)" "$AGENT" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$AGENT"
if [ -d /Applications/CastMe.app ]; then
  echo "CastMe installed. Auto-update on. Opening..."; open /Applications/CastMe.app
  echo "Keyboard/mouse: open \"CastMe Permissions\" in Applications and follow the steps."
else
  echo "Install failed. See $SUPPORT/update.log (a release may not exist yet)."; exit 1
fi
