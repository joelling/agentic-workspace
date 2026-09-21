#!/usr/bin/env node
// create-agentic-workspace — scaffold the agentic-workspace framework root.
//
// One bin, two artifacts, and the mode follows the artifact:
//
//   npx -y file:./create-agentic-workspace-<v>.tgz my-project    the PASS-AROUND SNAPSHOT
//       (built by scripts/package-installer; carries payload/framework.tar.gz)
//       → bundled/degit mode: extract the snapshot, fresh git repo, no upstream,
//         no network, no GitHub access needed.
//
//   npm create @joelling/agentic-workspace my-project    the COLLABORATOR PACKAGE
//       (published to npm without a payload)
//       → upstream mode: git-clone the framework repo with YOUR git credentials
//         (works against the private repo), keep it as the `upstream` remote.
//
// Deterministic and choice-free by design: it lays down the framework, composes the
// `discovery` role so `.claude/` (and the /setup command) exist, and hands off to the
// in-agent `/setup` onboarding for every decision that needs judgment (content repos,
// credentials, role choice). See the repo README for the guided journey.
//
// Flags (override the auto-detected mode):
//   --upstream        force clone mode (framework repo kept as `upstream` remote)
//   --degit           force fresh-repo mode (bundled payload, or a network tarball)
//   --ref <ref>       framework tag/branch (clone/network mode; network default:
//                     v<installer version>, falling back to `main`)
//   --repo <o/r>      GitHub repo to fetch/clone from (default: joelling/agentic-workspace)
//   --force           allow scaffolding into a non-empty directory
//   --help            print usage
//
// Test/CI escape hatches (no network): AW_TARBALL=<path.tar.gz> overrides the
// bundled payload for degit mode; AW_GIT_URL=<url> overrides the clone URL.

