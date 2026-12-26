#!/usr/bin/env node
import { runPixeloramaPainter } from "./pixelorama_painter_lib.mjs";

function drawCreamPlaster(g, w, h, seed) {
  const ramp = ["#C9B190", "#DAC4A4", "#EAD7B9", "#F6EBDA"];
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const n = g.hash(Math.floor(x / 3), Math.floor(y / 3), seed);
      const lift = y < 18 ? 0.12 : (y > h - 16 ? -0.14 : 0.0);
      const idx = Math.max(0, Math.min(3, Math.floor((n + lift) * 3.6)));
      g.px(x, y, ramp[idx]);
    }
  }
}

function drawGlassPane(g, x0, y0, rw, rh, seed) {
  const dark = "#1E4C4A";
  const mid = "#2D6F66";
  const lit = "#469487";
  const hi = "#78C2B2";
  for (let y = y0; y < y0 + rh; y++) {
    for (let x = x0; x < x0 + rw; x++) {
      const diag = (x - x0) + (y - y0);
      let col = mid;
      if (y < y0 + 3) col = dark;
      else if (diag % 18 >= 4 && diag % 18 <= 6) col = hi;
      else if (diag % 18 >= 7 && diag % 18 <= 10) col = lit;
      else if (g.hash(x, y, seed) < 0.2) col = dark;
      g.px(x, y, col);
    }
  }
}

