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
step build     python3 unixnu build all -j 8 --os macos-27 --init-data
step bootimg   python3 unixnu bootimg --os macos-27

echo "===== outputs under $W"
ls -la "$W/boot" "$W/payload" "$W/kernel" "$W/runtime" 2>&1 || true