import { spawnSync } from "node:child_process";
import {
  appendFileSync,
  createWriteStream,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readdirSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { Readable } from "node:stream";
import { pipeline } from "node:stream/promises";
import { fileURLToPath } from "node:url";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
const pkg = require("../package.json");

const DEFAULT_REPO = "joelling/agentic-workspace";
const INITIAL_ROLE = "discovery";

// A snapshot artifact (built by scripts/package-installer) ships the framework
// beside this bin; its presence selects bundled/degit mode by default.
const bundledPayload = fileURLToPath(new URL("../payload/framework.tar.gz", import.meta.url));

const c = {
  bold: (s) => `\x1b[1m${s}\x1b[0m`,
  green: (s) => `\x1b[32m${s}\x1b[0m`,
  yellow: (s) => `\x1b[33m${s}\x1b[0m`,
  red: (s) => `\x1b[31m${s}\x1b[0m`,
  dim: (s) => `\x1b[2m${s}\x1b[0m`,
};

function usage() {
  console.log(`
${c.bold("create-agentic-workspace")} v${pkg.version}

  npx -y file:./create-agentic-workspace-<version>.tgz <directory>   (snapshot you were handed)
  npm create @joelling/agentic-workspace <directory>         (collaborators: clone + upstream)

Scaffolds the agentic-workspace framework into <directory> (default: current
directory), composes the '${INITIAL_ROLE}' role, and tells you to open your CLI
agent there and run /setup. Mode is auto-detected: a bundled snapshot scaffolds
a fresh repo of your own; the npm package clones with 'upstream' kept.

Flags (pass after --):
  --upstream     force clone mode (framework repo kept as 'upstream' remote)
  --degit        force fresh-repo mode (bundled payload or network tarball)
  --ref <ref>    framework tag or branch (clone/network mode)
  --repo <o/r>   source GitHub repo (default: ${DEFAULT_REPO})
  --force        scaffold into a non-empty directory
  --help         this message
`);
}

function fatal(msg, hint) {
  console.error(`\n${c.red("error:")} ${msg}`);
  if (hint) console.error(`  ${c.dim(hint)}`);
  process.exit(1);
}

function run(cmd, args, opts = {}) {
  const res = spawnSync(cmd, args, { stdio: "inherit", ...opts });
  if (res.error) return { ok: false, error: res.error };
  return { ok: res.status === 0, status: res.status };
}

function runQuiet(cmd, args, opts = {}) {
  const res = spawnSync(cmd, args, { encoding: "utf8", ...opts });
  return {
    ok: !res.error && res.status === 0,
    stdout: (res.stdout || "").trim(),
  };
}

// ---- args -----------------------------------------------------------------

const args = process.argv.slice(2);
let target = "";
let mode = ""; // resolved after parsing: flags win, else the artifact decides
let ref = "";
let repo = DEFAULT_REPO;
let force = false;

for (let i = 0; i < args.length; i++) {
  const a = args[i];
  switch (a) {
    case "--": // npm strips this before flags; tolerate it when invoked directly
      break;
    case "--help":
    case "-h":
      usage();
      process.exit(0);
      break;
    case "--upstream":
      mode = "upstream";
      break;
    case "--degit":
      mode = "degit";
      break;
    case "--ref":
      ref = args[++i] || "";
      break;
    case "--repo":
      repo = args[++i] || DEFAULT_REPO;
      break;
    case "--force":
      force = true;
      break;
    default:
      if (a.startsWith("-")) fatal(`unknown flag: ${a}`, "run with --help for usage");
      if (target) fatal(`unexpected extra argument: ${a}`);
      target = a;
  }
}

// Auto-detect: a snapshot artifact (or AW_TARBALL) means fresh-repo mode; the
// payload-less npm package means clone-with-upstream mode.
const hasSnapshot = Boolean(process.env.AW_TARBALL) || existsSync(bundledPayload);
if (!mode) mode = hasSnapshot ? "degit" : "upstream";

// ---- preflight ------------------------------------------------------------

const nodeMajor = Number(process.versions.node.split(".")[0]);
if (nodeMajor < 18) {
  fatal(
    `Node ${process.versions.node} is too old — this tool needs Node 18 or newer.`,
    "On a Mac: brew install node"
  );
}

if (process.platform === "win32") {
  fatal(
    "Native Windows is not supported — the framework is built on the POSIX shell and symlinks.",
    "Use WSL (Windows Subsystem for Linux) and run this command inside your WSL terminal."
  );
}

if (!runQuiet("git", ["--version"]).ok) {
  fatal(
    "git is not installed (or not on your PATH).",
    "On a Mac, run: git --version — and click Install if macOS offers its command-line tools."
  );
}

if (!runQuiet("sh", ["-c", "true"]).ok) {
  fatal("no POSIX shell (sh) found — the framework scripts need one.");
}

if (!runQuiet("tar", ["--version"]).ok) {
  fatal("tar is not installed (or not on your PATH) — needed to unpack the framework.");
}

// ---- target directory -----------------------------------------------------

const targetDir = resolve(process.cwd(), target || ".");
if (existsSync(targetDir)) {
  const entries = readdirSync(targetDir).filter((e) => e !== ".DS_Store");
  if (entries.length > 0 && !force) {
    fatal(
      `${targetDir} is not empty.`,
      "Make an empty folder and run this inside it (mkdir my-project && cd my-project), or pass --force."
    );
  }
} else {
  mkdirSync(targetDir, { recursive: true });
}

console.log(`\n${c.bold("create-agentic-workspace")} v${pkg.version}`);
console.log(
  `  mode:   ${
    mode === "degit"
      ? hasSnapshot
        ? "bundled snapshot → fresh repo (no upstream)"
        : "fresh repo (no upstream)"
      : "clone + upstream remote"
  }`
);
console.log(`  target: ${targetDir}\n`);

// ---- fetch the framework --------------------------------------------------

async function fetchTarball(theRef) {
  const url = `https://codeload.github.com/${repo}/tar.gz/${theRef}`;
  const res = await fetch(url, { redirect: "follow" });
  if (!res.ok) return null;
  const tmp = mkdtempSync(join(tmpdir(), "agentic-ws-"));
  const file = join(tmp, "framework.tar.gz");
  await pipeline(Readable.fromWeb(res.body), createWriteStream(file));
  return file;
}

function extractTarball(file) {
  // Entries are prefixed "<repo>-<ref>/" — strip it; drop the installer and CI
  // machinery (they belong to the framework's own repo, not a scaffold).
  const res = run("tar", [
    "-xzf",
    file,
    "-C",
    targetDir,
    "--strip-components=1",
    "--exclude",
    "*/installer",
    "--exclude",
    "*/installer/*",
    "--exclude",
    "*/.github",
    "--exclude",
    "*/.github/*",
  ]);
  if (!res.ok) fatal("could not unpack the framework tarball.");
}

let resolvedRef = ref || `v${pkg.version}`;

async function scaffoldDegit() {
  let file;
  if (process.env.AW_TARBALL) {
    file = process.env.AW_TARBALL;
    resolvedRef = ref || `local:${file}`;
    console.log(`  using local tarball ${file} ${c.dim("(AW_TARBALL)")}`);
  } else if (existsSync(bundledPayload)) {
    file = bundledPayload;
    // scripts/package-installer stamps the snapshot's ref+sha into the artifact.
    resolvedRef = pkg.awFramework || `snapshot:v${pkg.version}`;
    console.log(`  using the bundled framework snapshot ${c.dim(`(${resolvedRef})`)}`);
  } else {
    console.log(`  downloading ${repo} @ ${resolvedRef} …`);
    file = await fetchTarball(resolvedRef);
    if (!file && !ref) {
      console.log(
        `  ${c.yellow("note:")} tag ${resolvedRef} not found — falling back to the main branch`
      );
      resolvedRef = "main";
      file = await fetchTarball(resolvedRef);
    }
    if (!file) {
      fatal(
        `could not download ${repo} @ ${resolvedRef}.`,
        "Check your internet connection, or pass --ref <branch-or-tag>."
      );
    }
  }
  extractTarball(file);

  writeFileSync(join(targetDir, ".framework-version"), `${resolvedRef}\n`);

  // A fresh, private-by-default repo of the user's own — the installer is the
  // one sanctioned initialiser (content repos are still cloned, never inited).
  if (!run("git", ["init", "-b", "main"], { cwd: targetDir, stdio: "ignore" }).ok) {
    if (!run("git", ["init"], { cwd: targetDir, stdio: "ignore" }).ok) {
      fatal("git init failed in the new workspace.");
    }
    runQuiet("git", ["symbolic-ref", "HEAD", "refs/heads/main"], { cwd: targetDir });
  }
  run("git", ["add", "-A"], { cwd: targetDir, stdio: "ignore" });

  const identity = runQuiet("git", ["config", "user.email"], { cwd: targetDir });
  if (identity.ok && identity.stdout) {
    run(
      "git",
      ["commit", "-q", "-m", `chore: scaffold agentic-workspace ${resolvedRef}`],
      { cwd: targetDir }
    );
    console.log(`  ${c.green("✓")} new git repo created with an initial commit`);
  } else {
    console.log(
      `  ${c.yellow("note:")} git doesn't know your name/email yet — files are staged but not committed.`
    );
    console.log(`         Fix later with:  git config --global user.name "Your Name"`);
    console.log(`                          git config --global user.email "you@example.com"`);
    console.log(`                          git commit -m "chore: scaffold agentic-workspace ${resolvedRef}"`);
  }
}

function scaffoldUpstream() {
  const url = process.env.AW_GIT_URL || `https://github.com/${repo}.git`;
  console.log(`  cloning ${url} …`);
  // Clone into the (possibly pre-created, empty) target.
  if (!run("git", ["clone", "--quiet", url, targetDir]).ok) {
    fatal(`could not clone ${url}.`, "Check your internet connection and the repo URL.");
  }
  if (ref) {
    if (!run("git", ["checkout", "--quiet", ref], { cwd: targetDir }).ok) {
      fatal(`could not check out ref '${ref}'.`);
    }
  }
  run("git", ["remote", "rename", "origin", "upstream"], { cwd: targetDir, stdio: "ignore" });
  const sha = runQuiet("git", ["rev-parse", "--short", "HEAD"], { cwd: targetDir });
  const branch = runQuiet("git", ["rev-parse", "--abbrev-ref", "HEAD"], { cwd: targetDir });
  resolvedRef =
    ref || (sha.ok ? `${branch.ok ? branch.stdout : "HEAD"}@${sha.stdout}` : "HEAD");
  writeFileSync(join(targetDir, ".framework-version"), `${resolvedRef}\n`);
  // Keep the marker file local-only in clone mode (don't dirty the worktree's status).
  appendFileSync(join(targetDir, ".git", "info", "exclude"), ".framework-version\n");
  console.log(`  ${c.green("✓")} cloned — framework repo kept as the 'upstream' remote`);
}

// ---- go -------------------------------------------------------------------

if (mode === "degit") {
  await scaffoldDegit();
} else {
  scaffoldUpstream();
}

// Compose the initial role so `.claude/` (and the /setup command) exist the
// moment a CLI agent opens the folder. /setup re-composes to the user's choice.
console.log(`  composing the '${INITIAL_ROLE}' role …`);
const compose = spawnSync("sh", ["scripts/harness", "use", INITIAL_ROLE], {
  cwd: targetDir,
  stdio: "pipe",
  encoding: "utf8",
});
if (compose.status !== 0) {
  fatal(
    `could not compose the initial role (scripts/harness use ${INITIAL_ROLE} failed).`,
    (compose.stderr || compose.stdout || "").trim() ||
      `Try running it yourself:  cd ${targetDir} && scripts/harness use ${INITIAL_ROLE}`
  );
}
console.log(`  ${c.green("✓")} '${INITIAL_ROLE}' role composed (.claude/ + CLAUDE.md ready)`);

// ---- next steps -----------------------------------------------------------

// Scaffolded in place (no directory argument) there is nowhere to cd to — the
// install page has people make the folder and enter it before running this, so
// offering `cd .` would just be a step that does nothing.
const steps = [];
if (target && target !== ".") steps.push(c.bold(`cd ${target}`));
steps.push(`Open your CLI agent here — e.g. run ${c.bold("claude")} (Claude Code)`);
steps.push(
  `Type ${c.bold("/setup")} and follow along — it connects your content repos,
     credentials, and picks your starting role.`
);

console.log(`
${c.green("Done!")} Your agentic workspace is ready at ${c.bold(targetDir)}

Next steps:

${steps.map((s, i) => `  ${i + 1}. ${s}`).join("\n")}

${c.dim(`Framework: ${repo} @ ${resolvedRef} · docs: README.md · health check: scripts/doctor`)}
`);
