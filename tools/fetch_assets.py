#!/usr/bin/env python3
"""Многопоточно скачивает 26 реальных CC0 3D-моделей (.gltf) и 7 PBR-текстур с Poly Haven."""

from concurrent.futures import ThreadPoolExecutor, as_completed
import json
import urllib.request
from pathlib import Path

API_BASE = "https://api.polyhaven.com/files/"
HEADERS = {"User-Agent": "ShadowsInTheWindows-GodotBuilder/1.0"}

MODELS = [
    "Sofa_01",
    "ArmChair_01",
    "CoffeeTable_01",
    "dining_table",
    "painted_wooden_chair_01",
    "WoodenTable_03",
    "GothicBed_01",
    "GothicCabinet_01",
    "GothicCommode_01",
    "side_table_01",
    "wooden_display_shelves_01",
    "modern_wooden_cabinet",
    "painted_wooden_nightstand",
    "lantern_chandelier_01",
    "Chandelier_03",
    "mantel_clock_01",
    "fancy_picture_frame_02",
    "hanging_picture_frame_02",
    "wooden_candlestick",
    "desk_lamp_arm_01",
    "security_light",
    "power_box_01",
    "wooden_axe_02",
    "wooden_bowl_01",
    "wooden_ladder",
    "vintage_video_camera",
]

TEXTURES = [
    "wooden_floor_02",
    "plank_flooring_03",
    "brown_planks_03",
    "dark_paneled_wood",
    "rough_plaster_brick_04",
    "roof_tiles",
    "forest_ground_04",
]


def fetch_json(url: str) -> dict:
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=20) as resp:
        return json.loads(resp.read().decode("utf-8"))


def download_file(url: str, dest: Path) -> None:
    if dest.exists() and dest.stat().st_size > 0:
        return
    dest.parent.mkdir(parents=True, exist_ok=True)
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=35) as resp, open(dest, "wb") as f:
        f.write(resp.read())


def download_model(asset_id: str, out_root: Path) -> str:
    data = fetch_json(API_BASE + asset_id)
    gltf_block = data.get("gltf", {})
    res_block = gltf_block.get("1k") or gltf_block.get("2k")
    if not res_block or "gltf" not in res_block:
        return f"Skip {asset_id} (no gltf)"

    entry = res_block["gltf"]
    model_dir = out_root / asset_id
    download_file(entry["url"], model_dir / f"{asset_id}.gltf")

    includes = entry.get("include", {})
    for rel_path, info in includes.items():
        safe_rel = Path(rel_path)
        if safe_rel.is_absolute() or ".." in safe_rel.parts:
            continue
        download_file(info["url"], model_dir / safe_rel)
    return f"Model OK: {asset_id}"


def pick_case_insensitive(d: dict, candidates: list[str]):
    lower_map = {k.lower(): v for k, v in d.items()}
    for c in candidates:
        if c.lower() in lower_map:
            return lower_map[c.lower()]
    return None


def download_texture(asset_id: str, out_root: Path) -> str:
    data = fetch_json(API_BASE + asset_id)
    tex_dir = out_root / asset_id
    maps = {
        "diffuse.jpg": ["Diffuse", "albedo", "col"],
        "normal.jpg": ["nor_gl", "Normal", "nor_dx"],
        "roughness.jpg": ["Rough", "roughness"],
    }
    for out_name, keys in maps.items():
        map_block = pick_case_insensitive(data, keys)
        if not isinstance(map_block, dict):
            continue
        res_block = map_block.get("1k") or map_block.get("2k")
        if not isinstance(res_block, dict):
            continue
        fmt = res_block.get("jpg") or res_block.get("png")
        if fmt and "url" in fmt:
            download_file(fmt["url"], tex_dir / out_name)
    return f"Texture OK: {asset_id}"


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    models_dir = root / "assets" / "models"
    textures_dir = root / "assets" / "textures"

    tasks = []
    with ThreadPoolExecutor(max_workers=6) as pool:
        for m in MODELS:
            tasks.append(pool.submit(download_model, m, models_dir))
        for t in TEXTURES:
            tasks.append(pool.submit(download_texture, t, textures_dir))
        for fut in as_completed(tasks):
            try:
                print(fut.result())
            except Exception as exc:
                print(f"Asset error: {exc}")


if __name__ == "__main__":
    main()