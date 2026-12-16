#!/usr/bin/env python3
"""Fetch the CC0 rigged human base model used for the first realistic-character integration pass."""
import hashlib
import json
import pathlib
import urllib.request

SOURCE_URL = "https://grab3d.com/dl/man-base-character-rigged/man-base-character-rigged.glb"
SOURCE_PAGE = "https://grab3d.com/models/characters/man-base-character/"
LICENSE = "CC0 1.0"
USER_AGENT = "EMPIRES-ECHOES-OF-HISTORY/1.0 (mobile character asset intake)"


def main() -> None:
    output = pathlib.Path("build/character_asset_source/man-base-character-rigged.glb")
    output.parent.mkdir(parents=True, exist_ok=True)
    request = urllib.request.Request(SOURCE_URL, headers={"User-Agent": USER_AGENT})
    digest = hashlib.sha256()
    total = 0
    with urllib.request.urlopen(request, timeout=120) as response, output.open("wb") as target:
        if response.status != 200:
            raise RuntimeError(f"Character download returned HTTP {response.status}")
        while True:
            chunk = response.read(1024 * 1024)
            if not chunk:
                break
            target.write(chunk)
            digest.update(chunk)
            total += len(chunk)
    if total < 100_000:
        output.unlink(missing_ok=True)
        raise RuntimeError(f"Character GLB is unexpectedly small: {total} bytes")
    with output.open("rb") as source:
        if source.read(4) != b"glTF":
            output.unlink(missing_ok=True)
            raise RuntimeError("Downloaded character is not a binary glTF/GLB file")
    manifest = {
        "asset": "Man Base Mesh — rigged Walk/Run variant",
        "source_page": SOURCE_PAGE,
        "download_url": SOURCE_URL,
        "license": LICENSE,
        "source_triangles_page_claim": 262348,
        "source_textures_page_claim": "4K PBR",
        "source_animations_page_claim": ["Walk", "Run"],
        "sha256": digest.hexdigest(),
        "source_bytes": total,
        "note": "Neutral modern base clothing; not historically accurate Maratha costume. Recolour and costume work remain required."
    }
    (output.parent / "source_manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print("HUMAN_ASSET_FETCHED: " + json.dumps(manifest, sort_keys=True))


if __name__ == "__main__":
    main()
