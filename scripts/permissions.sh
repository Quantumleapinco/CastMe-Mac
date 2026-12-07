#!/usr/bin/env bash
# Guides the user through the macOS permissions CastMe needs for keyboard and mouse.
# macOS does not allow any program to grant these itself; this opens the exact panes.
APP="/Applications/CastMe.app"
ACC="x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
INP="x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent"
ask() { osascript -e "button returned of (display dialog \"$1\" with title \"CastMe permissions\" buttons {\"$2\",\"$3\"} default button \"$3\")" 2>/dev/null; }

[ -d "$APP" ] && open -R "$APP"
[ "$(ask "Step 1 of 2: Accessibility.

In the window that opens, turn ON CastMe (use + and pick CastMe from the Finder window if it is not listed)." "Cancel" "Open Accessibility")" = "Open Accessibility" ] || exit 0
open "$ACC"
[ "$(ask "Step 2 of 2: Input Monitoring.

Turn ON CastMe here too." "Cancel" "Open Input Monitoring")" = "Open Input Monitoring" ] || exit 0
open "$INP"
ask "After turning both ON, quit CastMe completely (Cmd+Q) and open it again. Permissions apply only after a restart." "Close" "Open CastMe" >/dev/null
osascript -e 'tell application "CastMe" to quit' 2>/dev/null; sleep 1; open "$APP"
