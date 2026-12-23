**Unofficial build by owlyfi.** This is not a release of the coincurve project and it is not on PyPI. Please do not report problems with it upstream.

Built from upstream commit [`2d11b116`](https://github.com/ofek/coincurve/commit/2d11b1160c75ae8fd94fe8fe3f226aec176bf9bf) of [ofek/coincurve](https://github.com/ofek/coincurve), the unreleased version 22.0.0, because PyPI has no coincurve wheel for CPython 3.14.

**To be replaced by the official coincurve 22.0.0 once that exists.**

### Changes from upstream

- The version is `22.0.0+owly.1`. No other library code is changed.
- Wheels are built only for CPython 3.14 (not free-threaded): Linux x86_64 and aarch64 (manylinux), and macOS arm64. The sdist is included.
- The upstream workflows that build, test and publish were replaced by one that publishes to this GitHub Release only. Nothing is published to PyPI.
- `scripts/check_dist.py` expects this smaller set of files and also checks the license files. `scripts/check_eth_keys.py` and `scripts/build_macos_wheel.sh` are new.

### How the files were built

- The Linux wheels and the sdist were built and tested by GitHub Actions from the tagged commit.
- The macOS arm64 wheel was **built locally**, not by CI, on an owlyfi Mac from a clean checkout of the same tagged commit with `scripts/build_macos_wheel.sh`. It was added to the release after the CI run.

The upstream test suite passed against each wheel and against the sdist build.

### Files

`SHA256SUMS` lists the SHA-256 of every wheel and the sdist. In download URLs, write the `+` in the tag and in the file names as `%2B`.

coincurve is licensed under MIT or Apache-2.0. The license files, `NOTICE` and the license of the bundled cffi backend are inside each artifact.
