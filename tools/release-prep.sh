#!/usr/bin/env bash
#
# Builds libdictate_bergamot.so, the arm64 JNI bridge from Mozilla's Bergamot engine, for the
# release APK built in CI (issue #424). The engine sources are fetched into the ignored
# tools/bergamot/build/ directory by the project's own build script; this wrapper only adds the
# one thing a release build needs that the script does not do by default: a mirror copy of the .so
# in app/src/main/jniLibs/x86_64/.
#
# Why the x86_64 copy exists: app/build.gradle.kts ships the x86_64 ABI (for the emulator) and the
# vendored sherpa-onnx libs exist for it, but Marian's x86 path does not compile against the NDK
# (faiss finds no SSE headers). The verification task therefore requires the file, and BergamotNative
# reports the phone as unsupported for translation when the library is absent. Running this script and
# adb is only safe as long as it does not. This release APK is not a Play upload.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$HERE/.." && pwd)"
ARM64="$REPO_ROOT/app/src/main/jniLibs/arm64-v8a/libdictate_bergamot.so"
X86_64_DIR="$REPO_ROOT/app/src/main/jniLibs/x86_64"

"$HERE/bergamot/build-android.sh" arm64-v8a

if [ ! -f "$ARM64" ]; then
  echo "build-android.sh finished but $ARM64 is missing" >&2
  exit 1
fi

mkdir -p "$X86_64_DIR"
cp "$ARM64" "$X86_64_DIR/libdictate_bergamot.so"
ls -lh "$ARM64" "$X86_64_DIR/libdictate_bergamot.so"
