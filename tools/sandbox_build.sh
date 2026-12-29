#!/usr/bin/env bash
# Build targets in a bubblewrap sandbox: no network, home hidden, and only
# .lake writable (dependencies stay read-only). Run `lake exe cache get` first.
# Usage: tools/sandbox_build.sh TARGET...      LEAN_NUM_THREADS defaults to 3.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
version=$(sed 's/.*:v//' "$repo/lean-toolchain")
toolchain="${ELAN_HOME:-$HOME/.elan}/toolchains/leanprover--lean4---v$version"
exec bwrap --unshare-all --die-with-parent --new-session --clearenv \
  --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib \
  --symlink usr/lib64 /lib64 --dev /dev --proc /proc --tmpfs /tmp \
  --ro-bind "$toolchain" /toolchain \
  --ro-bind "$repo" /work --bind "$repo/.lake" /work/.lake \
  --ro-bind "$repo/.lake/packages" /work/.lake/packages \
  --setenv PATH /toolchain/bin:/usr/bin --setenv HOME /tmp \
  --setenv LEAN_NUM_THREADS "${LEAN_NUM_THREADS:-3}" \
  --setenv GIT_CONFIG_COUNT 1 --setenv GIT_CONFIG_KEY_0 safe.directory \
  --setenv GIT_CONFIG_VALUE_0 '*' \
  --chdir /work lake build "$@"
