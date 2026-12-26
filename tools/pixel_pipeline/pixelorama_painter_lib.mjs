import fs from "node:fs";
import path from "node:path";
import { McpStdioClient, REPO_ROOT } from "../lib/mcp_stdio_client.mjs";

export const MCP_BIN = path.join(REPO_ROOT, "tools/external/Pixelorama-MCP/mcp-server/dist/index.js");
export const OUT_SPRITES = path.join(REPO_ROOT, "game/assets/sprites");
export const OUT_PXO = path.join(REPO_ROOT, "tools/pixel_pipeline/pxo");
const PIXEL_LAYER_TYPE = 0;
const MAX_PIXELS_PER_CALL = 12000;
const FLAT_STRIDE = 3;
const DEFAULT_BRIDGE_URL = "http://127.0.0.1:7373";

export class GridCanvas {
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

export async function paintAsset(mcp, { name, relOut, w, h, layers }) {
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

export async function runPixeloramaPainter(assets, clientName = "hcmue-pixelorama-painter") {
  fs.mkdirSync(OUT_PXO, { recursive: true });
  const mcp = new McpStdioClient(
    "node",
    ["--max-old-space-size=4096", MCP_BIN],
    {
      PIX_MCP_BRIDGE_URL: process.env.PIX_MCP_BRIDGE_URL || DEFAULT_BRIDGE_URL,
      PIXELORAMA_MCP_ALLOWED_DIRS: REPO_ROOT,
    },
    clientName
  );
  try {
    await mcp.init();
    for (const asset of assets) {
      await paintAsset(mcp, asset);
    }
    console.log(`SUCCESS: Painted & exported ${assets.length} assets via Pixelorama MCP!`);
  } finally {
    mcp.close();
  }
}
