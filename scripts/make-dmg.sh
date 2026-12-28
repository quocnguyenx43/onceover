#!/bin/sh
# Builds dist/Onceover-<version>.dmg from dist/Onceover.app.
set -eu
cd "$(dirname "$0")/.."
version="${1:-$(cat VERSION)}"
stage="$(mktemp -d)"
cp -R dist/Onceover.app "$stage/"
ln -s /Applications "$stage/Applications"
rm -f "dist/Onceover-$version.dmg"
hdiutil create -quiet -volname "Onceover $version" -srcfolder "$stage" -format UDZO "dist/Onceover-$version.dmg"
shasum -a 256 "dist/Onceover-$version.dmg"