function buildAssets() {
  const assets = [];

  assets.push({
    name: "wall_block_a_column_v2",
    relOut: "buildings_v2/wall_block_a_column_v2",
    w: 64,
    h: 128,
    layers: [
      {
        name: "FlutedShaft",
        draw: (g) => {
          const fluteCols = ["#9E8C7A", "#C4AE92", "#E2CEB0", "#F8EEDC", "#FFF8EC", "#E8D5B7", "#C6B094", "#A4917E"];
          for (let y = 0; y < 128; y++) {
            for (let x = 0; x < 64; x++) {
              const fIdx = x % 8;
              let col = fluteCols[fIdx];
              const grain = g.hash(Math.floor(x / 2), Math.floor(y / 4), 17);
              if (fIdx === 0 && grain > 0.65) col = "#877568";
              if (fIdx === 4 && grain < 0.25) col = "#F3E4CC";
              g.px(x, y, col);
            }
          }
        },
      },
      {
        name: "SubtleStoneGrain",
        draw: (g) => {
          for (let y = 0; y < 128; y++) {
            for (let x = 0; x < 64; x++) {
              const n = g.hash(x, y, 41);
              if (n > 0.94 && x % 8 >= 2 && x % 8 <= 5) {
                g.px(x, y, "#FFF9EE");
              } else if (n < 0.05 && (x % 8 === 0 || x % 8 === 7)) {
                g.px(x, y, "#75665E");
              }
            }
          }
        },
      },
    ],
  });

  assets.push({
    name: "stairs_block_a_grand_v2",
    relOut: "buildings_v2/stairs_block_a_grand_v2",
    w: 652,
    h: 238,
    layers: [
      {
        name: "GraniteSteps",
        draw: (g) => {
          const stepH = 14;
          const treadCols = ["#E7D6BA", "#DFCAAA", "#D4BC9A", "#CBB28E"];
          const riserCols = ["#9B856E", "#8A7460", "#7A6554"];
          for (let y = 0; y < 238; y++) {
            const localY = y % stepH;
            const stepIdx = Math.floor(y / stepH);
            for (let x = 0; x < 652; x++) {
              const tileX = Math.floor((x + (stepIdx % 2) * 14) / 28);
              const isJoint = (x + (stepIdx % 2) * 14) % 28 === 0;
              if (localY === 0) {
                g.px(x, y, "#FFF6E5");
              } else if (localY === 1) {
                g.px(x, y, "#F2E4CB");
              } else if (localY < 9) {
                const n = g.hash(tileX, stepIdx, 31) * 0.5 + g.hash(Math.floor(x / 3), Math.floor(y / 2), 37) * 0.5;
                g.px(x, y, isJoint ? "#A9937B" : treadCols[Math.min(3, Math.floor(n * 4))]);
              } else if (localY === 9) {
                g.px(x, y, "#5B4A4A");
              } else if (localY === 13) {
                g.px(x, y, "#4B3E44");
              } else {
                const n = g.hash(Math.floor(x / 4), stepIdx, 43);
                g.px(x, y, isJoint ? "#64534D" : riserCols[Math.min(2, Math.floor(n * 3))]);
              }
            }
          }
        },
      },
      {
        name: "FourRedRunners",
        draw: (g) => {
          const stepH = 14;
          const runners = [
            [72, 146],
            [218, 292],
            [360, 434],
            [506, 580],
          ];
          for (const [rx0, rx1] of runners) {
            for (let y = 0; y < 238; y++) {
              const localY = y % stepH;
              const isRiser = localY >= 9;
              for (let x = rx0; x < rx1; x++) {
                const distEdge = Math.min(x - rx0, rx1 - 1 - x);
                let col;
                if (distEdge === 0) {
                  col = isRiser ? "#451A22" : "#612128";
                } else if (distEdge >= 1 && distEdge <= 3) {
                  col = isRiser ? "#9B7632" : (localY <= 1 ? "#F9DF8B" : "#DFB456");
                } else if (distEdge === 4) {
                  col = isRiser ? "#5C1E26" : "#80292F";
                } else {
                  const weave = ((x + y) & 1) === 0;
                  if (localY === 0) col = "#E26658";
                  else if (localY === 1) col = "#D45248";
                  else if (isRiser) col = weave ? "#7B2229" : "#6C1D24";
                  else col = weave ? "#BE3B37" : "#AE3332";
                }
                g.px(x, y, col);
              }
            }
          }
        },
      },
      {
        name: "SideBorderTrim",
        draw: (g) => {
          for (let y = 0; y < 238; y++) {
            const localY = y % 14;
            const col = localY >= 9 ? "#66585A" : "#B8A58C";
            for (let i = 0; i < 6; i++) {
              g.px(i, y, i === 0 ? "#3B344B" : col);
              g.px(651 - i, y, i === 0 ? "#3B344B" : col);
            }
          }
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_a_lobby_glass_v2",
    relOut: "buildings_v2/wall_block_a_lobby_glass_v2",
    w: 256,
    h: 112,
    layers: [
      {
        name: "CreamFacade",
        draw: (g) => {
          drawCreamPlaster(g, 256, 112, 61);
          g.rect(0, 0, 256, 4, "#FFF7E8");
          g.rect(0, 4, 256, 4, "#DFC9A8");
          g.rect(0, 8, 256, 2, "#8B7462");
          g.rect(0, 10, 256, 2, "#544757");
          g.rect(0, 104, 256, 3, "#A9927A");
          g.rect(0, 107, 256, 5, "#6D5E64");
        },
      },
      {
        name: "Pilasters",
        draw: (g) => {
          for (const px of [0, 82, 168, 248]) {
            const pw = px === 0 || px === 248 ? 8 : 6;
            g.rect(px, 10, pw, 94, "#EEDCC0");
            g.rect(px, 10, 1, 94, "#FFF8EC");
            g.rect(px + pw - 1, 10, 1, 94, "#9A836E");
            g.rect(px + 2, 14, Math.max(1, pw - 4), 86, "#DEC8A7");
          }
        },
      },
      {
        name: "ThreeGrandDoors",
        draw: (g) => {
          const bays = [
            [14, 76],
            [94, 162],
            [180, 242],
          ];
          for (let bi = 0; bi < bays.length; bi++) {
            const [bx0, bx1] = bays[bi];
            const bw = bx1 - bx0;
            const midX = Math.floor((bx0 + bx1) / 2);
            g.rect(bx0 - 2, 16, bw + 4, 92, "#3B344B");
            g.rect(bx0 - 1, 17, bw + 2, 91, "#59556B");
            g.rect(bx0, 18, bw, 90, "#2C3144");
            drawGlassPane(g, bx0 + 2, 20, bw - 4, 18, 70 + bi);
            g.rect(bx0, 38, bw, 4, "#4C4B60");
            g.rect(bx0, 41, bw, 1, "#2A2B3C");
            drawGlassPane(g, bx0 + 3, 44, midX - bx0 - 5, 42, 80 + bi);
            drawGlassPane(g, midX + 2, 44, bx1 - midX - 5, 42, 90 + bi);
            g.rect(bx0 + 3, 86, midX - bx0 - 5, 20, "#464C5E");
            g.rect(midX + 2, 86, bx1 - midX - 5, 20, "#464C5E");
            g.rect(bx0 + 5, 89, midX - bx0 - 9, 14, "#5C6376");
            g.rect(midX + 4, 89, bx1 - midX - 9, 14, "#5C6376");
            g.rect(midX - 1, 42, 2, 66, "#2A2B3C");
            g.rect(midX - 4, 68, 2, 10, "#E4C882");
            g.rect(midX + 2, 68, 2, 10, "#E4C882");
            g.rect(bx0 - 2, 15, bw + 4, 2, "#FFF7E8");
          }
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_a_balustrade_v2",
    relOut: "buildings_v2/wall_block_a_balustrade_v2",
    w: 128,
    h: 48,
    layers: [
      {
        name: "Rails",
        draw: (g) => {
          g.rect(0, 0, 128, 2, "#3B344B");
          g.rect(0, 2, 128, 2, "#FFF8EC");
          g.rect(0, 4, 128, 3, "#EBD8BA");
          g.rect(0, 7, 128, 2, "#B49D82");
          g.rect(0, 9, 128, 1, "#4C4054");

          g.rect(0, 38, 128, 1, "#5A4D5E");
          g.rect(0, 39, 128, 2, "#FFF7E8");
          g.rect(0, 41, 128, 5, "#D9C2A2");
          g.rect(0, 46, 128, 2, "#4B3F52");
        },
      },
      {
        name: "TurnedBalusters",
        draw: (g) => {
          for (let bx = 6; bx < 128; bx += 16) {
            g.rect(bx - 1, 10, 6, 28, "#3B344B");
            g.rect(bx, 10, 4, 4, "#EAD7B8");
            g.rect(bx + 1, 14, 2, 5, "#F7ECDA");
            g.rect(bx - 1, 19, 6, 10, "#3B344B");
            g.rect(bx, 20, 4, 8, "#F4E5CA");
            g.rect(bx, 20, 2, 8, "#FFF8EC");
            g.rect(bx + 3, 20, 1, 8, "#B49C82");
            g.rect(bx + 1, 29, 2, 5, "#DEC8A7");
            g.rect(bx, 34, 4, 4, "#CDB595");
          }
          for (const px of [0, 124]) {
            g.rect(px, 2, 4, 44, "#EEDCC0");
            g.rect(px, 2, 1, 44, "#3B344B");
            g.rect(px + 3, 2, 1, 44, "#3B344B");
          }
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_a_mint_classroom_v2",
    relOut: "buildings_v2/wall_block_a_mint_classroom_v2",
    w: 128,
    h: 112,
    layers: [
      {
        name: "MintPlasterAndDado",
        draw: (g) => {
          const upper = ["#DAE5DC", "#E4EEE5", "#EDF5EC"];
          const dado = ["#7D9E92", "#8DAE9F", "#9BBAA9"];
          for (let y = 0; y < 112; y++) {
            for (let x = 0; x < 128; x++) {
              const n = g.hash(Math.floor(x / 3), Math.floor(y / 3), 101);
              if (y < 68) {
                g.px(x, y, upper[Math.min(2, Math.floor(n * 3))]);
              } else if (y < 104) {
                g.px(x, y, dado[Math.min(2, Math.floor(n * 3))]);
              } else {
                g.px(x, y, y === 104 ? "#4E5C5E" : "#677276");
              }
            }
          }
          g.rect(0, 0, 128, 4, "#C7D2CA");
          g.rect(0, 67, 128, 2, "#5E7B73");
          g.rect(0, 69, 128, 1, "#B5CEC2");
        },
      },
      {
        name: "DoorAndCorridorWindow",
        draw: (g) => {
          g.rect(12, 22, 38, 86, "#3B344B");
          g.rect(14, 24, 34, 14, "#4C6A68");
          for (let ly = 26; ly < 36; ly += 3) {
            g.rect(16, ly, 30, 1, "#9CC4BC");
          }
          g.rect(14, 40, 34, 68, "#8F5F3E");
          g.rect(16, 42, 14, 64, "#A7734D");
          g.rect(32, 42, 14, 64, "#9D6B46");
          g.rect(18, 46, 10, 26, "#B9855C");
          g.rect(34, 46, 10, 26, "#AF7B53");
          g.rect(28, 72, 2, 6, "#E2C379");
          g.rect(32, 72, 2, 6, "#E2C379");

          g.rect(64, 24, 52, 44, "#3B344B");
          g.rect(66, 26, 48, 40, "#CBD6D4");
          drawGlassPane(g, 68, 28, 20, 36, 111);
          drawGlassPane(g, 92, 28, 20, 36, 112);
          g.rect(64, 68, 52, 3, "#EDF5EC");
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_a_it_center_v2",
    relOut: "buildings_v2/wall_block_a_it_center_v2",
    w: 256,
    h: 112,
    layers: [
      {
        name: "WallBase",
        draw: (g) => {
          drawCreamPlaster(g, 256, 112, 121);
          g.rect(0, 104, 256, 8, "#5F6670");
          g.rect(0, 103, 256, 1, "#3B344B");
        },
      },
      {
        name: "BlueSignboard",
        draw: (g) => {
          g.rect(10, 8, 236, 24, "#243452");
          g.rect(12, 10, 232, 20, "#2D5996");
          g.rect(12, 10, 232, 2, "#5182C0");
          g.rect(12, 28, 232, 2, "#1F3F6E");
          for (let tx = 26; tx < 228; tx += 7) {
            if (tx === 68 || tx === 117 || tx === 166) continue;
            g.rect(tx, 15, 5, 6, "#F7EBD2");
            g.rect(tx + 1, 22, 3, 2, "#E8C366");
          }
          g.rect(18, 25, 220, 1, "#E8C366");
        },
      },
      {
        name: "GlassStorefront",
        draw: (g) => {
          g.rect(12, 36, 232, 70, "#333A4D");
          g.rect(14, 38, 228, 68, "#4A5468");
          const panes = [
            [18, 42, 48, 58],
            [70, 42, 48, 58],
            [124, 42, 36, 64],
            [164, 42, 36, 64],
            [204, 42, 34, 58],
          ];
          for (let i = 0; i < panes.length; i++) {
            const [x, y, rw, rh] = panes[i];
            drawGlassPane(g, x, y, rw, rh, 130 + i);
            g.rect(x + 4, y + 28, rw - 8, 3, "#365B63");
          }
          g.rect(157, 72, 2, 10, "#E7CD88");
          g.rect(165, 72, 2, 10, "#E7CD88");
          g.rect(206, 46, 16, 9, "#2D5996");
          g.rect(208, 49, 12, 3, "#FFF6E5");
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_a_agribank_v2",
    relOut: "buildings_v2/wall_block_a_agribank_v2",
    w: 256,
    h: 112,
    layers: [
      {
        name: "WallBase",
        draw: (g) => {
          drawCreamPlaster(g, 256, 112, 141);
          g.rect(0, 104, 256, 8, "#5D5760");
          g.rect(0, 103, 256, 1, "#3B344B");
        },
      },
      {
        name: "BurgundySignboard",
        draw: (g) => {
          g.rect(10, 8, 236, 24, "#421622");
          g.rect(12, 10, 232, 20, "#942136");
          g.rect(12, 10, 232, 2, "#BD364D");
          g.rect(12, 28, 232, 2, "#6E1828");
          g.rect(20, 13, 14, 14, "#D7A94E");
          g.rect(22, 15, 10, 10, "#7C1C2D");
          g.rect(25, 17, 4, 6, "#F5DF8C");
          for (let tx = 44; tx < 224; tx += 9) {
            if (tx === 125) continue;
            g.rect(tx, 15, 6, 7, "#F7EBD2");
          }
          g.rect(44, 24, 180, 2, "#E4BD62");
        },
      },
      {
        name: "OfficeAndATM",
        draw: (g) => {
          g.rect(12, 36, 152, 70, "#353345");
          g.rect(14, 38, 148, 68, "#4E4D5F");
          drawGlassPane(g, 18, 42, 44, 58, 151);
          drawGlassPane(g, 66, 42, 44, 64, 152);
          drawGlassPane(g, 114, 42, 44, 58, 153);
          g.rect(104, 72, 2, 10, "#E7CD88");

          g.rect(172, 36, 72, 70, "#4A1C28");
          g.rect(176, 40, 64, 64, "#852134");
          g.rect(184, 48, 48, 52, "#CFD5DC");
          g.rect(188, 52, 40, 20, "#295968");
          g.rect(190, 54, 36, 16, "#58A6B8");
          g.rect(190, 76, 22, 12, "#8F99A6");
          g.rect(216, 76, 12, 6, "#3C4656");
          g.rect(190, 91, 36, 5, "#4E5664");
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_a_elevators_v2",
    relOut: "buildings_v2/wall_block_a_elevators_v2",
    w: 128,
    h: 112,
    layers: [
      {
        name: "MarbleSurround",
        draw: (g) => {
          drawCreamPlaster(g, 128, 112, 161);
          g.rect(0, 105, 128, 7, "#645D64");
        },
      },
      {
        name: "TwinBurgundyPortals",
        draw: (g) => {
          for (const ex of [10, 72]) {
            g.rect(ex, 16, 46, 92, "#461824");
            g.rect(ex + 2, 18, 42, 90, "#8B2436");
            g.rect(ex + 4, 20, 38, 88, "#6A1B2A");
            g.rect(ex + 14, 21, 18, 7, "#242432");
            g.rect(ex + 18, 23, 10, 3, "#F29B4B");
            for (let y = 30; y < 108; y++) {
              for (let x = ex + 6; x < ex + 40; x++) {
                const isSplit = x === ex + 22 || x === ex + 23;
                const shine = ((x - ex) === 12 || (x - ex) === 13 || (x - ex) === 29 || (x - ex) === 30);
                let col = "#9FA9B8";
                if (isSplit) col = "#3B3C4C";
                else if (shine) col = "#CFD8E4";
                else if ((x - ex) < 9 || (x - ex) > 36) col = "#7E8898";
                g.px(x, y, col);
              }
            }
          }
          g.rect(60, 62, 8, 18, "#4A5260");
          g.rect(61, 63, 6, 16, "#C5CFD9");
          g.rect(63, 67, 2, 2, "#E89B4C");
          g.rect(63, 73, 2, 2, "#5EAAD8");
        },
      },
    ],
  });

  assets.push({
    name: "prop_directory_board_v2",
    relOut: "props_v2/prop_directory_board_v2",
    w: 56,
    h: 64,
    layers: [
      {
        name: "FrameAndLegs",
        draw: (g) => {
          g.rect(8, 48, 5, 16, "#323A4E");
          g.rect(9, 48, 2, 15, "#5A6882");
          g.rect(43, 48, 5, 16, "#323A4E");
          g.rect(44, 48, 2, 15, "#5A6882");
          g.rect(6, 61, 9, 3, "#2A3042");
          g.rect(41, 61, 9, 3, "#2A3042");
          g.rect(3, 4, 50, 46, "#2C3448");
          g.rect(5, 6, 46, 42, "#2B5B9A");
          g.rect(5, 6, 46, 2, "#558BC9");
        },
      },
      {
        name: "HeaderAndDirectoryRows",
        draw: (g) => {
          g.rect(10, 9, 6, 5, "#E8C366");
          g.rect(19, 10, 26, 3, "#FFF7E8");
          g.rect(7, 16, 42, 30, "#F4ECDD");
          g.rect(7, 16, 42, 2, "#D5C8B2");
          for (let ry = 20; ry < 44; ry += 5) {
            g.rect(10, ry, 14, 2, "#3F5374");
            g.rect(27, ry, 18, 2, "#6E7A8D");
            if (ry === 20 || ry === 30) {
              g.rect(10, ry, 4, 2, "#B83B3E");
            }
          }
          for (let d = 0; d < 12; d++) {
            g.px(36 + d, 18 + d, "#FFFFFF");
          }
        },
      },
    ],
  });

  assets.push({
    name: "prop_festive_pennants_v2",
    relOut: "props_v2/prop_festive_pennants_v2",
    w: 144,
    h: 32,
    layers: [
      {
        name: "RopeAndFlags",
        draw: (g) => {
          const palette = [
            ["#D94B4B", "#A62E36"],
            ["#F2C54C", "#C5932C"],
            ["#3D7BC0", "#295488"],
            ["#429F6E", "#2C7350"],
            ["#F5E9D0", "#CBB898"],
          ];
          const sagY = (x) => {
            const t = (x - 72) / 72;
            return Math.round(4 + (1 - t * t) * 9);
          };
          for (let x = 0; x < 144; x++) {
            const ry = sagY(x);
            g.px(x, ry, "#3B344B");
            g.px(x, ry + 1, "#5C5169");
          }
          const flagCount = 11;
          const span = 132 / flagCount;
          for (let fi = 0; fi < flagCount; fi++) {
            const x0 = Math.round(6 + fi * span);
            const fw = 10;
            const [lit, shd] = palette[fi % palette.length];
            const topY = sagY(x0 + 5) + 1;
            for (let dy = 0; dy < 12; dy++) {
              const half = Math.max(0, Math.floor(((11 - dy) * fw) / 22));
              const cx = x0 + 5;
              g.px(cx - half - 1, topY + dy, "#3B344B");
              g.px(cx + half + 1, topY + dy, "#3B344B");
              for (let dx = -half; dx <= half; dx++) {
                g.px(cx + dx, topY + dy, dx >= 1 ? shd : lit);
              }
            }
            g.px(x0 + 5, topY + 12, "#3B344B");
          }
        },
      },
    ],
  });

  assets.push({
    name: "prop_potted_urn_v2",
    relOut: "props_v2/prop_potted_urn_v2",
    w: 36,
    h: 46,
    layers: [
      {
        name: "SandstonePot",
        draw: (g) => {
          g.rect(7, 25, 22, 4, "#3B344B");
          g.rect(8, 26, 20, 2, "#F2DEC0");
          for (let y = 29; y < 44; y++) {
            const inset = Math.floor((y - 29) / 5);
            const x0 = 9 + inset;
            const x1 = 27 - inset;
            g.px(x0 - 1, y, "#3B344B");
            g.px(x1, y, "#3B344B");
            for (let x = x0; x < x1; x++) {
              let col = "#CFA173";
              if (x < x0 + 4) col = "#E5BC8C";
              else if (x > x1 - 5) col = "#9A6F4D";
              else if (y === 34 || y === 35) col = "#B7885C";
              g.px(x, y, col);
            }
          }
          g.rect(11, 44, 14, 2, "#3B344B");
        },
      },
      {
        name: "BougainvilleaCrown",
        draw: (g) => {
          g.disc(18, 17, 11.2, "#243A34");
          g.disc(13, 18, 7.6, "#243A34");
          g.disc(23, 18, 7.6, "#243A34");
          g.disc(18, 12, 7.4, "#243A34");

          g.disc(18, 17, 9.8, "#2C6A42");
          g.disc(13, 17, 6.2, "#3B864D");
          g.disc(23, 18, 6.0, "#245739");
          g.disc(17, 12, 6.2, "#4FA254");
          g.disc(14, 12, 3.8, "#7CC664");
          g.disc(20, 14, 3.4, "#67B55C");

          for (const [fx, fy] of [[11, 13], [16, 8], [22, 11], [14, 19], [23, 18], [19, 15]]) {
            g.disc(fx, fy, 2.2, "#C93E72");
            g.px(fx - 1, fy - 1, "#F586AD");
            g.px(fx, fy - 1, "#F586AD");
          }
        },
      },
    ],
  });

  return assets;
}

runPixeloramaPainter(buildAssets(), "hcmue-block-a-polish").catch((err) => {
  console.error("PIXELORAMA_MCP_ERROR:", err.message || err);
  process.exit(1);
});
