#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { McpStdioClient, REPO_ROOT } from "../lib/mcp_stdio_client.mjs";

const MCP_BIN = path.join(REPO_ROOT, "tools/external/Pixelorama-MCP/mcp-server/dist/index.js");
const OUT_SPRITES = path.join(REPO_ROOT, "game/assets/sprites");
const OUT_PXO = path.join(REPO_ROOT, "tools/pixel_pipeline/pxo");
const PIXEL_LAYER_TYPE = 0;
const MAX_PIXELS_PER_CALL = 12000;
const FLAT_STRIDE = 3;

fs.mkdirSync(OUT_PXO, { recursive: true });

class GridCanvas {
  constructor(w, h) {
    this.w = w;
    this.h = h;
    this.data = new Array(w * h).fill(null);
  }
  px(x, y, col) {
    const ix = Math.floor(x);
    const iy = Math.floor(y);
    if (ix >= 0 && ix < this.w && iy >= 0 && iy < this.h) {
      this.data[iy * this.w + ix] = col;
    }
  }
  rect(x, y, rw, rh, col) {
    for (let j = 0; j < rh; j++) {
      for (let i = 0; i < rw; i++) {
        this.px(x + i, y + j, col);
      }
    }
  }
  disc(cx, cy, r, col) {
    const r2 = r * r;
    for (let y = Math.floor(cy - r); y <= Math.ceil(cy + r); y++) {
      for (let x = Math.floor(cx - r); x <= Math.ceil(cx + r); x++) {
        const dx = x - cx;
        const dy = y - cy;
        if (dx * dx + dy * dy <= r2) this.px(x, y, col);
      }
    }
  }
  hash(x, y, seed = 1) {
    let n = (x * 374761393 + y * 668265263 + seed * 1442695041) | 0;
    n = (n ^ (n >> 13)) * 1274126177;
    return ((n ^ (n >> 16)) >>> 0) / 4294967295;
  }
  toFlatArray() {
    const flat = [];
    for (let y = 0; y < this.h; y++) {
      for (let x = 0; x < this.w; x++) {
        const c = this.data[y * this.w + x];
        if (c !== null) flat.push(x, y, c);
      }
    }
    return flat;
  }
}

async function paintAsset(mcp, { name, relOut, w, h, layers }) {
  const opts = { failOnCrossMark: true };
  await mcp.callTool("create_canvas", { width: w, height: h, name }, opts);
  for (let li = 0; li < layers.length; li++) {
    const layer = layers[li];
    if (li > 0) {
      await mcp.callTool("add_layer", { name: layer.name, type: PIXEL_LAYER_TYPE }, opts);
    }
    const g = new GridCanvas(w, h);
    layer.draw(g);
    const flat = g.toFlatArray();
    const chunkStride = MAX_PIXELS_PER_CALL * FLAT_STRIDE;
    for (let i = 0; i < flat.length; i += chunkStride) {
      await mcp.callTool("draw_pixels_fast", {
        data: flat.slice(i, i + chunkStride),
        layer: li,
      }, opts);
    }
  }
  const outPng = path.join(OUT_SPRITES, `${relOut}_albedo.png`);
  fs.mkdirSync(path.dirname(outPng), { recursive: true });
  await mcp.callTool("export_image", { path: outPng }, opts);
  const outPxo = path.join(OUT_PXO, `${name}.pxo`);
  await mcp.callTool("save_project", { path: outPxo }, opts);
  await mcp.callTool("close_canvas", {}, opts);
  console.log(`PIXELORAMA_MCP_EXPORTED ${relOut}_albedo.png (${w}x${h}, ${layers.length} layers)`);
}

