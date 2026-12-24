#!/usr/bin/env bash
# Build script for Sunelan Q968 (YQ5) 5.15 kernel.
# Usage: tools/build_q968.sh [--defconfig] [MAKE_TARGET ...]
# Default targets: Image modules sprd/ums9620-q968.dtb sprd/ums9620-q968-overlay.dtbo
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${OUT:-$ROOT/out_sprd}"

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  printf 'Usage: %s [--defconfig] [MAKE_TARGET ...]\n' "${0##*/}"
  printf 'Default targets: Image modules sprd/ums9620-q968.dtb sprd/ums9620-q968-overlay.dtbo\n'
  exit 0
fi

configure=false
if [[ "${1:-}" == "--defconfig" ]]; then
  configure=true
  shift
fi
if (($# == 0)); then
  set -- Image modules sprd/ums9620-q968.dtb sprd/ums9620-q968-overlay.dtbo
  if [[ ! -f "$OUT/.config" ]]; then
    configure=true
  fi
fi

export ARCH=arm64
export LLVM=1
export LLVM_IAS=1
export BSP_BUILD_DT_OVERLAY=y
export BSP_BUILD_ANDROID_OS=y
export BSP_BUILD_FAMILY=qogirn6pro
export CONFIG_DTB_ORIGINAL=y
export DTC_INCLUDE="-I $ROOT/include"

# Keep warnings from clang18/newer than the 5.15 reference toolchain from
# being promoted to errors, matching TCL OT5 build flags.
kcflags="-Wno-error -Wno-strict-prototypes -Wno-implicit-int -Wno-frame-larger-than"
kcflags+=" -Wno-deprecated-declarations -Wno-constant-conversion -Wno-unused-function"
kcflags+=" -Wno-gnu-variable-sized-type-not-at-end"
make_args=(
  -C "$ROOT" O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1 HOSTCC=gcc
  KCFLAGS="$kcflags" DTC_INCLUDE="$DTC_INCLUDE"
  DTC_FLAGS_ums9620-q968=-@
)

mkdir -p -- "$OUT"
if [[ "$configure" == true ]]; then
  make "${make_args[@]}" q968_defconfig
fi
make "${make_args[@]}" -j"$(nproc)" "$@"

echo "== Q968 build summary =="
ls -lh "$OUT/arch/arm64/boot/Image" 2>/dev/null || true
ls -lh "$OUT/arch/arm64/boot/dts/sprd/ums9620-q968.dtb" \
       "$OUT/arch/arm64/boot/dts/sprd/ums9620-q968-overlay.dtbo" 2>/dev/null || true
echo "modules: $(find "$OUT" -name '*.ko' 2>/dev/null | wc -l) .ko files"
