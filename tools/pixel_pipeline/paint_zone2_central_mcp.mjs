#!/usr/bin/env node
import { runPixeloramaPainter } from "./pixelorama_painter_lib.mjs";

function drawTiledGrid(g, w, h, step, ramp, jointCol, seed) {
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const tx = Math.floor(x / step);
      const ty = Math.floor(y / step);
      const lx = x % step;
      const ly = y % step;
      if (lx === 0 || ly === 0) {
        g.px(x, y, jointCol);
      } else {
        const base = g.hash(tx, ty, seed) * 0.55 + g.hash(Math.floor(x / 3), Math.floor(y / 3), seed + 7) * 0.45;
        const idx = Math.max(0, Math.min(ramp.length - 1, Math.floor(base * ramp.length)));
        g.px(x, y, ramp[idx]);
      }
    }
  }
}

function drawGlassRect(g, x0, y0, rw, rh, dark, mid, lit, hi, seed) {
  for (let y = y0; y < y0 + rh; y++) {
    for (let x = x0; x < x0 + rw; x++) {
      const diag = (x - x0) + (y - y0);
      let col = mid;
      if (y < y0 + 2) col = dark;
      else if (diag % 18 >= 4 && diag % 18 <= 6) col = hi;
      else if (diag % 18 >= 7 && diag % 18 <= 10) col = lit;
      else if (g.hash(x, y, seed) < 0.14) col = dark;
      g.px(x, y, col);
    }
  }
}

