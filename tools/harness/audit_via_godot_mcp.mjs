#!/usr/bin/env node
import path from "node:path";
import { McpStdioClient, REPO_ROOT } from "../lib/mcp_stdio_client.mjs";

const MCP_BIN = path.join(REPO_ROOT, "tools/external/godot-mcp/build/index.js");
const PROJECT_DIR = path.join(REPO_ROOT, "game");
const DEBUG_CAPTURE_WAIT_MS = 4000;

async function main() {
  const mcp = new McpStdioClient(
    "node",
    [MCP_BIN],
    { GODOT_PATH: process.env.GODOT_PATH || "godot" },
    "hcmue-godot-auditor"
  );
  try {
    await mcp.init();

    const ver = await mcp.callTool("get_godot_version", {});
    console.log("=== GODOT_MCP get_godot_version ===");
    console.log(ver.text);

    const info = await mcp.callTool("get_project_info", { projectPath: PROJECT_DIR });
    console.log("=== GODOT_MCP get_project_info ===");
    console.log(info.text);

    const runRes = await mcp.callTool("run_project", {
      projectPath: PROJECT_DIR,
      scene: "scenes/world/CampusWorld.tscn",
    });
    console.log("=== GODOT_MCP run_project ===");
    console.log(runRes.text);

    await new Promise((r) => setTimeout(r, DEBUG_CAPTURE_WAIT_MS));

    const dbg = await mcp.callTool("get_debug_output", {});
    console.log("=== GODOT_MCP get_debug_output ===");
    console.log(dbg.text);

    const stopRes = await mcp.callTool("stop_project", {});
    console.log("=== GODOT_MCP stop_project ===");
    console.log(stopRes.text);

    const parsedStop = JSON.parse(stopRes.text);
    const nonEmptyErrors = (parsedStop.finalErrors || []).filter((e) => String(e).trim() !== "");
    if (nonEmptyErrors.length > 0) {
      throw new Error(`Godot MCP audit reported ${nonEmptyErrors.length} error/warning line(s)`);
    }
  } finally {
    mcp.close();
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
