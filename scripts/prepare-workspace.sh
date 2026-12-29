#!/usr/bin/env bash
# Lay out the iceland build workspace on the runner, mirroring the local WSL layout:
#   checkouts/{UniXNU, UniXNU-iceland, UniXNU-sm8850-common, uefi-iceland} + inputs/
set -euo pipefail
WS=$(pwd)
C="$WS/checkouts"
CL="$WS/cloud"

git -C "$C/UniXNU" apply --whitespace=nowarn "$CL/overlays/unixnu-local.patch"
echo "unixnu-local.patch applied"

git -C "$C/uefi-iceland" apply --whitespace=nowarn "$CL/overlays/uefi-local.patch"
cp -r "$CL/overlays/uefi-extra-OpdWdtProbe" "$C/uefi-iceland/Platforms/OnePlus/icelandPkg/Drivers/OpdWdtProbe"
echo "uefi-local.patch + OpdWdtProbe applied"

clone_pin() {
  rm -rf "$1"
  git init -q "$1"
  git -C "$1" remote add origin "$2"
  git -C "$1" fetch -q --depth 1 origin "$3"
  git -C "$1" checkout -q FETCH_HEAD
}
clone_pin "$C/uefi-iceland/Common/Mu" https://github.com/microsoft/mu_plus.git b85fb3793c7a7b1991ceff8257912825025866a9
clone_pin "$C/uefi-iceland/Common/Mu_OEM_Sample" https://github.com/microsoft/mu_oem_sample.git 8de23f4ae04866a0f4aa8d009f90d232c9bf42b6
clone_pin "$C/uefi-iceland/Silicium-ACPI" https://github.com/Project-Silicium/Silicium-ACPI.git f9c8aff4433da4b5b04ef44d1fa2874b1f7181bd
clone_pin "$C/uefi-iceland/Silicon/Silicium/OpensslPkg/Library/OpensslLib/openssl" https://github.com/openssl/openssl.git 67b5686b4419b4cb8caa502711c41815f5279751
echo "uefi submodules cloned at pinned commits"

cp -r "$CL/device" "$C/UniXNU-iceland"
cp -r "$CL/soc-sm8850" "$C/UniXNU-sm8850-common"
# UniXNU-sheng (SM8550) snapshot: package/ headers+sources and small driver trees used by
# device/package/* builders (Ath12kWifi firmware is stripped, only include/ is needed)
mkdir -p "$C/UniXNU-sheng"
tar -xzf "$CL/overlays/unixnu-sheng.tar.gz" -C "$C/UniXNU-sheng"
echo "UniXNU-sheng snapshot extracted"
cp "$CL/unixnu.local.toml" "$C/UniXNU/unixnu.local.toml"
cp -r "$CL/inputs" "$WS/inputs"
# Prebuilt Ath12kWifi arm64e objects (wifi/build_wifi.py requires them at out/iceland/ath12k-wifi-macos27)
mkdir -p "$C/UniXNU/out/iceland"
tar -xzf "$CL/overlays/ath12k-wifi-macos27.tar.gz" -C "$C/UniXNU/out/iceland"
echo "ath12k-wifi-macos27 objects extracted"
ls "$C" "$WS/inputs"
