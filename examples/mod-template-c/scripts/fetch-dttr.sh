#!/usr/bin/env bash
# Downloads the DttR modding build and SDK for dttr-version.txt.

set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

version=$(tr -d '\r\n' < dttr-version.txt)

if [[ "$version" == "@DTTR_RELEASE_TAG@" ]]; then
  echo "Use the template from a DttR release or set a release tag in dttr-version.txt." >&2
  exit 1
fi

rm -rf .dttr-download
mkdir .dttr-download

curl --fail -L -o .dttr-download/dttr.zip \
  "https://gitlab.com/dogstuff/detours-to-the-rescue/-/releases/$version/downloads/dttr-modding-release.zip"

unzip -q .dttr-download/dttr.zip -d .dttr-download

dist=.dttr-download/release-modding
if [[ ! -d "$dist" ]]; then
  dist=.dttr-download/Release-modding
fi

if [[ ! -f "$dist/sdk/include/dttr_sdk.h" ]]; then
  echo "The downloaded archive does not contain the DttR SDK." >&2
  exit 1
fi

rm -rf .dttr
mv "$dist" .dttr
rm -rf .dttr-download
