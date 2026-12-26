import { spawn } from "node:child_process";
import path from "node:path";

export const REPO_ROOT = path.resolve(import.meta.dirname, "../..");

export class McpStdioClient {
  constructor(command, args, envExtra = {}, clientName = "hcmue-mcp-client") {
    this.clientName = clientName;
    this.nextId = 1;
    this.pending = new Map();
    this.buf = "";
    this.proc = spawn(command, args, {
      stdio: ["pipe", "pipe", "pipe"],
      env: { ...process.env, ...envExtra },
    });
    this.proc.stdout.setEncoding("utf8");
    this.proc.stdout.on("data", (chunk) => {
      this.buf += chunk;
      let idx;
      while ((idx = this.buf.indexOf("\n")) !== -1) {
        const line = this.buf.slice(0, idx).trim();
        this.buf = this.buf.slice(idx + 1);
        if (!line.startsWith("{")) continue;
        const msg = JSON.parse(line);
        if (msg.id && this.pending.has(msg.id)) {
          const { resolve, reject } = this.pending.get(msg.id);
          this.pending.delete(msg.id);
          if (msg.error) reject(new Error(JSON.stringify(msg.error)));
          else resolve(msg.result);
        }
      }
    });
    this.proc.stderr.setEncoding("utf8");
    this.proc.stderr.on("data", (chunk) => {
      const trimmed = chunk.trim();
      if (trimmed && process.env.MCP_DEBUG_STDERR === "1") {
        process.stderr.write(`[${this.clientName} stderr] ${trimmed}\n`);
      }
    });
  }

  request(method, params = {}) {
    const id = this.nextId++;
    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject });
      this.proc.stdin.write(JSON.stringify({ jsonrpc: "2.0", id, method, params }) + "\n");
    });
  }

  notify(method, params = {}) {
    this.proc.stdin.write(JSON.stringify({ jsonrpc: "2.0", method, params }) + "\n");
  }

  async init() {
    await this.request("initialize", {
      protocolVersion: "2024-11-05",
      capabilities: {},
      clientInfo: { name: this.clientName, version: "1.0" },
    });
    this.notify("notifications/initialized");
  }

  async callTool(name, args = {}, { failOnCrossMark = false } = {}) {
    const res = await this.request("tools/call", { name, arguments: args });
    const text = (res?.content || []).map((c) => c.text).join("\n");
    if (res?.isError || (failOnCrossMark && text.includes("❌"))) {
      throw new Error(`MCP [${name}] failed: ${text || "unknown error"}`);
    }
    return { isError: false, text, raw: res };
  }

  close() {
    try {
      this.proc.stdin.end();
      this.proc.kill("SIGTERM");
    } catch {}
  }
}
