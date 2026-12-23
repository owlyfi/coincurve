#!/bin/bash
# Build and test the macOS arm64 wheel for CPython 3.14 from a clean checkout of one commit.
# Needs uv with a managed Python 3.14 already installed. Installs nothing system-wide.
#
# Usage: scripts/build_macos_wheel.sh <commit or tag> <output directory>
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <commit or tag> <output directory>" >&2
  exit 2
fi

export MACOSX_DEPLOYMENT_TARGET=11.0
export COINCURVE_IGNORE_SYSTEM_LIB=ON COINCURVE_SECP256K1_STATIC=ON COINCURVE_CROSS_HOST=
export UV_MANAGED_PYTHON=1 UV_PYTHON_DOWNLOADS=never UV_PYTHON=3.14

repository="$(git rev-parse --show-toplevel)"
commit="$(git rev-parse --verify "$1^{commit}")"
mkdir -p "$2"
output="$(cd "$2" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

git clone --quiet --no-checkout "$repository" "$work/source"
cd "$work/source"
git checkout --quiet --detach "$commit"
echo "Building commit $commit"

uv build --wheel --out-dir "$work/raw" .
# Fails if a bundled binary needs a newer macOS than the target or is not arm64.
uvx --from 'delocate==0.13.0' delocate-wheel --verbose --require-archs arm64 \
  --require-target-macos-version "$MACOSX_DEPLOYMENT_TARGET" --wheel-dir "$work/wheel" "$work"/raw/*.whl

wheel="$(ls "$work"/wheel/*.whl)"
case "$wheel" in
  *-cp314-cp314-macosx_11_0_arm64.whl) ;;
  *) echo "Unexpected wheel name: $wheel" >&2; exit 1 ;;
esac

unzip -q "$wheel" -d "$work/unpacked"
find "$work/unpacked" \( -name '*.so' -o -name '*.dylib' \) -print | while read -r binary; do
  echo "$(basename "$binary"): $(lipo -archs "$binary"), minimum macOS $(vtool -show-build "$binary" | awk '/minos|version/ {print $2; exit}')"
  otool -L "$binary" | tail -n +2
done

uv venv --quiet "$work/venv"
uv pip install --quiet --python "$work/venv" "$wheel" pytest 'eth-account>=0.13.7,<0.14'
"$work/venv/bin/python" -m pytest tests
"$work/venv/bin/python" scripts/check_eth_keys.py

cp "$wheel" "$output/"
(cd "$output" && shasum -a 256 "$(basename "$wheel")")
