#!/usr/bin/env python3
"""Fetch a small CC0 Poly Haven glTF model bundle and verify every file."""
import hashlib
import json
import pathlib
import sys
import urllib.request
from urllib.parse import urlparse

ASSET_ID = "mountainside"
API_URL = f"https://api.polyhaven.com/files/{ASSET_ID}"
USER_AGENT = "EMPIRES-ECHOES-OF-HISTORY/1.0 (Godot Android asset pipeline)"


def download(url: str, destination: pathlib.Path, expected_md5: str | None = None) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    digest = hashlib.md5()
    with urllib.request.urlopen(request, timeout=90) as response, destination.open("wb") as output:
        while True:
            chunk = response.read(1024 * 1024)
            if not chunk:
                break
            output.write(chunk)
            digest.update(chunk)
    if expected_md5 and digest.hexdigest().lower() != expected_md5.lower():
        destination.unlink(missing_ok=True)
        raise RuntimeError(f"MD5 mismatch for {destination.name}")


def main() -> None:
    output_dir = pathlib.Path("build/raigad_asset_source")
    output_dir.mkdir(parents=True, exist_ok=True)
    request = urllib.request.Request(API_URL, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=45) as response:
        files = json.load(response)

    model_file = files["gltf"]["1k"]["gltf"]
    model_name = pathlib.Path(urlparse(model_file["url"]).path).name
    model_path = output_dir / model_name
    download(model_file["url"], model_path, model_file.get("md5"))

    included = model_file.get("include", {})
    for relative_path, file_info in included.items():
        safe_relative = pathlib.PurePosixPath(relative_path)
        if safe_relative.is_absolute() or ".." in safe_relative.parts:
            raise RuntimeError(f"Unsafe asset path from API: {relative_path}")
        download(file_info["url"], output_dir.joinpath(*safe_relative.parts), file_info.get("md5"))

    manifest = {
        "asset_id": ASSET_ID,
        "source": "https://polyhaven.com/a/mountainside",
        "license": "CC0 1.0",
        "resolution": "1K",
        "source_model": model_name,
        "included_files": sorted(included.keys()),
    }
    (output_dir / "source_manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print(f"POLYHAVEN_ASSET_FETCHED: {model_name}; included={len(included)}; resolution=1K")


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"POLYHAVEN_ASSET_FETCH_FAILED: {exc}", file=sys.stderr)
        raise