function buildAssets() {
  const assets = [];

  assets.push({
    name: "wall_coping_cream_v2",
    relOut: "buildings_v2/wall_coping_cream_v2",
    w: 64,
    h: 64,
    layers: [
      {
        name: "StoneBase",
        draw: (g) => {
          const ramp = ["#C7AE8B", "#DAC3A0", "#EAD7B8", "#F7ECDA"];
          for (let y = 0; y < 64; y++) {
            for (let x = 0; x < 64; x++) {
              const b = Math.floor(x / 16) + Math.floor(y / 16) * 3;
              const n = g.hash(Math.floor(x / 2), Math.floor(y / 2), 11 + b);
              g.px(x, y, ramp[Math.min(3, Math.floor(n * 4))]);
            }
          }
        },
      },
      {
        name: "BevelAndJoints",
        draw: (g) => {
          for (let y = 0; y < 64; y++) {
            g.px(0, y, "#3B344B");
            g.px(1, y, "#5B4E62");
            g.px(2, y, "#FFF7E8");
            g.px(3, y, "#F7ECDA");
            g.px(61, y, "#A78E70");
            g.px(62, y, "#5B4E62");
            g.px(63, y, "#3B344B");
          }
          for (let y = 0; y < 64; y += 16) {
            for (let x = 2; x < 62; x++) {
              g.px(x, y, "#8F7860");
              g.px(x, (y + 1) % 64, "#FFF6E5");
            }
          }
        },
      },
    ],
  });

  assets.push({
    name: "wall_coping_terracotta_v2",
    relOut: "buildings_v2/wall_coping_terracotta_v2",
    w: 64,
    h: 64,
    layers: [
      {
        name: "BrickCap",
        draw: (g) => {
          const ramp = ["#7E3A30", "#9A4A39", "#B85E45", "#D17A58"];
          for (let y = 0; y < 64; y++) {
            for (let x = 0; x < 64; x++) {
              const n = g.hash(Math.floor(x / 2), Math.floor(y / 2), 23);
              g.px(x, y, ramp[Math.min(3, Math.floor(n * 4))]);
            }
          }
        },
      },
      {
        name: "BrickBevel",
        draw: (g) => {
          for (let y = 0; y < 64; y++) {
            g.px(0, y, "#3B222C");
            g.px(1, y, "#5E2E30");
            g.px(2, y, "#E89A72");
            g.px(3, y, "#D17A58");
            g.px(61, y, "#6C302E");
            g.px(62, y, "#4D252C");
            g.px(63, y, "#3B222C");
          }
          for (let y = 0; y < 64; y += 12) {
            for (let x = 2; x < 62; x++) {
              g.px(x, y, "#5B2A2B");
              g.px(x, (y + 1) % 64, "#DC8A63");
            }
          }
        },
      },
    ],
  });

  assets.push({
    name: "wall_cutaway_cap_v2",
    relOut: "buildings_v2/wall_cutaway_cap_v2",
    w: 64,
    h: 64,
    layers: [
      {
        name: "CutawayCore",
        draw: (g) => {
          for (let y = 0; y < 64; y++) {
            for (let x = 0; x < 64; x++) {
              const diag = (x + y) % 8 === 0;
              const n = g.hash(Math.floor(x / 2), Math.floor(y / 2), 31);
              g.px(x, y, diag ? "#38344D" : n > 0.5 ? "#2B283D" : "#242235");
            }
          }
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_a_terracotta_v2",
    relOut: "buildings_v2/wall_block_a_terracotta_v2",
    w: 128,
    h: 128,
    layers: [
      {
        name: "TerracottaTiles",
        draw: (g) => {
          const ramp = ["#6F302D", "#8B3E34", "#A94F3C", "#C5674B", "#DC835E"];
          for (let y = 0; y < 128; y++) {
            const row = Math.floor(y / 8);
            const py = y % 8;
            const xOff = (row % 2) * 8;
            for (let x = 0; x < 128; x++) {
              const bx = (x + xOff) % 16;
              const tileId = Math.floor((x + xOff) / 16) + row * 17;
              if (y >= 116) {
                const sn = g.hash(Math.floor(x / 2), Math.floor(y / 2), 77);
                g.px(x, y, y === 116 ? "#8A8E9E" : sn > 0.45 ? "#4C5062" : "#3E4254");
              } else if (y < 6) {
                g.px(x, y, y < 3 ? "#F0DEC0" : "#C9B08E");
              } else if (py === 0 || bx === 0) {
                g.px(x, y, "#54272B");
              } else if (py === 1 && bx > 1 && bx < 14) {
                g.px(x, y, ramp[Math.min(4, 3 + (tileId % 2))]);
              } else {
                const n = g.hash(Math.floor(x / 2), Math.floor(y / 2), 40 + (tileId % 5));
                const idx = Math.min(3, Math.floor(n * 3.2) + (tileId % 2));
                g.px(x, y, ramp[idx]);
              }
            }
          }
        },
      },
      {
        name: "GroundVentilation",
        draw: (g) => {
          g.rect(18, 22, 34, 44, "#4A2429");
          g.rect(20, 24, 30, 40, "#2A3346");
          for (let ly = 28; ly < 62; ly += 6) {
            g.rect(22, ly, 26, 2, "#8D9AA8");
            g.rect(22, ly + 2, 26, 1, "#556072");
          }
          g.rect(18, 22, 34, 2, "#E8D5B7");
          g.rect(18, 66, 34, 3, "#D9C19E");
          g.rect(76, 22, 34, 44, "#4A2429");
          g.rect(78, 24, 30, 40, "#2A3346");
          for (let ly = 28; ly < 62; ly += 6) {
            g.rect(80, ly, 26, 2, "#8D9AA8");
            g.rect(80, ly + 2, 26, 1, "#556072");
          }
          g.rect(76, 22, 34, 2, "#E8D5B7");
          g.rect(76, 66, 34, 3, "#D9C19E");
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_a_upper_v2",
    relOut: "buildings_v2/wall_block_a_upper_v2",
    w: 128,
    h: 128,
    layers: [
      {
        name: "CreamPlaster",
        draw: (g) => {
          const ramp = ["#CDB48E", "#DEC7A4", "#EEDBB9", "#FAF0DC"];
          for (let y = 0; y < 128; y++) {
            for (let x = 0; x < 128; x++) {
              const n = g.hash(Math.floor(x / 3), Math.floor(y / 3), 51);
              const idx = Math.min(3, Math.floor(n * 3.5 + (y < 14 ? 0.5 : 0)));
              g.px(x, y, ramp[idx]);
            }
          }
          g.rect(0, 0, 128, 4, "#FFF7E8");
          g.rect(0, 4, 128, 3, "#B59A78");
          g.rect(0, 118, 128, 3, "#FAF0DC");
          g.rect(0, 121, 128, 4, "#C5AA86");
          g.rect(0, 125, 128, 3, "#8D7562");
        },
      },
      {
        name: "PilastersAndGreenWindows",
        draw: (g) => {
          for (const px0 of [0, 58, 118]) {
            g.rect(px0, 7, 10, 111, "#EEDBB9");
            g.rect(px0, 7, 2, 111, "#FFF8EA");
            g.rect(px0 + 8, 7, 2, 111, "#AE9374");
          }
          for (const wx of [16, 74]) {
            g.rect(wx - 2, 18, 40, 6, "#FAF0DC");
            g.rect(wx - 2, 24, 40, 2, "#A88D70");
            g.rect(wx, 26, 36, 72, "#556862");
            g.rect(wx + 2, 28, 32, 68, "#29464A");
            for (let py = 0; py < 66; py++) {
              for (let px_i = 0; px_i < 30; px_i++) {
                const diag = (px_i + py) % 24;
                const col = diag >= 4 && diag <= 8 ? "#7BC2B6" : py < 18 ? "#3A6968" : "#2D5256";
                g.px(wx + 3 + px_i, 29 + py, col);
              }
            }
            g.rect(wx + 2, 46, 32, 3, "#ECE3D0");
            g.rect(wx + 2, 70, 32, 2, "#ECE3D0");
            g.rect(wx + 12, 28, 2, 68, "#ECE3D0");
            g.rect(wx + 23, 28, 2, 68, "#ECE3D0");
            g.rect(wx - 3, 98, 42, 4, "#FFF7E8");
            g.rect(wx - 3, 102, 42, 3, "#9C826A");
          }
        },
      },
    ],
  });

  assets.push({
    name: "wall_block_a_portico_v2",
    relOut: "buildings_v2/wall_block_a_portico_v2",
    w: 384,
    h: 198,
    layers: [
      {
        name: "PedimentWall",
        draw: (g) => {
          const ramp = ["#CEB591", "#DFC8A5", "#EEDBB9", "#FAF0DC"];
          for (let y = 0; y < 198; y++) {
            for (let x = 0; x < 384; x++) {
              const n = g.hash(Math.floor(x / 4), Math.floor(y / 4), 63);
              g.px(x, y, ramp[Math.min(3, Math.floor(n * 3.5))]);
            }
          }
          g.rect(0, 0, 384, 26, "#2A437A");
          g.rect(0, 0, 384, 3, "#F7ECDA");
          g.rect(0, 25, 384, 3, "#E9C05E");
          g.rect(0, 28, 384, 2, "#9D8268");
          for (let tx = 28; tx < 356; tx += 9) {
            if (tx % 45 !== 0) g.rect(tx, 9, 5, 9, "#F7D46B");
          }
        },
      },
      {
        name: "ThreeArchedBays",
        draw: (g) => {
          const bays = [
            { cx: 74, w: 68 },
            { cx: 192, w: 96 },
            { cx: 310, w: 68 },
          ];
          for (const b of bays) {
            const x0 = b.cx - b.w / 2;
            const r = b.w / 2;
            g.rect(x0 - 4, 36, b.w + 8, 28, "#4A5E5B");
            g.rect(x0, 39, b.w, 22, "#35666A");
            for (let mx = x0 + 16; mx < x0 + b.w; mx += 16) g.rect(mx, 39, 2, 22, "#F2E6D0");
            g.rect(x0 - 6, 66, b.w + 12, 4, "#FFF7E8");
            g.rect(x0 - 6, 70, b.w + 12, 2, "#9D8268");

            const archTopY = 78 + Math.round(r * 0.72);
            for (let y = 76; y < 194; y++) {
              for (let x = x0 - 4; x < x0 + b.w + 4; x++) {
                const dx = x - b.cx;
                const dy = (y - archTopY) / 0.72;
                const inArch = y >= archTopY || dx * dx + dy * dy <= (r + 3) * (r + 3);
                const inGlass = y >= archTopY ? x >= x0 && x < x0 + b.w : dx * dx + dy * dy <= (r - 2) * (r - 2);
                if (!inArch) continue;
                if (!inGlass) {
                  g.px(x, y, "#FAF0DC");
                } else {
                  const diag = (x + y) % 26;
                  const gl = diag >= 5 && diag <= 9 ? "#86C9BC" : y > 140 ? "#24434A" : "#356167";
                  g.px(x, y, gl);
                }
              }
            }
            g.rect(x0, archTopY, b.w, 3, "#F2E6D0");
            g.rect(b.cx - 2, archTopY, 4, 194 - archTopY, "#F2E6D0");
            for (let hy = archTopY + 22; hy < 194; hy += 22) {
              g.rect(x0, hy, b.w, 2, "#E4D4BA");
            }
          }
        },
      },
    ],
  });

  assets.push({
    name: "roof_mansard_slate_v2",
    relOut: "buildings_v2/roof_mansard_slate_v2",
    w: 128,
    h: 128,
    layers: [
      {
        name: "SlateShingles",
        draw: (g) => {
          const ramp = ["#22293D", "#2E3750", "#3D4866", "#505E7E"];
          for (let y = 0; y < 128; y++) {
            const row = Math.floor(y / 8);
            const py = y % 8;
            const xOff = (row % 2) * 6;
            for (let x = 0; x < 128; x++) {
              const bx = (x + xOff) % 12;
              const n = g.hash(Math.floor((x + xOff) / 12), row, 89);
              if (y < 5) {
                g.px(x, y, y < 2 ? "#F2E6D2" : "#B5A594");
              } else if (py === 7 || bx === 0) {
                g.px(x, y, "#1A2032");
              } else if (py === 0) {
                g.px(x, y, ramp[3]);
              } else {
                g.px(x, y, ramp[Math.min(3, Math.floor(n * 3) + (py <= 2 ? 1 : 0))]);
              }
            }
          }
        },
      },
      {
        name: "ArchedDormers",
        draw: (g) => {
          for (const dcx of [34, 94]) {
            g.disc(dcx, 56, 15, "#F2E6D2");
            g.rect(dcx - 15, 56, 30, 32, "#E8D6BA");
            g.rect(dcx - 15, 56, 3, 32, "#FFF8EA");
            g.rect(dcx + 12, 56, 3, 32, "#A89278");
            g.disc(dcx, 56, 10, "#243F49");
            g.rect(dcx - 10, 56, 20, 26, "#243F49");
            g.rect(dcx - 1, 46, 2, 36, "#F7ECDA");
            g.rect(dcx - 10, 62, 20, 2, "#F7ECDA");
            g.rect(dcx - 17, 86, 34, 4, "#FFF7E8");
            g.rect(dcx - 17, 90, 34, 3, "#191E30");
          }
        },
      },
    ],
  });

  assets.push({
    name: "prop_gate_pillar_v2",
    relOut: "props_v2/prop_gate_pillar_v2",
    w: 36,
    h: 100,
    layers: [
      {
        name: "GatePillar",
        draw: (g) => {
          g.disc(18, 11, 7, "#FFF6CE");
          g.disc(16, 9, 3, "#FFFFFF");
          g.rect(14, 18, 8, 4, "#4A5266");
          g.rect(3, 22, 30, 6, "#FAF0DC");
          g.rect(5, 28, 26, 4, "#C7AF8E");
          for (let y = 32; y < 86; y++) {
            for (let x = 6; x < 30; x++) {
              const n = g.hash(Math.floor(x / 2), Math.floor(y / 2), 103);
              const col = x < 10 ? "#FFF7E8" : x >= 26 ? "#B59C7C" : n > 0.45 ? "#EEDBB9" : "#DEC6A2";
              g.px(x, y, col);
            }
          }
          g.rect(10, 38, 16, 42, "#D4BC98");
          g.rect(12, 40, 12, 38, "#EBD7B4");
          g.rect(3, 86, 30, 12, "#545B6E");
          g.rect(3, 86, 30, 2, "#8790A6");
          g.rect(3, 96, 30, 2, "#2F3444");
          g.rect(2, 46, 4, 8, "#2F3A52");
          g.rect(30, 46, 4, 8, "#2F3A52");
          g.rect(2, 72, 4, 8, "#2F3A52");
          g.rect(30, 72, 4, 8, "#2F3A52");
        },
      },
    ],
  });

  return assets;
}

async function main() {
  const mcp = new McpStdioClient(
    "node",
    ["--max-old-space-size=4096", MCP_BIN],
    {
      PIX_MCP_BRIDGE_URL: "http://127.0.0.1:7373",
      PIXELORAMA_MCP_ALLOWED_DIRS: REPO_ROOT,
    },
    "hcmue-pixelorama-painter"
  );
  try {
    await mcp.init();
    const assets = buildAssets();
    for (const a of assets) {
      await paintAsset(mcp, a);
    }
    console.log(`SUCCESS: Painted & exported ${assets.length} hero assets via Pixelorama MCP!`);
  } finally {
    mcp.close();
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
