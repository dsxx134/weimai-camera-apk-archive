from __future__ import annotations

import hashlib
import json
from pathlib import Path


ROOT = Path(__file__).resolve().parent
MANIFEST = ROOT / "MANIFEST.json"
BLOCK_SIZE = 1024 * 1024


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as file:
        for chunk in iter(lambda: file.read(BLOCK_SIZE), b""):
            digest.update(chunk)
    return digest.hexdigest()


def main() -> None:
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    output_path = ROOT / manifest["rebuild_filename"]

    if output_path.exists():
        output_path.unlink()

    with output_path.open("wb") as output:
        for part in manifest["parts"]:
            part_path = ROOT / part["path"]
            if not part_path.is_file():
                raise SystemExit(f"Missing part: {part_path}")

            actual_size = part_path.stat().st_size
            if actual_size != part["size"]:
                raise SystemExit(
                    f"Size mismatch for {part['path']}: "
                    f"expected {part['size']}, got {actual_size}"
                )

            actual_hash = sha256_file(part_path)
            if actual_hash != part["sha256"]:
                raise SystemExit(
                    f"SHA256 mismatch for {part['path']}: "
                    f"expected {part['sha256']}, got {actual_hash}"
                )

            with part_path.open("rb") as source:
                for chunk in iter(lambda: source.read(BLOCK_SIZE), b""):
                    output.write(chunk)

    rebuilt_hash = sha256_file(output_path)
    if rebuilt_hash != manifest["original_sha256"]:
        raise SystemExit(
            f"Rebuilt SHA256 mismatch: expected {manifest['original_sha256']}, "
            f"got {rebuilt_hash}"
        )

    print(f"Rebuilt: {output_path}")
    print(f"SHA256 : {rebuilt_hash}")
    print("Checksum OK")


if __name__ == "__main__":
    main()
