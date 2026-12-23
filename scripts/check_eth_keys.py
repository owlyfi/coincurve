"""Check that eth-keys uses the installed coincurve and signs exactly like its pure Python backend."""

from __future__ import annotations

import hashlib
import platform
import sys
from importlib.metadata import version

from eth_account import Account
from eth_keys import keys
from eth_keys.backends import CoinCurveECCBackend, NativeECCBackend

import coincurve

EXPECTED_VERSION = "22.0.0+owly.1"
SIGNATURES = 200


def check(condition: bool, message: str) -> None:  # noqa: FBT001
    if not condition:
        sys.exit(f"FAILED: {message}")


def main() -> None:
    backend = type(keys.backend).__name__
    print(f"python {sys.version.split()[0]} on {platform.system()} {platform.machine()}")
    print(f"coincurve {version('coincurve')} from {coincurve.__file__}")
    print(f"eth-account {version('eth-account')}, eth-keys {version('eth-keys')}, backend {backend}")
    check(version("coincurve") == EXPECTED_VERSION, "unexpected coincurve version")
    check(backend == "CoinCurveECCBackend", "eth-keys did not pick coincurve")

    fast, native = CoinCurveECCBackend(), NativeECCBackend()
    for index in range(SIGNATURES):
        # Throwaway keys derived from public constants. Never use them for anything real.
        secret = hashlib.sha256(b"coincurve throwaway test key %d" % index).digest()
        digest = hashlib.sha256(b"message %d" % index).digest()
        key = keys.PrivateKey(secret)
        signature = fast.ecdsa_sign(digest, key)
        expected = native.ecdsa_sign(digest, key)
        check(signature.to_bytes() == expected.to_bytes(), f"signature {index} differs")
        check(native.ecdsa_recover(digest, signature) == key.public_key, f"recovery {index} failed")
        account_signature = Account.unsafe_sign_hash(digest, secret).signature
        check(account_signature[:64] == expected.to_bytes()[:64], f"eth-account signature {index} differs")
        if index == 0:
            print(f"coincurve signature: {signature.to_bytes().hex()}")
            print(f"native signature:    {expected.to_bytes().hex()}")
    print(f"OK: {SIGNATURES} signatures identical")


if __name__ == "__main__":
    main()
