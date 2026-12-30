// The first list in a new folder can be empty while the service starts.
// Use the directory-specific API first, then check the same folder in the CLI.
// See https://github.com/anomalyco/opencode/issues/54192
const { spawnSync } = require("node:child_process");
const { stripVTControlCharacters } = require("node:util");
const { setTimeout: delay } = require("node:timers/promises");
const location = process.cwd();
const route = "/api/mcp?location[directory]=" + location;
function query(...args) {
  const r = spawnSync("opencode", args, {
    encoding: "utf8", env: { ...process.env, NO_COLOR: "1" },
    timeout: 7000, killSignal: "SIGKILL", maxBuffer: 2 * 1024 * 1024,
    stdio: ["ignore", "pipe", "pipe"]
  });
  // Avoid exposing other servers' settings or messages during recording.
  return r.status === 0 ? stripVTControlCharacters(r.stdout) : null;
}
function apiState(text) {
  try {
    const data = JSON.parse(text)?.data;
    if (!Array.isArray(data)) return null;
    const entry = data.find(x => x?.name === "rea");
    if (!entry) return "missing";
    const state = entry.status?.status ?? entry.status;
    return typeof state === "string" ? state.toLowerCase() : "unknown";
  } catch { return null; }
}
function listState(text) {
  if (text === null) return null;
  for (const row of text.split(/\r?\n/)) {
    const m = row.trim().match(/^(?:[^\p{L}\p{N}_.-]+\s*)?rea\s+(\S+)/u);
    if (m) return m[1].toLowerCase();
  }
  return "missing";
}
async function check() {
  console.log("Waiting for OpenCode to connect to REA…");
  let seen = false, valid = false, state;
  const end = Date.now() + 30000;
  for (let i = 0; i < 5 && Date.now() < end; i++) {
    const api = apiState(query("api", "GET", route));
    if (api !== "connected") await delay(2000);
    const list = listState(query("mcp", "list"));
    if (list !== null || api !== null) valid = true;
    // Prefer the later, explicit status. An empty list alone is inconclusive.
    state = (list && list !== "missing") ? list : api;
    if (state === "connected") {
      console.log("✓ rea  connected");
      return 0;
    }
    if (state && state !== "missing") seen = true;
    if (["failed","disabled","disconnected","error","needs_auth"].includes(state)) break;
    if (i === 1) console.log("Still checking this folder. Leave this Terminal open.");
    if (api === "connected") await delay(1000);
  }
  if (!valid) {
    console.error("OpenCode did not answer. Check opencode service status in Terminal.");
    return 1;
  }
  if (!seen) return 3;
  const label = ["pending","disabled","disconnected","failed","error","needs_auth"].includes(state)
    ? state : "unconfirmed";
  console.error("REA status: " + label + ". OpenCode has not confirmed a live connection.");
  return 2;
}
check().then(code => { process.exitCode = code; }).catch(() => {
  console.error("Could not check the OpenCode connection.");
  process.exitCode = 1;
});
