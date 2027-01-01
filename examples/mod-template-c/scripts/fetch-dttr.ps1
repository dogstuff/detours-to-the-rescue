# Downloads the DttR modding build and SDK for dttr-version.txt.

$ErrorActionPreference = "Stop"

Set-Location (Join-Path $PSScriptRoot "..")
$version = (Get-Content dttr-version.txt -Raw).Trim()

if ($version -eq "@DTTR_RELEASE_TAG@") {
    throw "Use the template from a DttR release or set a release tag in dttr-version.txt."
}

Remove-Item -Recurse -Force .dttr-download -ErrorAction SilentlyContinue

New-Item -ItemType Directory .dttr-download | Out-Null

Invoke-WebRequest `
    -Uri "https://gitlab.com/dogstuff/detours-to-the-rescue/-/releases/$version/downloads/dttr-modding-release.zip" `
    -OutFile .dttr-download/dttr.zip

Expand-Archive -Path .dttr-download/dttr.zip -DestinationPath .dttr-download

$dist = ".dttr-download/release-modding"
if (-not (Test-Path $dist)) {
    $dist = ".dttr-download/Release-modding"
}

if (-not (Test-Path "$dist/sdk/include/dttr_sdk.h")) {
    throw "The downloaded archive does not contain the DttR SDK."
}

Remove-Item -Recurse -Force .dttr -ErrorAction SilentlyContinue
Move-Item $dist .dttr
Remove-Item -Recurse -Force .dttr-download
