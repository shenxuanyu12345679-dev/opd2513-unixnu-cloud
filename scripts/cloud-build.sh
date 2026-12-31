#!/usr/bin/env bash
# iceland macOS 27.3 pipeline on a macOS runner (mirrors the WSL commands that passed).
# kernel + package + firmware + payload(--init-data) run as one invocation so the new
# Data-seed volume UUID is bound into .config before XNU is compiled.
set -euo pipefail
WS=$(pwd)
C="$WS/checkouts"
W="$C/UniXNU/out/iceland/macos-27.3-26C5035r/iceland_macos"
export PATH="/opt/homebrew/opt/bison/bin:/opt/homebrew/opt/llvm@22/bin:/opt/homebrew/opt/lld@22/bin:$HOME/.cargo/bin:$PATH"
mkdir -p "$WS/logs"

step() {
  local name="$1"; shift
  echo "===== [$name] $(date -u +%H:%M:%S) $*"
  if ! ( cd "$C/UniXNU" && "$@" ) 2>&1 | tee "$WS/logs/$name.log"; then
    echo "FAILED step: $name"
    exit 1
  fi
  echo "===== [$name] done $(date -u +%H:%M:%S)"
}

step defconfig python3 unixnu defconfig iceland_macos_defconfig -D ../UniXNU-iceland --os macos-27
step fetch     python3 unixnu fetch --os macos-27
# build-native-metal-plugin.py reads the kernel GPU ABI / GOP wire headers from the build tree,
# and build-iceland-adreno840.py compiles its A8XX driver from tree/drivers/Adreno740. Adreno740 is
# not a selected kernel component (iceland uses its own driver archive), so stage the full
# submodule directory into the tree now: tree.assemble only clears symlinks, so this real
# directory survives (a header-only directory would shadow the fallback to checkouts/UniXNU).
rm -rf "$W/tree/drivers/Adreno740"
mkdir -p "$W/tree/drivers/Adreno740"
cp -R "$C/UniXNU/drivers/Adreno740/." "$W/tree/drivers/Adreno740/"
rm -rf "$W/tree/drivers/Adreno740/.git"
step build     python3 unixnu build all -j 8 --os macos-27 --init-data
step bootimg   python3 unixnu bootimg --os macos-27
# Same kernel/seed run: boot.img is the ordinary boot (no data-reset, resumes the Data overlay).
# A fresh build gets a new Data seed (new APFS volume UUID/hash), so the FIRST boot of this
# image must be boot-install.img (data-reset=1 initialises the overlay once); afterwards boot.img.
step payload-install python3 unixnu payload --os macos-27 --kernel-arg data-reset=1
step bootimg-install python3 unixnu bootimg --os macos-27 -o "$W/boot/boot-install.img"
# Restore the ordinary payload so payload.img/unixnu.toml match boot.img.
step payload-final python3 unixnu payload --os macos-27

echo "===== outputs under $W"
ls -la "$W/boot" "$W/payload" "$W/kernel" "$W/runtime" 2>&1 || true
