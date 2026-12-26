#!/usr/bin/env node
import { runPixeloramaPainter } from "./pixelorama_painter_lib.mjs";

function buildAssets() {
  const assets = [];

  assets.push({
    name: "prop_planter_rail_v2",
    relOut: "props_v2/prop_planter_rail_v2",
    w: 96,
    h: 36,
    layers: [
      {
        name: "TubularRails",
        draw: (g) => {
          for (const ry of [6, 15, 24]) {
            g.rect(4, ry, 88, 1, "#2D3844");
            g.rect(4, ry + 1, 88, 2, "#B8C7C4");
            g.rect(4, ry + 1, 88, 1, "#DFECEA");
            g.rect(4, ry + 3, 88, 1, "#5F7274");
          }
          for (const px of [4, 46, 88]) {
            g.rect(px, 4, 4, 30, "#2D3844");
            g.rect(px + 1, 5, 2, 28, "#C9D7D4");
            g.rect(px + 1, 5, 1, 28, "#EAF5F2");
            g.rect(px - 1, 33, 6, 3, "#3F4956");
          }
        },
      },
    ],
  });

  assets.push({
    name: "prop_shrub_hedge_v2",
    relOut: "props_v2/prop_shrub_hedge_v2",
    w: 64,
    h: 36,
    layers: [
      {
        name: "FoliageBase",
        draw: (g) => {
          const blobs = [
            [14, 24, 12.2],
            [28, 19, 13.5],
            [44, 21, 13.0],
            [52, 25, 10.5],
            [22, 25, 11.2],
            [36, 25, 11.8],
          ];
          for (const [cx, cy, r] of blobs) g.disc(cx, cy, r, "#1B332E");
          for (const [cx, cy, r] of blobs) g.disc(cx, cy, r - 1.4, "#24543A");
          g.disc(14, 21, 8.2, "#327345");
          g.disc(27, 16, 9.6, "#387E4A");
          g.disc(43, 18, 9.0, "#2F6C42");
          g.disc(51, 23, 6.8, "#295F3D");
          g.disc(24, 13, 5.6, "#55A154");
          g.disc(41, 15, 5.2, "#4F9950");
          g.disc(13, 18, 4.4, "#67B65E");
          for (let y = 6; y < 34; y++) {
            for (let x = 2; x < 62; x++) {
              if (g.data[y * 64 + x] !== null && g.hash(x, y, 71) > 0.91 && y < 22) {
                g.px(x, y, "#88CE6C");
              }
            }
          }
        },
      },
    ],
  });

  assets.push({
    name: "prop_patio_umbrella_maroon_v2",
    relOut: "props_v2/prop_patio_umbrella_maroon_v2",
    w: 76,
    h: 92,
    layers: [
      {
        name: "ConcreteBaseAndPole",
        draw: (g) => {
          g.rect(28, 82, 20, 10, "#353647");
          g.rect(29, 83, 18, 8, "#A7A59D");
          g.rect(29, 83, 18, 2, "#CFCBC2");
          g.rect(29, 89, 18, 2, "#6E6E74");
          g.rect(36, 36, 4, 48, "#2F3242");
          g.rect(37, 36, 2, 48, "#6E7688");
        },
      },
      {
        name: "MaroonDoubleCanopy",
        draw: (g) => {
          for (let y = 16; y <= 38; y++) {
            const t = (y - 16) / 22;
            const halfW = Math.round(6 + t * 30);
            const x0 = 38 - halfW;
            const x1 = 38 + halfW;
            g.px(x0 - 1, y, "#321826");
            g.px(x1 + 1, y, "#321826");
            for (let x = x0; x <= x1; x++) {
              const rel = (x - 38) / Math.max(1, halfW);
              let col = "#7E2436";
              if (rel < -0.32) col = "#A63348";
              else if (rel < 0.08) col = "#8E293D";
              else if (rel > 0.55) col = "#5E1929";
              if (Math.abs(x - 38) <= 1 || Math.abs(Math.abs(x - 38) - Math.round(halfW * 0.5)) <= 0) {
                col = "#4E1524";
              }
              if (y >= 35) col = rel < 0 ? "#9A2F42" : "#621B2B";
              g.px(x, y, col);
            }
          }
          g.rect(8, 39, 60, 2, "#321826");
          for (let y = 6; y <= 17; y++) {
            const t = (y - 6) / 11;
            const halfW = Math.round(2 + t * 14);
            const x0 = 38 - halfW;
            const x1 = 38 + halfW;
            g.px(x0 - 1, y, "#321826");
            g.px(x1 + 1, y, "#321826");
            for (let x = x0; x <= x1; x++) {
              const rel = (x - 38) / Math.max(1, halfW);
              g.px(x, y, rel < 0 ? "#B63D52" : "#7B2235");
            }
          }
          g.rect(36, 3, 4, 4, "#321826");
          g.rect(37, 4, 2, 2, "#DFBC70");
        },
      },
    ],
  });

  function makeCarAsset(name, bodyLit, bodyMid, bodyShd, roofLit) {
    return {
      name,
      relOut: `props_v2/${name}`,
      w: 144,
      h: 64,
      layers: [
        {
          name: "ShadowBase",
          draw: (g) => {
            g.rect(12, 54, 120, 7, "#262B3C");
          },
        },
        {
          name: "CarBody",
          draw: (g) => {
            g.rect(10, 26, 124, 26, "#2A2E3F");
            g.rect(12, 28, 120, 22, bodyMid);
            g.rect(14, 28, 116, 6, bodyLit);
            g.rect(12, 43, 120, 7, bodyShd);
            g.rect(8, 36, 6, 12, "#2A2E3F");
            g.rect(130, 36, 6, 12, "#2A2E3F");
            g.rect(9, 37, 4, 10, "#464D60");
            g.rect(131, 37, 4, 10, "#464D60");

            for (let y = 10; y < 28; y++) {
              const inset = Math.round(((28 - y) / 18) * 18);
              const x0 = 26 + inset;
              const x1 = 114 - Math.round(inset * 0.7);
              g.px(x0 - 1, y, "#2A2E3F");
              g.px(x1 + 1, y, "#2A2E3F");
              for (let x = x0; x <= x1; x++) {
                g.px(x, y, y < 14 ? roofLit : bodyLit);
              }
            }
            for (let y = 14; y < 27; y++) {
              const inset = Math.round(((27 - y) / 14) * 12);
              for (let x = 34 + inset; x <= 106 - Math.round(inset * 0.6); x++) {
                const isPillar = (x >= 68 && x <= 72) || (x >= 96 && x <= 98);
                let col = "#2A5463";
                if (isPillar) col = "#2B3142";
                else if ((x + y) % 15 <= 2) col = "#6EB4C4";
                else if (y < 18) col = "#447C8B";
                g.px(x, y, col);
              }
            }
            g.rect(70, 28, 2, 20, "#3D4456");
            g.rect(56, 33, 6, 2, "#3D4456");
            g.rect(84, 33, 6, 2, "#3D4456");
            g.rect(12, 32, 8, 6, "#F7E6A8");
            g.rect(124, 32, 8, 6, "#C93B42");
            for (const wx of [34, 110]) {
              g.disc(wx, 52, 10.5, "#1E2230");
              g.disc(wx, 52, 8.0, "#32384A");
              g.disc(wx, 52, 4.6, "#B4BECB");
              g.disc(wx, 52, 2.0, "#505A6E");
            }
          },
        },
      ],
    };
  }

  assets.push(makeCarAsset("prop_car_sedan_v2", "#EAECEB", "#CFD5DC", "#9BA5B4", "#FAFBF9"));
  assets.push(makeCarAsset("prop_car_dark_v2", "#4B5D7A", "#384863", "#26324A", "#647896"));

  assets.push({
    name: "prop_traffic_cone_v2",
    relOut: "props_v2/prop_traffic_cone_v2",
    w: 24,
    h: 28,
    layers: [
      {
        name: "Cone",
        draw: (g) => {
          g.rect(3, 23, 18, 4, "#352634");
          g.rect(4, 24, 16, 2, "#C64A2B");
          for (let y = 4; y < 23; y++) {
            const half = Math.max(1, Math.round(((y - 4) / 19) * 6.5));
            const x0 = 12 - half;
            const x1 = 12 + half;
            g.px(x0 - 1, y, "#352634");
            g.px(x1 + 1, y, "#352634");
            const isStripe = (y >= 10 && y <= 13) || (y >= 17 && y <= 19);
            for (let x = x0; x <= x1; x++) {
              const lit = x <= 12;
              g.px(x, y, isStripe ? (lit ? "#FFF7E8" : "#D6CDBB") : (lit ? "#EF6D35" : "#C44626"));
            }
          }
          g.rect(11, 3, 2, 1, "#352634");
        },
      },
    ],
  });

  assets.push({
    name: "prop_bollard_red_v2",
    relOut: "props_v2/prop_bollard_red_v2",
    w: 20,
    h: 34,
    layers: [
      {
        name: "Bollard",
        draw: (g) => {
          g.rect(5, 30, 10, 4, "#2F2636");
          g.rect(6, 5, 8, 26, "#36202E");
          g.rect(7, 6, 6, 24, "#B8343E");
          g.rect(7, 6, 2, 24, "#DF5656");
          g.rect(11, 6, 2, 24, "#85222E");
          g.rect(7, 10, 6, 3, "#FFF6E5");
          g.rect(7, 17, 6, 3, "#FFF6E5");
          g.rect(7, 4, 6, 2, "#DF5656");
        },
      },
    ],
  });

  assets.push({
    name: "prop_bonsai_pot_v2",
    relOut: "props_v2/prop_bonsai_pot_v2",
    w: 48,
    h: 54,
    layers: [
      {
        name: "SquareConcretePlanter",
        draw: (g) => {
          g.rect(8, 32, 32, 22, "#353445");
          g.rect(9, 33, 30, 3, "#E7DFD0");
          g.rect(10, 36, 28, 16, "#BDB5A6");
          g.rect(10, 36, 10, 16, "#D4CCC0");
          g.rect(30, 36, 8, 16, "#948D82");
          g.rect(12, 40, 24, 8, "#A7A094");
          g.rect(12, 40, 24, 1, "#827B74");
          g.rect(12, 48, 24, 1, "#DFD8CA");
        },
      },
      {
        name: "TrimmedFicusCrown",
        draw: (g) => {
          g.rect(22, 24, 4, 10, "#4B352D");
          g.rect(23, 24, 2, 10, "#755544");
          const pads = [
            [24, 14, 11.2],
            [15, 20, 8.8],
            [33, 20, 8.8],
            [24, 22, 9.5],
          ];
          for (const [cx, cy, r] of pads) g.disc(cx, cy, r, "#1B332E");
          for (const [cx, cy, r] of pads) g.disc(cx, cy, r - 1.4, "#275B3E");
          g.disc(23, 13, 8.5, "#387E4B");
          g.disc(14, 19, 6.2, "#438F50");
          g.disc(32, 19, 6.0, "#2E6A43");
          g.disc(21, 10, 5.2, "#64B35B");
          g.disc(13, 16, 3.6, "#78C666");
          g.disc(28, 14, 3.8, "#529D52");
        },
      },
    ],
  });

  assets.push({
    name: "prop_flower_cluster_v2",
    relOut: "props_v2/prop_flower_cluster_v2",
    w: 48,
    h: 28,
    layers: [
      {
        name: "GardenFoliageAndBlooms",
        draw: (g) => {
          for (const [cx, cy, r] of [[12, 19, 7.6], [24, 17, 9.2], [36, 19, 7.6]]) {
            g.disc(cx, cy, r, "#1B352F");
            g.disc(cx, cy, r - 1.2, "#29603E");
          }
          g.disc(23, 15, 6.6, "#3C854B");
          g.disc(12, 17, 5.0, "#499652");
          g.disc(35, 17, 5.0, "#357646");
          for (const [fx, fy, c1, c2] of [
            [10, 14, "#D6404A", "#F88B72"],
            [18, 12, "#F0BD42", "#FFF09E"],
            [25, 10, "#D6404A", "#F88B72"],
            [31, 14, "#D64E8A", "#F896BE"],
            [37, 15, "#F0BD42", "#FFF09E"],
            [22, 18, "#D64E8A", "#F896BE"],
          ]) {
            g.disc(fx, fy, 2.2, c1);
            g.px(fx - 1, fy - 1, c2);
            g.px(fx, fy - 1, c2);
          }
        },
      },
    ],
  });

  assets.push({
    name: "prop_leaf_scatter_v2",
    relOut: "props_v2/prop_leaf_scatter_v2",
    w: 64,
    h: 48,
    layers: [
      {
        name: "FallenLeaves",
        draw: (g) => {
          const cols = ["#A97644", "#C89558", "#8B5E3A", "#7A8C4A", "#D9AC6C"];
          for (let i = 0; i < 24; i++) {
            const x = Math.floor(4 + g.hash(i, 1, 91) * 56);
            const y = Math.floor(4 + g.hash(i, 2, 91) * 40);
            const col = cols[i % cols.length];
            g.px(x, y, col);
            g.px(x + 1, y, col);
            g.px(x + (i % 2), y + 1, "#5C4234");
          }
        },
      },
    ],
  });

  assets.push({
    name: "prop_campus_banner_v2",
    relOut: "props_v2/prop_campus_banner_v2",
    w: 160,
    h: 44,
    layers: [
      {
        name: "PolesAndBanner",
        draw: (g) => {
          for (const px of [4, 152]) {
            g.rect(px, 2, 4, 42, "#2D3448");
            g.rect(px + 1, 3, 2, 40, "#8E99AA");
          }
          g.rect(8, 5, 144, 24, "#353245");
          g.rect(10, 7, 140, 20, "#F7F1E4");
          g.rect(10, 7, 140, 2, "#C7343C");
          g.rect(10, 25, 140, 2, "#2D5996");
          const wordGaps = new Set([55, 97]);
          for (let tx = 20; tx < 140; tx += 7) {
            if (wordGaps.has(tx)) continue;
            g.rect(tx, 12, 5, 5, "#C7343C");
          }
          for (let tx = 32; tx < 128; tx += 6) {
            g.rect(tx, 20, 4, 3, "#2D5996");
          }
        },
      },
    ],
  });

  assets.push({
    name: "tile_parking_lane_yellow_v2",
    relOut: "tiles_v2/tile_parking_lane_yellow_v2",
    w: 128,
    h: 32,
    layers: [
      {
        name: "YellowStripe",
        draw: (g) => {
          for (let x = 0; x < 128; x++) {
            const wear = g.hash(x, 12, 131);
            if (wear < 0.08) continue;
            g.px(x, 13, "#9B7B32");
            g.px(x, 14, "#E2B84A");
            g.px(x, 15, "#F2CF66");
            g.px(x, 16, "#E2B84A");
            g.px(x, 17, "#9B7B32");
          }
          for (const tx of [2, 124]) {
            for (let y = 4; y < 14; y++) {
              g.px(tx, y, "#9B7B32");
              g.px(tx + 1, y, "#E2B84A");
              g.px(tx + 2, y, "#F2CF66");
              g.px(tx + 3, y, "#9B7B32");
            }
          }
        },
      },
    ],
  });

  assets.push({
    name: "tile_parking_stall_white_v2",
    relOut: "tiles_v2/tile_parking_stall_white_v2",
    w: 128,
    h: 64,
    layers: [
      {
        name: "WhiteBayDividers",
        draw: (g) => {
          for (const sx of [0, 1, 2]) {
            for (let y = 6; y < 58; y++) {
              if (g.hash(sx, y, 149) < 0.14) continue;
              g.px(sx, y, sx === 1 ? "#E4DFD4" : "#ADA99F");
            }
          }
          for (let x = 0; x < 128; x++) {
            if (g.hash(x, 58, 151) < 0.16) continue;
            g.px(x, 57, "#ADA99F");
            g.px(x, 58, "#DFDBD0");
          }
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_a_glass_stair_v2",
    relOut: "buildings_v2/wall_block_a_glass_stair_v2",
    w: 128,
    h: 96,
    layers: [
      {
        name: "CurvedCurtainGlass",
        draw: (g) => {
          for (let y = 0; y < 96; y++) {
            for (let x = 0; x < 128; x++) {
              const diag = (x + y) % 20;
              let col = "#2B6A64";
              if (diag >= 4 && diag <= 6) col = "#74C2B2";
              else if (diag >= 7 && diag <= 10) col = "#449286";
              else if (g.hash(x, y, 211) < 0.16) col = "#1E4B49";
              g.px(x, y, col);
            }
          }
        },
      },
      {
        name: "CreamSpandrelsAndMullions",
        draw: (g) => {
          g.rect(0, 0, 128, 12, "#EAD7B8");
          g.rect(0, 0, 128, 2, "#FFF7E8");
          g.rect(0, 10, 128, 2, "#3B344B");
          g.rect(0, 84, 128, 12, "#DAC3A0");
          g.rect(0, 84, 128, 2, "#3B344B");
          g.rect(0, 86, 128, 2, "#FFF7E8");
          g.rect(0, 46, 128, 4, "#3B344B");
          g.rect(0, 47, 128, 2, "#626C7E");
          for (let mx = 0; mx < 128; mx += 32) {
            g.rect(mx, 12, 4, 72, "#3B344B");
            g.rect(mx + 1, 12, 2, 72, "#EEDCC0");
          }
        },
      },
    ],
  });

  assets.push({
    name: "tile_campus_drive_v2",
    relOut: "tiles_v2/tile_campus_drive_v2",
    w: 128,
    h: 128,
    layers: [
      {
        name: "SunBleachedAsphalt",
        draw: (g) => {
          const ramp = ["#686A74", "#767881", "#84858D", "#929196", "#A09EA1"];
          for (let y = 0; y < 128; y++) {
            for (let x = 0; x < 128; x++) {
              const cx = Math.floor((x + (y & 2)) / 2);
              const cy = Math.floor((y + ((x >> 1) & 1)) / 2);
              const px = Math.floor((x * 13 + y * 5) / 128);
              const py = Math.floor((y * 13 - x * 5) / 128);
              const patch = g.hash(px, py, 301);
              const cluster = g.hash(cx, cy, 307);
              const micro = g.hash(x, y, 317);
              const v = patch * 0.32 + cluster * 0.48 + micro * 0.20;
              const idx = Math.max(0, Math.min(4, Math.floor(v * 5.0)));
              g.px(x, y, ramp[idx]);
            }
          }
        },
      },
      {
        name: "WeatheredTarmacClusters",
        draw: (g) => {
          for (let i = 0; i < 160; i++) {
            const x = Math.floor(g.hash(i, 1, 331) * 126);
            const y = Math.floor(g.hash(i, 2, 331) * 126);
            const bright = g.hash(i, 3, 331) > 0.48;
            const c = bright ? "#ABA8A7" : "#5B5D68";
            g.px(x, y, c);
            g.px((x + 1) & 127, y, c);
            g.px(x, (y + 1) & 127, bright ? "#969498" : "#676974");
          }
          for (let s = 0; s < 5; s++) {
            let sx = Math.floor(g.hash(s, 7, 349) * 128);
            let sy = Math.floor(g.hash(s, 9, 349) * 128);
            for (let step = 0; step < 26; step++) {
              g.px(sx & 127, sy & 127, "#585A66");
              g.px((sx + 1) & 127, sy & 127, "#8F8E93");
              sx += g.hash(s, step, 353) > 0.35 ? 1 : 0;
              sy += g.hash(s, step, 359) > 0.45 ? 1 : -1;
            }
          }
        },
      },
    ],
  });

  return assets;
}

runPixeloramaPainter(buildAssets(), "hcmue-zone1-life").catch((err) => {
  console.error("PIXELORAMA_MCP_ERROR:", err.message || err);
  process.exit(1);
});
