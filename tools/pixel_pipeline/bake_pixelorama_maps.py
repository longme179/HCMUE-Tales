#!/usr/bin/env python3
from dataclasses import dataclass
from pathlib import Path
import numpy as np
from PIL import Image

REPO_ROOT = Path(__file__).resolve().parents[2]
SPRITES = REPO_ROOT / "game/assets/sprites"

PILLAR_LAMP_MAX_Y = 20
PILLAR_LAMP_MIN_LUM = 0.88
WINDOW_BLUE_EXCESS_MIN = 0.04
WINDOW_GREEN_MIN = 0.22


@dataclass(frozen=True)
class AssetSpec:
    rel: str
    strength: float
    seamless: bool
    emissive_mode: str = "none"


ASSETS = [
    AssetSpec("buildings_v2/wall_coping_cream_v2", 1.35, True, "none"),
    AssetSpec("buildings_v2/wall_coping_terracotta_v2", 1.45, True, "none"),
    AssetSpec("buildings_v2/wall_cutaway_cap_v2", 0.80, True, "none"),
    AssetSpec("buildings_v2/wall_block_a_terracotta_v2", 1.55, True, "none"),
    AssetSpec("buildings_v2/wall_block_a_upper_v2", 1.45, True, "window"),
    AssetSpec("buildings_v2/wall_block_a_portico_v2", 1.50, False, "window"),
    AssetSpec("buildings_v2/roof_mansard_slate_v2", 1.55, True, "none"),
    AssetSpec("props_v2/prop_gate_pillar_v2", 1.45, False, "pillar_lamp"),
    AssetSpec("buildings_v2/wall_block_a_column_v2", 1.35, True, "none"),
    AssetSpec("buildings_v2/stairs_block_a_grand_v2", 1.50, False, "none"),
    AssetSpec("buildings_v2/wall_block_a_lobby_glass_v2", 1.45, False, "window"),
    AssetSpec("buildings_v2/wall_block_a_balustrade_v2", 1.40, True, "none"),
    AssetSpec("buildings_v2/wall_block_a_mint_classroom_v2", 1.35, True, "window"),
    AssetSpec("buildings_v2/wall_block_a_it_center_v2", 1.40, False, "window"),
    AssetSpec("buildings_v2/wall_block_a_agribank_v2", 1.40, False, "window"),
    AssetSpec("buildings_v2/wall_block_a_elevators_v2", 1.45, False, "none"),
    AssetSpec("props_v2/prop_directory_board_v2", 1.35, False, "none"),
    AssetSpec("props_v2/prop_festive_pennants_v2", 1.15, False, "none"),
    AssetSpec("props_v2/prop_potted_urn_v2", 1.35, False, "none"),
    AssetSpec("props_v2/prop_planter_rail_v2", 1.25, False, "none"),
    AssetSpec("props_v2/prop_shrub_hedge_v2", 1.35, False, "none"),
    AssetSpec("props_v2/prop_patio_umbrella_maroon_v2", 1.40, False, "none"),
    AssetSpec("props_v2/prop_car_sedan_v2", 1.45, False, "none"),
    AssetSpec("props_v2/prop_car_dark_v2", 1.45, False, "none"),
    AssetSpec("props_v2/prop_traffic_cone_v2", 1.30, False, "none"),
    AssetSpec("props_v2/prop_bollard_red_v2", 1.30, False, "none"),
    AssetSpec("props_v2/prop_bonsai_pot_v2", 1.40, False, "none"),
    AssetSpec("props_v2/prop_flower_cluster_v2", 1.25, False, "none"),
    AssetSpec("props_v2/prop_leaf_scatter_v2", 0.90, False, "none"),
    AssetSpec("props_v2/prop_campus_banner_v2", 1.20, False, "none"),
    AssetSpec("tiles_v2/tile_parking_lane_yellow_v2", 0.85, True, "none"),
    AssetSpec("tiles_v2/tile_parking_stall_white_v2", 0.85, True, "none"),
    AssetSpec("buildings_v2/wall_block_a_glass_stair_v2", 1.40, True, "window"),
    AssetSpec("tiles_v2/tile_campus_drive_v2", 0.85, True, "none"),
    AssetSpec("tiles_v2/tile_sanh_b_marble_v2", 0.75, True, "none"),
    AssetSpec("tiles_v2/tile_canteen_floor_v2", 0.75, True, "none"),
    AssetSpec("tiles_v2/tile_canteen_patio_v2", 0.90, True, "none"),
    AssetSpec("buildings_v2/pillar_sanh_b_white_v2", 1.30, False, "none"),
    AssetSpec("buildings_v2/wall_block_b_upper_v2", 1.35, True, "window"),
    AssetSpec("buildings_v2/wall_block_c_tower_v2", 1.40, True, "window"),
    AssetSpec("buildings_v2/wall_block_c_counter_v2", 1.35, False, "warm_sign"),
    AssetSpec("buildings_v2/wall_block_c_minimart_v2", 1.35, False, "window"),
    AssetSpec("buildings_v2/wall_block_c_arches_v2", 1.40, False, "none"),
    AssetSpec("buildings_v2/wall_link_ac_skybridge_v2", 1.35, True, "window"),
    AssetSpec("buildings_v2/canopy_bc_ribbed_v2", 1.15, True, "none"),
    AssetSpec("props_v2/prop_pepsi_vending_v2", 1.35, False, "cyan_glow"),
    AssetSpec("props_v2/prop_kebab_cart_v2", 1.35, False, "warm_sign"),
    AssetSpec("props_v2/prop_lockers_12_v2", 1.30, False, "none"),
    AssetSpec("props_v2/prop_umbrella_red_v2", 1.35, False, "none"),
    AssetSpec("props_v2/prop_canteen_green_table_v2", 1.25, False, "none"),
    AssetSpec("props_v2/prop_campus_cat_v2", 1.10, False, "none"),
    AssetSpec("props_v2/prop_save_star_v2", 0.90, False, "full_bright"),
]


