#!/usr/bin/env bash
# Builds every tweak whose control version isn't published yet, then
# regenerates the Sileo/Zebra package index in the gh-pages checkout.
#   usage: publish.sh <gh-pages checkout dir>
set -euo pipefail

SITE="$(realpath "$1")"
ROOT="$(pwd)"
mkdir -p "$SITE/debs"
touch "$SITE/.nojekyll"   # serve files as-is, no Jekyll processing

# Every top-level folder with a Theos control file is a tweak.
for control in */control; do
    dir="$(dirname "$control")"
    pkg="$(sed -n 's/^Package: *//p' "$control")"
    ver="$(sed -n 's/^Version: *//p' "$control")"

    if compgen -G "$SITE/debs/${pkg}_${ver}_*.deb" > /dev/null; then
        echo "::notice::$dir $ver already published, skipping"
        continue
    fi

    echo "::group::Building $dir $ver"
    rm -rf "$dir/packages"
    make -C "$dir" clean package FINALPACKAGE=1
    cp "$dir"/packages/*.deb "$SITE/debs/"
    echo "::endgroup::"
done

# Package index + Release file (apt-ftparchive adds the checksums Sileo checks).
cd "$SITE"
dpkg-scanpackages -m debs /dev/null > Packages
gzip -9kf Packages
bzip2 -9kf Packages
rm -f Release   # so the old one isn't hashed into the new one
apt-ftparchive \
    -o APT::FTPArchive::Release::Origin="TheTimeVortex" \
    -o APT::FTPArchive::Release::Label="TheTimeVortex iOS Tweaks" \
    -o APT::FTPArchive::Release::Suite="stable" \
    -o APT::FTPArchive::Release::Version="1.0" \
    -o APT::FTPArchive::Release::Codename="ios" \
    -o APT::FTPArchive::Release::Architectures="iphoneos-arm64" \
    -o APT::FTPArchive::Release::Components="main" \
    -o APT::FTPArchive::Release::Description="Rootless tweaks by TheDoctorTTV" \
    release . > Release.tmp
mv Release.tmp Release
cd "$ROOT"
