#!/usr/bin/env python3
"""Validate ELYNDRA's PixelLab PNG handoff manifest using only Python stdlib."""

from __future__ import annotations

import argparse
import json
import struct
import sys
from pathlib import Path, PurePosixPath
from typing import Any

PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"
VALID_STATUSES = {"planned", "received", "approved"}
VALID_KINDS = {"sprite", "animation", "tileset", "vfx"}


def read_png_header(path: Path) -> dict[str, int]:
    """Read PNG IHDR metadata without requiring Pillow or decoding pixel data."""
    with path.open("rb") as stream:
        header = stream.read(33)
    if len(header) < 33 or header[:8] != PNG_SIGNATURE:
        raise ValueError("not a valid PNG header")
    chunk_length = struct.unpack(">I", header[8:12])[0]
    if chunk_length != 13 or header[12:16] != b"IHDR":
        raise ValueError("PNG does not begin with a valid IHDR chunk")
    width, height = struct.unpack(">II", header[16:24])
    bit_depth, color_type = header[24], header[25]
    if width < 1 or height < 1:
        raise ValueError("PNG dimensions must be positive")
    return {
        "width": width,
        "height": height,
        "bit_depth": bit_depth,
        "color_type": color_type,
    }


def _positive_int(value: Any) -> bool:
    return isinstance(value, int) and not isinstance(value, bool) and value > 0


def validate_manifest(root: Path, manifest: dict[str, Any]) -> list[str]:
    errors: list[str] = []
    if manifest.get("schema_version") != 1:
        errors.append("manifest: schema_version must be 1")
    assets = manifest.get("assets")
    if not isinstance(assets, list):
        return errors + ["manifest: assets must be an array"]

    seen_ids: set[str] = set()
    seen_paths: set[str] = set()
    for index, asset in enumerate(assets):
        label = f"assets[{index}]"
        if not isinstance(asset, dict):
            errors.append(f"{label}: entry must be an object")
            continue

        asset_id = asset.get("id")
        if not isinstance(asset_id, str) or not asset_id.strip():
            errors.append(f"{label}: id must be a non-empty string")
            asset_id = label
        elif asset_id in seen_ids:
            errors.append(f"{label} ({asset_id}): duplicate id")
        seen_ids.add(asset_id)

        rel_path = asset.get("path")
        if not isinstance(rel_path, str) or not rel_path.strip():
            errors.append(f"{asset_id}: path must be a non-empty relative path")
            continue
        pure_path = PurePosixPath(rel_path)
        if pure_path.is_absolute() or ".." in pure_path.parts or "\\" in rel_path:
            errors.append(f"{asset_id}: unsafe path '{rel_path}'")
            continue
        if rel_path in seen_paths:
            errors.append(f"{asset_id}: duplicate path '{rel_path}'")
        seen_paths.add(rel_path)

        kind = asset.get("kind")
        if kind not in VALID_KINDS:
            errors.append(f"{asset_id}: kind must be one of {sorted(VALID_KINDS)}")
        status = asset.get("status")
        if status not in VALID_STATUSES:
            errors.append(f"{asset_id}: status must be one of {sorted(VALID_STATUSES)}")

        width, height = asset.get("width"), asset.get("height")
        if not _positive_int(width) or not _positive_int(height):
            errors.append(f"{asset_id}: width and height must be positive integers")
            continue

        if kind == "tileset":
            grid = asset.get("grid_size")
            if not _positive_int(grid):
                errors.append(f"{asset_id}: tileset requires positive grid_size")
            elif width % grid or height % grid:
                errors.append(f"{asset_id}: {width}x{height} is not divisible by {grid}px grid")

        if kind == "animation":
            frame_size = asset.get("frame_size")
            frame_count = asset.get("frame_count")
            fps = asset.get("fps")
            if (not isinstance(frame_size, list) or len(frame_size) != 2
                    or not all(_positive_int(v) for v in frame_size)):
                errors.append(f"{asset_id}: animation requires frame_size [width, height]")
            elif not _positive_int(frame_count) or not _positive_int(fps):
                errors.append(f"{asset_id}: animation requires positive frame_count and fps")
            else:
                if fps > 30:
                    errors.append(f"{asset_id}: fps above 30 is not allowed for this pixel-art pipeline")
                if width != frame_size[0] * frame_count or height != frame_size[1]:
                    errors.append(
                        f"{asset_id}: horizontal strip must be "
                        f"{frame_size[0] * frame_count}x{frame_size[1]}, got {width}x{height}"
                    )
            if not isinstance(asset.get("character_id"), str) or not asset.get("character_id", "").strip():
                errors.append(f"{asset_id}: animation requires a non-empty character_id")
            if not isinstance(asset.get("animation"), str) or not asset.get("animation", "").strip():
                errors.append(f"{asset_id}: animation requires a non-empty animation name")
            if not isinstance(asset.get("loop"), bool):
                errors.append(f"{asset_id}: animation requires a boolean loop flag")

        if status == "planned":
            continue

        file_path = root / Path(*pure_path.parts)
        if not file_path.is_file():
            errors.append(f"{asset_id}: status is '{status}' but file is missing: {rel_path}")
            continue
        if file_path.suffix.lower() != ".png":
            errors.append(f"{asset_id}: imported asset must be a .png file")
            continue
        try:
            png = read_png_header(file_path)
        except (OSError, ValueError) as exc:
            errors.append(f"{asset_id}: {exc}")
            continue
        if png["width"] != width or png["height"] != height:
            errors.append(
                f"{asset_id}: expected {width}x{height}, got "
                f"{png['width']}x{png['height']}"
            )
        if png["bit_depth"] != 8:
            errors.append(f"{asset_id}: expected 8-bit PNG, got {png['bit_depth']}-bit")
        if asset.get("alpha_required", False) and png["color_type"] != 6:
            errors.append(
                f"{asset_id}: expected RGBA PNG (color type 6), got "
                f"color type {png['color_type']}"
            )

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--manifest",
        default="data/art/chapter_01_asset_manifest.json",
        help="manifest path relative to --root",
    )
    parser.add_argument("--root", default=".", help="project root")
    args = parser.parse_args()

    root = Path(args.root).resolve()
    manifest_path = (root / args.manifest).resolve()
    try:
        manifest_path.relative_to(root)
    except ValueError:
        print("ERROR: manifest path must stay inside project root", file=sys.stderr)
        return 2
    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        print(f"ERROR: cannot read manifest: {exc}", file=sys.stderr)
        return 2

    errors = validate_manifest(root, manifest)
    if errors:
        for error in errors:
            print(f"ERROR: {error}")
        print(f"Pixel asset validation failed with {len(errors)} error(s).")
        return 1

    total = len(manifest.get("assets", []))
    imported = sum(1 for item in manifest["assets"] if item["status"] in {"received", "approved"})
    print(f"Pixel asset manifest valid: {total} entries, {imported} imported, "
          f"{total - imported} planned.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
