import sys
import struct
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))

from validate_pixel_assets import PNG_SIGNATURE, read_png_header, validate_manifest


def write_test_png(path: Path, width: int, height: int, color_type: int = 6) -> None:
    ihdr = struct.pack(">IIBBBBB", width, height, 8, color_type, 0, 0, 0)
    chunk_data = b"IHDR" + ihdr
    import zlib
    chunk = struct.pack(">I", len(ihdr)) + chunk_data + struct.pack(">I", zlib.crc32(chunk_data) & 0xFFFFFFFF)
    path.write_bytes(PNG_SIGNATURE + chunk)


class PixelAssetValidationTests(unittest.TestCase):
    def test_reads_rgba_png_header(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "sample.png"
            write_test_png(path, 64, 64)
            self.assertEqual(
                read_png_header(path),
                {"width": 64, "height": 64, "bit_depth": 8, "color_type": 6},
            )

    def test_planned_assets_do_not_require_files(self):
        manifest = {
            "schema_version": 1,
            "assets": [{
                "id": "PROP_TEST",
                "path": "assets/PROP_TEST.png",
                "kind": "sprite",
                "status": "planned",
                "width": 64,
                "height": 64,
                "alpha_required": True,
            }],
        }
        with tempfile.TemporaryDirectory() as tmp:
            self.assertEqual(validate_manifest(Path(tmp), manifest), [])

    def test_received_asset_requires_exact_dimensions_and_rgba(self):
        manifest = {
            "schema_version": 1,
            "assets": [{
                "id": "NPC_TEST",
                "path": "assets/NPC_TEST.png",
                "kind": "sprite",
                "status": "received",
                "width": 64,
                "height": 64,
                "alpha_required": True,
            }],
        }
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "assets").mkdir()
            write_test_png(root / "assets/NPC_TEST.png", 32, 64, color_type=2)
            errors = validate_manifest(root, manifest)
            self.assertTrue(any("expected 64x64, got 32x64" in item for item in errors))
            self.assertTrue(any("expected RGBA PNG" in item for item in errors))

    def test_animation_strip_must_match_frame_layout(self):
        manifest = {
            "schema_version": 1,
            "assets": [{
                "id": "IDLE_TEST",
                "path": "assets/IDLE_TEST.png",
                "kind": "animation",
                "status": "planned",
                "width": 192,
                "height": 64,
                "alpha_required": True,
                "frame_size": [64, 64],
                "frame_count": 4,
                "fps": 6,
            }],
        }
        with tempfile.TemporaryDirectory() as tmp:
            errors = validate_manifest(Path(tmp), manifest)
            self.assertTrue(any("horizontal strip must be 256x64" in item for item in errors))

    def test_animation_requires_identity_loop_and_reasonable_fps(self):
        manifest = {
            "schema_version": 1,
            "assets": [{
                "id": "ANIM_TEST",
                "path": "assets/ANIM_TEST.png",
                "kind": "animation",
                "status": "planned",
                "width": 256,
                "height": 64,
                "alpha_required": True,
                "frame_size": [64, 64],
                "frame_count": 4,
                "fps": 60,
                "character_id": "",
                "animation": "",
                "loop": "sometimes",
            }],
        }
        with tempfile.TemporaryDirectory() as tmp:
            errors = validate_manifest(Path(tmp), manifest)
            self.assertTrue(any("fps above 30" in item for item in errors))
            self.assertTrue(any("character_id" in item for item in errors))
            self.assertTrue(any("animation name" in item for item in errors))
            self.assertTrue(any("boolean loop flag" in item for item in errors))

    def test_rejects_parent_directory_paths(self):
        manifest = {
            "schema_version": 1,
            "assets": [{
                "id": "BAD_PATH",
                "path": "../outside.png",
                "kind": "sprite",
                "status": "planned",
                "width": 1,
                "height": 1,
            }],
        }
        with tempfile.TemporaryDirectory() as tmp:
            errors = validate_manifest(Path(tmp), manifest)
            self.assertTrue(any("unsafe path" in item for item in errors))


if __name__ == "__main__":
    unittest.main()