def bake_asset(spec: AssetSpec) -> None:
    albedo_path = SPRITES / f"{spec.rel}_albedo.png"
    im = Image.open(albedo_path).convert("RGBA")
    arr = np.asarray(im, dtype=np.uint8).copy()

    mask = arr[:, :, 3] >= 128
    arr[mask, 3] = 255
    arr[~mask] = 0
    Image.fromarray(arr, "RGBA").save(albedo_path)

    rgb = arr[:, :, :3].astype(np.float32) / 255.0
    lum = 0.2126 * rgb[:, :, 0] + 0.7152 * rgb[:, :, 1] + 0.0722 * rgb[:, :, 2]

    if spec.seamless:
        dx = (np.roll(lum, -1, axis=1) - np.roll(lum, 1, axis=1)) * 0.5 * spec.strength
        dy = (np.roll(lum, -1, axis=0) - np.roll(lum, 1, axis=0)) * 0.5 * spec.strength
    else:
        pad = np.pad(lum, 1, mode="edge")
        dx = (pad[1:-1, 2:] - pad[1:-1, :-2]) * 0.5 * spec.strength
        dy = (pad[2:, 1:-1] - pad[:-2, 1:-1]) * 0.5 * spec.strength

    nx, ny, nz = -dx, dy, np.ones_like(lum)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
    nx, ny, nz = nx / ln, ny / ln, nz / ln

    norm = np.zeros_like(arr)
    norm[:, :, 0] = np.clip((nx * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
    norm[:, :, 1] = np.clip((ny * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
    norm[:, :, 2] = np.clip((nz * 0.5 + 0.5) * 255.0, 128, 255).astype(np.uint8)
    norm[:, :, 3] = np.where(mask, 255, 0).astype(np.uint8)
    Image.fromarray(norm, "RGBA").save(SPRITES / f"{spec.rel}_normal.png")

    orm = np.zeros_like(arr)
    orm[:, :, 0] = np.clip((0.72 + lum * 0.28) * 255.0, 0, 255).astype(np.uint8)
    orm[:, :, 1] = 205
    orm[:, :, 2] = 24
    orm[:, :, 3] = np.where(mask, 255, 0).astype(np.uint8)
    Image.fromarray(orm, "RGBA").save(SPRITES / f"{spec.rel}_orm.png")

    if spec.emissive_mode != "none":
        em = np.zeros_like(arr)
        if spec.emissive_mode == "pillar_lamp":
            glow = mask & (lum > PILLAR_LAMP_MIN_LUM) & (np.arange(arr.shape[0])[:, None] < PILLAR_LAMP_MAX_Y)
            em[glow] = (224, 192, 128, 255)
        elif spec.emissive_mode == "window":
            is_glass = mask & (rgb[:, :, 2] > rgb[:, :, 0] + WINDOW_BLUE_EXCESS_MIN) & (rgb[:, :, 1] > WINDOW_GREEN_MIN)
            em[is_glass] = (196, 154, 86, 255)
        elif spec.emissive_mode == "cyan_glow":
            is_cyan = mask & (rgb[:, :, 2] > 0.72) & (rgb[:, :, 1] > 0.65)
            em[is_cyan] = (115, 224, 248, 255)
        elif spec.emissive_mode == "warm_sign":
            is_warm = mask & (rgb[:, :, 0] > 0.85) & (rgb[:, :, 1] > 0.75) & (rgb[:, :, 2] < 0.86)
            em[is_warm] = (232, 188, 108, 255)
        elif spec.emissive_mode == "full_bright":
            em[mask] = (255, 220, 110, 255)
        Image.fromarray(em, "RGBA").save(SPRITES / f"{spec.rel}_emissive.png")

    print(f"BAKED {spec.rel} ({arr.shape[1]}x{arr.shape[0]})")


def main() -> None:
    for spec in ASSETS:
        bake_asset(spec)


if __name__ == "__main__":
    main()
