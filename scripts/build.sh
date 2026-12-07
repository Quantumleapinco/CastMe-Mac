#!/usr/bin/env bash
# CastMe-Mac build: builds upstream Moonlight Qt (arm64) and rebrands it as CastMe.
set -euo pipefail

MOONLIGHT_TAG="v6.2.0"   # pinned upstream moonlight-qt release tag
MOONLIGHT_REPO="https://github.com/moonlight-stream/moonlight-qt.git"
BUNDLE_ID="com.castme.mac"
APP_NAME="CastMe"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/.build/moonlight-qt"
BUILD="$ROOT/.build/build-release"
DIST="$ROOT/dist"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"

[ "$(uname -s)" = "Darwin" ] || { echo "macOS only" >&2; exit 1; }
[ "$(uname -m)" = "arm64" ] || echo "WARNING: not running on arm64; building arm64 anyway"

xcode-select -p >/dev/null 2>&1 || { echo "Install Xcode Command Line Tools: xcode-select --install" >&2; exit 1; }
if ! command -v brew >/dev/null 2>&1; then
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)" && break; done
fi
command -v brew >/dev/null 2>&1 || { echo "Install Homebrew from https://brew.sh" >&2; exit 1; }

brew list --formula qt >/dev/null 2>&1 || brew install qt
QT_PREFIX="$(brew --prefix qt)"
export PATH="$QT_PREFIX/bin:$QT_PREFIX/share/qt/bin:$PATH"
command -v qmake6 >/dev/null 2>&1 || command -v qmake >/dev/null 2>&1 || { echo "qmake not found in Qt" >&2; exit 1; }
QMAKE="$(command -v qmake6 || command -v qmake)"
command -v macdeployqt >/dev/null 2>&1 || { echo "macdeployqt not found" >&2; exit 1; }

mkdir -p "$ROOT/.build"
if [ ! -d "$SRC/.git" ]; then
  git clone --recursive --branch "$MOONLIGHT_TAG" "$MOONLIGHT_REPO" "$SRC"
else
  git -C "$SRC" fetch --tags --quiet
  git -C "$SRC" checkout --force "$MOONLIGHT_TAG"
fi
# Reset to a clean pinned state so patches apply idempotently.
git -C "$SRC" reset --hard --quiet "$MOONLIGHT_TAG"
git -C "$SRC" clean -fdxq -e libs/ 2>/dev/null || true
git -C "$SRC" submodule update --init --recursive

shopt -s nullglob
for p in "$ROOT"/patches/*.patch; do
  echo "Applying $(basename "$p")"
  git -C "$SRC" apply "$p"
done
shopt -u nullglob

# Prebuilt dependencies for macOS (per upstream README)
( cd "$SRC" && python3 setup-deps.py )

rm -rf "$BUILD"; mkdir -p "$BUILD"
( cd "$BUILD" && "$QMAKE" "$SRC/moonlight-qt.pro" QMAKE_APPLE_DEVICE_ARCHS="arm64" CONFIG+=release \
  && make -j"$(sysctl -n hw.ncpu)" release )

APP="$BUILD/app/Moonlight.app"
[ -d "$APP" ] || { echo "Build did not produce $APP" >&2; exit 1; }

macdeployqt "$APP" -qmldir="$SRC/app/gui" -appstore-compliant

# Rebrand (executable name stays "Moonlight"; only display name/ids change)
PLIST="$APP/Contents/Info.plist"
PB=/usr/libexec/PlistBuddy
setkey() { "$PB" -c "Set :$1 $2" "$PLIST" 2>/dev/null || "$PB" -c "Add :$1 string $2" "$PLIST"; }
setkey CFBundleDisplayName "$APP_NAME"
setkey CFBundleName "$APP_NAME"
setkey CFBundleIdentifier "$BUNDLE_ID"
setkey CFBundleShortVersionString "$VERSION"
setkey CFBundleVersion "$VERSION"

rm -rf "$DIST"; mkdir -p "$DIST"
cp -R "$APP" "$DIST/$APP_NAME.app"
# Ad-hoc sign (required for arm64 after modifying the bundle). Not notarized.
codesign --force --deep --sign - "$DIST/$APP_NAME.app"

# DMG via hdiutil (no extra deps)
STAGE="$ROOT/.build/dmg-stage"; rm -rf "$STAGE"; mkdir -p "$STAGE"
cp -R "$DIST/$APP_NAME.app" "$STAGE/"; ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "$APP_NAME" -srcfolder "$STAGE" -ov -format UDZO "$DIST/$APP_NAME-$VERSION-arm64.dmg"
( cd "$DIST" && ditto -c -k --keepParent "$APP_NAME.app" "$APP_NAME-$VERSION-arm64.zip" )

echo "Done: $DIST/$APP_NAME.app  (apply defaults: ./scripts/set-defaults.sh)"