function buildAssets() {
  const assets = [];

  assets.push({
    name: "tile_sanh_b_marble_v2",
    relOut: "tiles_v2/tile_sanh_b_marble_v2",
    w: 128,
    h: 128,
    layers: [
      {
        name: "CreamCeramicTiles",
        draw: (g) => {
          drawTiledGrid(g, 128, 128, 32, ["#DDD4C4", "#E6DFD0", "#EFE8DA", "#F7F1E4"], "#B9AFA0", 401);
          for (let ty = 0; ty < 4; ty++) {
            for (let tx = 0; tx < 4; tx++) {
              const x0 = tx * 32;
              const y0 = ty * 32;
              g.rect(x0 + 2, y0 + 2, 10, 1, "#FFFBF2");
              g.rect(x0 + 2, y0 + 3, 4, 1, "#FFFBF2");
            }
          }
        },
      },
    ],
  });

  assets.push({
    name: "tile_canteen_floor_v2",
    relOut: "tiles_v2/tile_canteen_floor_v2",
    w: 128,
    h: 128,
    layers: [
      {
        name: "GreenGreyCeramicTiles",
        draw: (g) => {
          drawTiledGrid(g, 128, 128, 32, ["#B4C1BC", "#BFCBC6", "#CBD6D1", "#D7E1DC"], "#8E9C98", 419);
          for (let ty = 0; ty < 4; ty++) {
            for (let tx = 0; tx < 4; tx++) {
              g.rect(tx * 32 + 3, ty * 32 + 2, 8, 1, "#E5EFEA");
            }
          }
        },
      },
    ],
  });

  assets.push({
    name: "tile_canteen_patio_v2",
    relOut: "tiles_v2/tile_canteen_patio_v2",
    w: 128,
    h: 128,
    layers: [
      {
        name: "WarmCourtyardPavers",
        draw: (g) => {
          drawTiledGrid(g, 128, 128, 32, ["#C7A98F", "#D4B89E", "#DFC6AD", "#E9D3BC"], "#8D7566", 433);
          for (let ty = 0; ty < 4; ty++) {
            for (let tx = 0; tx < 4; tx++) {
              if ((tx + ty) % 2 === 0) {
                g.rect(tx * 32 + 6, ty * 32 + 6, 20, 20, "#D7B496");
                g.rect(tx * 32 + 7, ty * 32 + 7, 18, 1, "#F0DEC8");
              }
            }
          }
        },
      },
    ],
  });

  assets.push({
    name: "pillar_sanh_b_white_v2",
    relOut: "buildings_v2/pillar_sanh_b_white_v2",
    w: 64,
    h: 108,
    layers: [
      {
        name: "OffWhiteColumnAndBaseboard",
        draw: (g) => {
          const ramp = ["#DFDBD2", "#EAE7DF", "#F4F1EA"];
          for (let y = 0; y < 108; y++) {
            for (let x = 0; x < 64; x++) {
              if (y >= 94) {
                const trim = y === 94 ? "#3F3238" : (y < 98 ? "#7A5546" : "#5F4038");
                g.px(x, y, trim);
              } else {
                const n = g.hash(Math.floor(x / 4), Math.floor(y / 4), 443);
                g.px(x, y, ramp[Math.min(2, Math.floor(n * 3))]);
              }
            }
          }
          g.rect(0, 0, 2, 108, "#3B344B");
          g.rect(2, 0, 3, 94, "#FFFDF7");
          g.rect(59, 0, 3, 94, "#C2BEB6");
          g.rect(62, 0, 2, 108, "#3B344B");
          g.rect(2, 0, 60, 4, "#C9C4BB");
          g.rect(24, 74, 16, 12, "#CFCBC2");
          g.rect(26, 76, 12, 8, "#E7E4DC");
          g.rect(29, 79, 2, 2, "#3B344B");
          g.rect(33, 79, 2, 2, "#3B344B");
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_b_upper_v2",
    relOut: "buildings_v2/wall_block_b_upper_v2",
    w: 128,
    h: 128,
    layers: [
      {
        name: "WhiteOpenCorridorFacade",
        draw: (g) => {
          for (let y = 0; y < 128; y++) {
            for (let x = 0; x < 128; x++) {
              const n = g.hash(Math.floor(x / 4), Math.floor(y / 4), 457);
              g.px(x, y, n > 0.5 ? "#ECEAE4" : "#E1DFD8");
            }
          }
          for (const [sy, s0, s1] of [[0, 461, 463], [64, 467, 471]]) {
            g.rect(0, sy, 128, 6, "#F8F6F0");
            g.rect(0, sy + 6, 128, 2, "#A8AAB4");
            g.rect(0, sy + 8, 128, 34, "#4C5868");
            drawGlassRect(g, 8, sy + 12, 50, 28, "#224B5C", "#2E6A7D", "#4A92A4", "#7CC3CF", s0);
            drawGlassRect(g, 70, sy + 12, 50, 28, "#224B5C", "#2E6A7D", "#4A92A4", "#7CC3CF", s1);
            g.rect(0, sy + 42, 128, 3, "#3B344B");
            g.rect(0, sy + 45, 128, 16, "#F1EFE8");
            g.rect(0, sy + 45, 128, 2, "#FFFDF7");
            g.rect(0, sy + 61, 128, 3, "#3B344B");
          }
          for (const fx of [0, 61, 122]) {
            g.rect(fx, 0, 6, 128, "#D5D4CF");
            g.rect(fx, 0, 1, 128, "#3B344B");
            g.rect(fx + 1, 0, 2, 128, "#FAF8F2");
            g.rect(fx + 5, 0, 1, 128, "#3B344B");
          }
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_c_tower_v2",
    relOut: "buildings_v2/wall_block_c_tower_v2",
    w: 128,
    h: 128,
    layers: [
      {
        name: "BlueGlassCurtainTower",
        draw: (g) => {
          drawGlassRect(g, 0, 0, 128, 128, "#1D4466", "#2A648E", "#448BB4", "#7BC2DF", 479);
          for (const sy of [0, 64]) {
            g.rect(0, sy, 128, 14, "#EFEAE0");
            g.rect(0, sy, 128, 2, "#FFFDF7");
            g.rect(0, sy + 12, 128, 2, "#353C52");
            g.rect(0, sy + 14, 128, 3, "#27496A");
            g.rect(0, sy + 42, 128, 2, "#243952");
          }
          for (const mx of [0, 32, 64, 96]) {
            g.rect(mx, 0, 3, 128, "#293950");
            g.rect(mx + 1, 0, 1, 128, "#7D9AB4");
          }
          g.rect(120, 0, 8, 128, "#C77D5C");
          g.rect(120, 0, 1, 128, "#3B344B");
          g.rect(121, 0, 2, 128, "#E39B76");
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_c_counter_v2",
    relOut: "buildings_v2/wall_block_c_counter_v2",
    w: 256,
    h: 112,
    layers: [
      {
        name: "CanteenWallAndDarkWoodCounter",
        draw: (g) => {
          for (let y = 0; y < 112; y++) {
            for (let x = 0; x < 256; x++) {
              g.px(x, y, y < 68 ? "#EADBC4" : "#5F4034");
            }
          }
          g.rect(0, 0, 256, 22, "#2B4F88");
          g.rect(0, 20, 256, 2, "#F0C962");
          for (let tx = 20; tx < 236; tx += 8) {
            if (tx === 76 || tx === 140 || tx === 196) continue;
            g.rect(tx, 7, 5, 7, "#FFF7E8");
          }
          for (const mx of [18, 92, 166]) {
            g.rect(mx, 28, 66, 26, "#362730");
            g.rect(mx + 2, 30, 62, 22, "#F2C66E");
            g.rect(mx + 4, 32, 58, 18, "#FFF2C8");
            for (let ry = 35; ry < 48; ry += 4) {
              g.rect(mx + 8, ry, 28, 2, "#8E342E");
              g.rect(mx + 40, ry, 16, 2, "#3C4C6A");
            }
          }
          g.rect(8, 64, 240, 6, "#3B2828");
          g.rect(10, 65, 236, 4, "#D7D2C8");
          g.rect(10, 70, 236, 38, "#6E4736");
          for (let px = 14; px < 242; px += 22) {
            g.rect(px, 74, 18, 30, "#855742");
            g.rect(px, 74, 18, 2, "#A67358");
            g.rect(px, 102, 18, 2, "#4B3028");
          }
          g.rect(0, 106, 256, 6, "#3A3138");
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_c_minimart_v2",
    relOut: "buildings_v2/wall_block_c_minimart_v2",
    w: 256,
    h: 112,
    layers: [
      {
        name: "MinimartStorefront",
        draw: (g) => {
          for (let y = 0; y < 112; y++) {
            for (let x = 0; x < 256; x++) {
              g.px(x, y, "#EFE4D2");
            }
          }
          g.rect(10, 8, 236, 22, "#244C46");
          g.rect(12, 10, 232, 18, "#2F856B");
          g.rect(12, 10, 232, 2, "#59B596");
          g.rect(12, 26, 232, 2, "#F2C65A");
          for (let tx = 30; tx < 224; tx += 8) {
            if (tx === 94 || tx === 158) continue;
            g.rect(tx, 14, 5, 7, "#FFF8EA");
          }
          g.rect(12, 34, 232, 74, "#333A4D");
          g.rect(14, 36, 228, 72, "#4E5A70");
          drawGlassRect(g, 18, 40, 62, 62, "#245764", "#357E8A", "#57AAB2", "#88D6D8", 491);
          drawGlassRect(g, 86, 40, 40, 66, "#245764", "#357E8A", "#57AAB2", "#88D6D8", 493);
          drawGlassRect(g, 130, 40, 40, 66, "#245764", "#357E8A", "#57AAB2", "#88D6D8", 495);
          drawGlassRect(g, 176, 40, 62, 62, "#245764", "#357E8A", "#57AAB2", "#88D6D8", 497);
          for (const sy of [62, 78, 92]) {
            g.rect(22, sy, 54, 4, "#D8894B");
            g.rect(180, sy, 54, 4, "#E2B558");
          }
          g.rect(122, 72, 2, 10, "#F2D583");
          g.rect(132, 72, 2, 10, "#F2D583");
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_c_arches_v2",
    relOut: "buildings_v2/wall_block_c_arches_v2",
    w: 128,
    h: 112,
    layers: [
      {
        name: "CreamSemicircularTwinArches",
        draw: (g) => {
          for (let y = 0; y < 112; y++) {
            for (let x = 0; x < 128; x++) {
              const n = g.hash(Math.floor(x / 3), Math.floor(y / 3), 503);
              g.px(x, y, n > 0.5 ? "#EFE2CC" : "#E3D2B7");
            }
          }
          g.rect(0, 0, 128, 5, "#FFF7E8");
          g.rect(0, 5, 128, 2, "#9A8470");
          g.rect(0, 104, 128, 8, "#B4624B");
          for (const cx of [32, 96]) {
            for (let y = 20; y < 112; y++) {
              for (let x = cx - 20; x <= cx + 20; x++) {
                const dx = x - cx;
                const inArch = y >= 40 ? Math.abs(dx) <= 18 : (dx * dx + (y - 40) * (y - 40) <= 18 * 18);
                const inRim = y >= 40 ? Math.abs(dx) <= 20 : (dx * dx + (y - 40) * (y - 40) <= 20 * 20);
                if (inArch) {
                  g.px(x, y, y < 44 ? "#2C3044" : "#3E435A");
                } else if (inRim) {
                  g.px(x, y, "#6D5A52");
                }
              }
            }
            g.rect(cx - 10, 48, 20, 8, "#C93E5E");
            g.rect(cx - 8, 50, 16, 4, "#FFD6DF");
          }
        },
      },
    ],
  });

  assets.push({
    name: "wall_link_ac_skybridge_v2",
    relOut: "buildings_v2/wall_link_ac_skybridge_v2",
    w: 128,
    h: 96,
    layers: [
      {
        name: "SkybridgeGlassAndGuardrail",
        draw: (g) => {
          g.rect(0, 0, 128, 12, "#E8DEC9");
          g.rect(0, 0, 128, 2, "#FFF8EC");
          g.rect(0, 10, 128, 2, "#3B344B");
          drawGlassRect(g, 0, 12, 128, 46, "#265564", "#377886", "#58A3AF", "#8AD2D8", 521);
          for (let mx = 0; mx < 128; mx += 32) {
            g.rect(mx, 12, 4, 46, "#3B4254");
            g.rect(mx + 1, 12, 2, 46, "#9AA6B8");
          }
          g.rect(0, 58, 128, 4, "#3B344B");
          g.rect(0, 62, 128, 34, "#DED4C0");
          g.rect(0, 62, 128, 2, "#FFF7E8");
          g.rect(0, 92, 128, 4, "#5E5664");
          for (const ry of [44, 52]) {
            g.rect(0, ry, 128, 2, "#C8D4D8");
            g.rect(0, ry + 2, 128, 1, "#4E5B68");
          }
        },
      },
    ],
  });

  assets.push({
    name: "canopy_bc_ribbed_v2",
    relOut: "buildings_v2/canopy_bc_ribbed_v2",
    w: 128,
    h: 64,
    layers: [
      {
        name: "RibbedTensileCanopy",
        draw: (g) => {
          for (let y = 0; y < 64; y++) {
            for (let x = 0; x < 128; x++) {
              const rib = x % 16;
              let col = "#EAE6DC";
              if (rib === 0) col = "#7B8290";
              else if (rib === 1) col = "#B8BDC6";
              else if (rib <= 4) col = "#FAF8F2";
              else if (rib >= 13) col = "#D5D2CA";
              g.px(x, y, col);
            }
          }
          g.rect(0, 0, 128, 3, "#545E6E");
          g.rect(0, 61, 128, 3, "#545E6E");
        },
      },
    ],
  });

  assets.push({
    name: "prop_pepsi_vending_v2",
    relOut: "props_v2/prop_pepsi_vending_v2",
    w: 36,
    h: 60,
    layers: [
      {
        name: "MachineBodyAndGlow",
        draw: (g) => {
          g.rect(3, 3, 30, 55, "#232A3E");
          g.rect(5, 5, 26, 51, "#2558A8");
          g.rect(5, 5, 6, 51, "#3B7BD1");
          g.rect(27, 5, 4, 51, "#1A3E7A");
          g.rect(7, 8, 16, 28, "#1F3654");
          g.rect(8, 9, 14, 26, "#7CE4F8");
          for (let sy = 12; sy < 33; sy += 6) {
            g.rect(9, sy, 12, 3, "#368CD6");
            g.px(11, sy + 1, "#E84B52");
            g.px(15, sy + 1, "#57C96B");
            g.px(19, sy + 1, "#F5CE56");
          }
          g.rect(24, 16, 5, 14, "#1C2438");
          g.rect(25, 18, 3, 4, "#8AF4FF");
          g.rect(25, 24, 3, 4, "#DF5454");
          g.rect(8, 40, 20, 10, "#1D2436");
          g.rect(10, 42, 16, 6, "#343E56");
          g.rect(6, 56, 5, 3, "#1D2130");
          g.rect(25, 56, 5, 3, "#1D2130");
        },
      },
    ],
  });

  assets.push({
    name: "prop_kebab_cart_v2",
    relOut: "props_v2/prop_kebab_cart_v2",
    w: 68,
    h: 64,
    layers: [
      {
        name: "CartAndAwning",
        draw: (g) => {
          for (let x = 4; x < 64; x++) {
            const stripe = Math.floor((x - 4) / 6) % 2 === 0;
            g.rect(x, 6, 1, 12, stripe ? "#C93B3B" : "#FFF6E5");
            g.px(x, 5, "#3B2028");
            g.px(x, 18, "#3B2028");
          }
          g.rect(8, 18, 3, 18, "#4A5264");
          g.rect(57, 18, 3, 18, "#4A5264");
          g.rect(11, 19, 46, 17, "#2E3546");
          g.rect(13, 21, 42, 14, "#FCE6A4");
          g.rect(13, 21, 42, 4, "#FFF6D4");
          g.rect(28, 22, 10, 12, "#9B5232");
          g.rect(30, 23, 6, 10, "#C47244");
          g.rect(32, 20, 2, 15, "#C7D0DC");
          g.rect(6, 36, 56, 22, "#2D2430");
          g.rect(8, 38, 52, 18, "#C9443A");
          g.rect(8, 38, 52, 4, "#F2C65E");
          g.rect(14, 45, 40, 8, "#FFF6E5");
          for (let tx = 18; tx < 50; tx += 6) g.rect(tx, 47, 4, 4, "#B82F36");
          for (const wx of [18, 50]) {
            g.disc(wx, 59, 4.2, "#232736");
            g.disc(wx, 59, 2.0, "#9CA6B8");
          }
        },
      },
    ],
  });

  assets.push({
    name: "prop_lockers_12_v2",
    relOut: "props_v2/prop_lockers_12_v2",
    w: 52,
    h: 56,
    layers: [
      {
        name: "SteelLockers",
        draw: (g) => {
          g.rect(3, 4, 46, 50, "#2F3545");
          g.rect(5, 6, 42, 46, "#8F9AA8");
          for (let row = 0; row < 3; row++) {
            for (let col = 0; col < 4; col++) {
              const x0 = 6 + col * 10;
              const y0 = 7 + row * 15;
              g.rect(x0, y0, 9, 14, "#B4BFC9");
              g.rect(x0, y0, 9, 1, "#D8E1E8");
              g.rect(x0 + 8, y0, 1, 14, "#6D7888");
              g.rect(x0, y0 + 13, 9, 1, "#5F6978");
              g.rect(x0 + 2, y0 + 3, 5, 1, "#525C6C");
              g.rect(x0 + 2, y0 + 5, 5, 1, "#525C6C");
              g.rect(x0 + 6, y0 + 8, 2, 2, "#353E50");
            }
          }
          g.rect(5, 52, 42, 3, "#3D4454");
        },
      },
    ],
  });

  assets.push({
    name: "prop_umbrella_red_v2",
    relOut: "props_v2/prop_umbrella_red_v2",
    w: 76,
    h: 92,
    layers: [
      {
        name: "PoleAndStand",
        draw: (g) => {
          g.rect(29, 82, 18, 10, "#353647");
          g.rect(30, 83, 16, 8, "#B2AFA6");
          g.rect(30, 83, 16, 2, "#D8D4CA");
          g.rect(36, 34, 4, 50, "#323748");
          g.rect(37, 34, 2, 50, "#7E8799");
        },
      },
      {
        name: "RedCanopy",
        draw: (g) => {
          for (let y = 10; y <= 38; y++) {
            const t = (y - 10) / 28;
            const halfW = Math.round(4 + t * 32);
            const x0 = 38 - halfW;
            const x1 = 38 + halfW;
            g.px(x0 - 1, y, "#3B1822");
            g.px(x1 + 1, y, "#3B1822");
            for (let x = x0; x <= x1; x++) {
              const rel = (x - 38) / Math.max(1, halfW);
              let col = "#C4353C";
              if (rel < -0.3) col = "#E2504E";
              else if (rel > 0.45) col = "#96242E";
              if (Math.abs(x - 38) <= 1 || Math.abs(Math.abs(x - 38) - Math.round(halfW * 0.5)) <= 0) {
                col = "#731A26";
              }
              g.px(x, y, col);
            }
          }
          g.rect(6, 39, 64, 2, "#3B1822");
          g.rect(36, 7, 4, 4, "#3B1822");
          g.rect(37, 8, 2, 2, "#F2CF68");
        },
      },
    ],
  });

  assets.push({
    name: "prop_canteen_green_table_v2",
    relOut: "props_v2/prop_canteen_green_table_v2",
    w: 60,
    h: 38,
    layers: [
      {
        name: "SilverTableAndGreenChairs",
        draw: (g) => {
          for (const cx of [5, 45]) {
            g.rect(cx, 14, 10, 18, "#1E3E30");
            g.rect(cx + 1, 15, 8, 8, "#3BA35C");
            g.rect(cx + 1, 15, 8, 2, "#63C778");
            g.rect(cx + 1, 24, 8, 4, "#2B7D48");
            g.rect(cx + 1, 28, 2, 7, "#245E38");
            g.rect(cx + 7, 28, 2, 7, "#245E38");
          }
          g.rect(14, 14, 32, 10, "#353C4E");
          g.rect(15, 15, 30, 8, "#D4DCE4");
          g.rect(15, 15, 30, 2, "#F4F8FC");
          g.rect(15, 22, 30, 2, "#9AA4B4");
          g.rect(17, 24, 3, 12, "#4B5466");
          g.rect(40, 24, 3, 12, "#4B5466");
          g.rect(17, 31, 26, 2, "#5E687C");
        },
      },
    ],
  });

  assets.push({
    name: "prop_campus_cat_v2",
    relOut: "props_v2/prop_campus_cat_v2",
    w: 32,
    h: 22,
    layers: [
      {
        name: "SleepingGingerCat",
        draw: (g) => {
          g.disc(16, 14, 7.6, "#3B2A2C");
          g.disc(16, 14, 6.2, "#DF8B44");
          g.disc(14, 12, 4.4, "#F2A85E");
          g.disc(21, 13, 4.2, "#3B2A2C");
          g.disc(21, 13, 3.2, "#F2A85E");
          g.rect(19, 8, 2, 3, "#3B2A2C");
          g.rect(22, 8, 2, 3, "#3B2A2C");
          g.px(19, 9, "#F5B874");
          g.px(22, 9, "#F5B874");
          g.rect(11, 10, 2, 4, "#B8602D");
          g.rect(15, 9, 2, 4, "#B8602D");
          g.rect(18, 15, 6, 3, "#FFF6E5");
          g.px(20, 13, "#3B2A2C");
          g.px(23, 13, "#3B2A2C");
          g.rect(7, 15, 6, 2, "#DF8B44");
          g.px(6, 14, "#FFF6E5");
        },
      },
    ],
  });

  assets.push({
    name: "prop_save_star_v2",
    relOut: "props_v2/prop_save_star_v2",
    w: 64,
    h: 16,
    layers: [
      {
        name: "FourFrameGoldenSaveStar",
        draw: (g) => {
          const radii = [5.2, 6.4, 7.2, 6.0];
          for (let fi = 0; fi < 4; fi++) {
            const cx = fi * 16 + 8;
            const cy = 8;
            const r = radii[fi];
            for (let dy = -7; dy <= 7; dy++) {
              for (let dx = -7; dx <= 7; dx++) {
                const man = Math.abs(dx) + Math.abs(dy);
                const axis = (Math.abs(dx) <= 1 && Math.abs(dy) <= r) || (Math.abs(dy) <= 1 && Math.abs(dx) <= r);
                if (axis || man <= r * 0.58) {
                  const col = man <= 1 ? "#FFFFFF" : (man <= 3 ? "#FFF2A6" : "#F5C442");
                  g.px(cx + dx, cy + dy, col);
                } else if (man <= r * 0.72) {
                  g.px(cx + dx, cy + dy, "#A86E24");
                }
              }
            }
          }
        },
      },
    ],
  });

  return assets;
}

runPixeloramaPainter(buildAssets(), "hcmue-zone2-central").catch((err) => {
  console.error("PIXELORAMA_MCP_ERROR:", err.message || err);
  process.exit(1);
});
