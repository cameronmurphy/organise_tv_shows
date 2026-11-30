#!/usr/bin/env bash
# Builds dist/organise_tv_shows, a one-file PyInstaller binary, in a throwaway venv.
#
# SIGN_ID picks the codesigning identity. The default "-" signs ad hoc, which is enough to
# run locally. A Developer ID identity also turns on the hardened runtime, which
# notarisation needs, and gives the binary a stable identity: macOS privacy grants (the
# Downloads folder, removable volumes) then survive updates instead of being tied to one build.
set -euo pipefail
cd "$(dirname "$0")/.."

SIGN_ID="${SIGN_ID:--}"
IDENTIFIER="com.camurphy.organise_tv_shows"

python -m venv --clear build/venv
# shellcheck disable=SC1091
. build/venv/bin/activate
python -m pip install -q -U pip pyinstaller
python -m pip install -q .

args=(--name organise_tv_shows --onefile --clean --noconfirm --specpath build)
if [ "$SIGN_ID" != "-" ]; then
    # PyInstaller signs everything it bundles (the Python runtime and extension modules it
    # unpacks at launch) with this identity and the hardened runtime.
    args+=(--codesign-identity "$SIGN_ID")
fi
pyinstaller "${args[@]}" organise_tv_shows/__main__.py

# Re-sign the executable itself under a fixed identifier; PyInstaller would name it after the file.
if [ "$SIGN_ID" = "-" ]; then
    codesign --force --sign - --identifier "$IDENTIFIER" dist/organise_tv_shows
else
    codesign --force --sign "$SIGN_ID" --identifier "$IDENTIFIER" --options runtime --timestamp dist/organise_tv_shows
fi
codesign --verify --strict dist/organise_tv_shows
echo "built dist/organise_tv_shows ($(lipo -archs dist/organise_tv_shows), $(python -c 'import organise_tv_shows; print(organise_tv_shows.__version__)'))"
