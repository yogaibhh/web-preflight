#!/usr/bin/env node
// Brings a project that already has the pack up to date. The pack's changes go in, yours stay.
//
//   git pull                                    get the newest pack first
//   node update.mjs <project-folder>            update the project
//   node update.mjs <project-folder> --dry-run  only show what would change
//
// It never commits. The project must be in git with nothing uncommitted in the
// files it touches, so "git diff" shows the update and git can undo it.
import { execFileSync, spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const PACK = dirname(fileURLToPath(import.meta.url));
const VERSIONS = ["v3-full", "v2-100x", "v1-basic"]; // on a tie, the first one wins
const STATE = ".web-preflight.json"; // in the project: which pack commit it is on
const ADDITIONS = [".gitignore", ".gitattributes"]; // the installer adds lines to these

// The project's own content, even while it still looks like the pack's starter.
const isYours = (file) => file === "DESIGN.md" || file.startsWith("prompts/");
// The same for one section of a file. The rest of that file does follow the pack.
const YOUR_SECTION = { "AGENTS.md": "## Project rules" };

// A file that is new in the pack is only added when the project uses that part.
// Files that match no part are for everyone. A file in two parts needs both.
const PARTS = [
  { paths: [".github/"], sign: [".github/workflows/pipeline.yml"] },
  { paths: [".gitlab-ci.yml", ".gitlab/", "ci/", "security/"], sign: ["ci/security.gitlab-ci.yml"] },
  { paths: ["Dockerfile.api", "public/", ".env.example"], sign: ["Dockerfile.api", "public/config.js"] },
  { paths: ["promptfooconfig.yaml", "prompts/", "security/garak-rest.json"], sign: ["promptfooconfig.yaml"] },
  { paths: ["CLAUDE.md", ".claude/"], sign: ["CLAUDE.md"] },
  { paths: [".mcp.json"], sign: [".mcp.json"] },
  { paths: [".cursor/"], sign: [".cursor/mcp.json"] },
  { paths: [".gemini/"], sign: [".gemini/settings.json"] },
  { paths: [".codex/"], sign: [".codex/config.toml"] },
  { paths: ["opencode.json"], sign: ["opencode.json"] },
];

class Stop extends Error {}

function git(folder, ...args) {
  return execFileSync("git", ["-c", "core.quotepath=off", "-C", folder, ...args], {
    encoding: "utf8",
    maxBuffer: 256 * 1024 * 1024,
    stdio: ["ignore", "pipe", "pipe"],
  });
}
function gitOrNull(folder, ...args) {
  try {
    return git(folder, ...args).trim();
  } catch {
    return null;
  }
}

// ---------- the pack at a commit ----------

/** The template at a commit: file name -> { sha, mode }. */
function templateAt(commit, version) {
  const prefix = `${version}/template/`;
  const files = new Map();
  for (const line of git(PACK, "ls-tree", "-r", "--full-tree", commit, "--", prefix).split("\n")) {
    const match = /^(\d+) blob (\w+)\t(.+)$/.exec(line);
    if (match) files.set(match[3].slice(prefix.length), { mode: match[1], sha: match[2] });
  }
  return files;
}
const textOf = (entry) => (entry ? git(PACK, "cat-file", "blob", entry.sha) : "");

/**
 * Finds the pack commit an older install came from: the one whose files match
 * the most files in the project. When commits match equally well, the oldest is
 * the safe choice, because then no change of the pack is taken for granted.
 */
function findStart(project) {
  const history = git(
    PACK, "log", "--first-parent", "-m", "--reverse", "--raw", "--no-abbrev", "--no-renames",
    "--format=commit %H", "HEAD", "--", ...VERSIONS.map((v) => `${v}/template`),
  );
  const mine = new Map();
  const shaInProject = (file) => {
    if (!mine.has(file)) mine.set(file, existsSync(join(project, file)) ? blobSha(readText(project, file).text) : null);
    return mine.get(file);
  };
  const matches = Object.fromEntries(VERSIONS.map((v) => [v, new Set()]));
  let best = { count: 0 };
  let commit = null;
  const compare = () => {
    for (const version of VERSIONS) {
      if (commit && matches[version].size > best.count) best = { version, commit, count: matches[version].size };
    }
  };
  for (const line of history.split("\n")) {
    if (line.startsWith("commit ")) {
      compare();
      commit = line.slice(7);
      continue;
    }
    const change = /^:\d+ \d+ \w+ (\w+) \w+\t([^/]+)\/template\/(.+)$/.exec(line);
    if (!change) continue;
    const [, sha, version, file] = change;
    if (sha === shaInProject(file)) matches[version].add(file);
    else matches[version].delete(file);
  }
  compare();
  return best.count ? best : null;
}

/** Where the project stands: { version, commit }. */
function startOf(project) {
  const stateFile = join(project, STATE);
  if (existsSync(stateFile)) {
    let state;
    try {
      state = JSON.parse(readText(project, STATE).text);
    } catch {
      throw new Stop(`${STATE} is not valid JSON. Restore it from git, or delete it to detect the version again.`);
    }
    const known = VERSIONS.includes(state.version) && /^[0-9a-f]{40}$/.test(state.commit ?? "");
    if (known && gitOrNull(PACK, "cat-file", "-t", state.commit) === "commit") return state;
  }
  if (gitOrNull(PACK, "rev-parse", "--is-shallow-repository") === "true") {
    throw new Stop("This copy of the pack has no history to compare with. Run: git fetch --unshallow");
  }
  const found = findStart(project);
  if (!found) throw new Stop("No unchanged file from the pack found here. Is this the right folder? To install the pack, use install-pack.");
  return found;
}

// ---------- text ----------

const toLf = (text) => text.replaceAll("\r\n", "\n");
function readText(folder, file) {
  const raw = readFileSync(join(folder, file), "utf8");
  return { text: toLf(raw), crlf: raw.includes("\r\n") };
}
function blobSha(text) {
  const bytes = Buffer.from(text);
  return createHash("sha1").update(`blob ${bytes.length}\0`).update(bytes).digest("hex");
}
const linesOf = (text) => toLf(text).split("\n").map((line) => line.trim()).filter(Boolean);

/** True when at least half of the pack's lines are still in the file. */
function comesFrom(base, mine) {
  const have = new Set(linesOf(mine));
  const lines = linesOf(base);
  return lines.filter((line) => have.has(line)).length * 2 >= lines.length;
}

/** Where a section starts and ends: from its heading, also "<heading> (more words)", to the next one. */
function sectionOf(text, heading) {
  const start = `\n${text}`.indexOf(`\n${heading}`);
  if (start < 0) return null;
  const next = text.indexOf("\n## ", start + heading.length);
  return { start, end: next < 0 ? text.length : next + 1 };
}
/** The text with its section replaced by the one from another version of the file. */
function withSection(text, heading, from) {
  const here = sectionOf(text, heading);
  const there = sectionOf(from, heading);
  return here && there ? text.slice(0, here.start) + from.slice(there.start, there.end) + text.slice(here.end) : text;
}

/** Three-way merge, the same one "git merge" uses. */
function merge(mine, base, theirs) {
  const folder = mkdtempSync(join(tmpdir(), "web-preflight-"));
  try {
    const paths = { yours: mine, before: base, "web-preflight": theirs };
    for (const [name, text] of Object.entries(paths)) writeFileSync(join(folder, name), text);
    const labels = Object.keys(paths).flatMap((name) => ["-L", name]);
    const result = spawnSync("git", ["merge-file", "-p", ...labels, ...Object.keys(paths)], { cwd: folder, encoding: "utf8" });
    if (result.status === null || result.status > 127) throw new Error(`git merge-file failed: ${result.stderr || result.error}`);
    return { text: result.stdout, conflicts: result.status };
  } finally {
    rmSync(folder, { recursive: true, force: true });
  }
}

// ---------- the update ----------

function plan(project, base, next) {
  const has = (file) => existsSync(join(project, file));
  const uses = (file) =>
    PARTS.filter((part) => part.paths.some((p) => file === p || (p.endsWith("/") && file.startsWith(p))))
      .every((part) => part.sign.some(has));
  const result = { updated: [], merged: [], conflicts: [], added: [], compare: [], removed: [], lines: [], writes: [] };
  const write = (file, text, crlf, mode) => result.writes.push({ file, text: crlf ? text.replaceAll("\n", "\r\n") : text, mode });

  for (const [file, entry] of next) {
    if (ADDITIONS.some((name) => file === `${name}.additions`)) continue;
    const before = base.get(file);
    if (!has(file)) {
      // In the pack since the start but not here: left out or deleted on purpose.
      if (before || !uses(file)) continue;
      result.added.push(file);
      write(file, textOf(entry), false, entry.mode);
      continue;
    }
    if (before?.sha === entry.sha) continue;
    const { text: mine, crlf } = readText(project, file);
    let theirs = textOf(entry);
    let old = textOf(before);
    if (mine === theirs) continue;
    if (isYours(file)) {
      result.compare.push(file);
      continue;
    }
    const section = YOUR_SECTION[file];
    if (section && sectionOf(mine, section)) {
      if (withSection(old, section, theirs) !== old) result.compare.push(`${file}, the part "${section.replace("## ", "")}"`);
      theirs = withSection(theirs, section, mine);
      old = withSection(old, section, mine);
      if (mine === theirs) continue;
    }
    if (before && mine === old) {
      result.updated.push(file);
      write(file, theirs, crlf);
    } else if (!before || !comesFrom(old, mine)) {
      result.compare.push(file);
    } else {
      const merged = merge(mine, old, theirs);
      if (merged.text === mine) continue;
      result[merged.conflicts ? "conflicts" : "merged"].push(file);
      write(file, merged.text, crlf);
    }
  }

  for (const file of base.keys()) if (!next.has(file) && has(file) && !isYours(file)) result.removed.push(file);

  for (const name of ADDITIONS) {
    const source = `${name}.additions`;
    const wanted = (entry) => linesOf(textOf(entry)).filter((line) => !line.startsWith("#"));
    const known = new Set(wanted(base.get(source)));
    const { text, crlf } = has(name) ? readText(project, name) : { text: "", crlf: false };
    const present = new Set(linesOf(text));
    const fresh = wanted(next.get(source)).filter(
      (line) => !known.has(line) && !present.has(line) && !present.has(line.replace(/\/$/, "")),
    );
    if (!fresh.length) continue;
    result.lines.push(`${name}: ${fresh.join(" ")}`);
    write(name, `${text}${text && !text.endsWith("\n") ? "\n" : ""}${fresh.join("\n")}\n`, crlf);
  }
  return result;
}

/** Files where the merge of an earlier update still waits for a choice. */
function unresolved(project) {
  const result = spawnSync("git", ["-C", project, "grep", "-l", "--untracked", "-E", "^<<<<<<< yours"], { encoding: "utf8" });
  return result.status === 0 ? result.stdout.trim().split("\n") : [];
}

/** Refuses when git could not bring a file back after the update. */
function requireClean(project, files) {
  if (gitOrNull(project, "rev-parse", "--is-inside-work-tree") !== "true") {
    throw new Stop("The project is not in git yet. Commit it first, so you can review and undo the update.");
  }
  const existing = files.filter((file) => existsSync(join(project, file)));
  if (!existing.length) return;
  const dirty = git(project, "status", "--porcelain", "--ignored", "--", ...existing).trimEnd();
  if (dirty) throw new Stop(`Commit these files first, so you can undo the update:\n${dirty.replace(/^/gm, "  ")}`);
}

function describe(result, templates, dryRun) {
  const groups = [
    [dryRun ? "Would update (you never changed these):" : "Updated (you never changed these):", result.updated],
    [dryRun ? "Would merge with your changes:" : "Merged with your changes:", result.merged],
    [dryRun ? "Would add:" : "Added:", result.added],
    [dryRun ? "Would add these lines:" : "Added these lines:", result.lines],
    [
      dryRun
        ? "Needs you: the pack changes lines that you changed too:"
        : "Needs you: the pack changed lines that you changed too. Open each file, look for <<<<<<<, and keep what you want:",
      result.conflicts,
    ],
    [`Left alone because it is yours. The pack's version changed, take over what you need from\n${templates}:`, result.compare],
    ["No longer in the pack. Delete these if nothing uses them:", result.removed],
  ];
  for (const [title, files] of groups) if (files.length) console.log(`\n${title}\n${files.map((f) => `  ${f}`).join("\n")}`);
}

function main(args) {
  const dryRun = args.includes("--dry-run");
  const unknown = args.find((arg) => arg.startsWith("-") && arg !== "--dry-run");
  const folders = args.filter((arg) => !arg.startsWith("-"));
  if (unknown || folders.length !== 1) {
    throw new Stop(`${unknown ? `Unknown option: ${unknown}\n` : ""}usage: node update.mjs <project-folder> [--dry-run]`);
  }
  const project = resolve(folders[0]);
  if (!existsSync(project)) throw new Stop(`Project folder not found: ${project}`);
  // Empty at the top of a clone. Do not compare paths: Windows has two names for one folder (RUNNER~1).
  if (gitOrNull(PACK, "rev-parse", "--show-prefix") !== "") {
    throw new Stop("The update compares versions of the pack, so it needs a git clone and not a ZIP:\n  git clone https://github.com/yogaibhh/web-preflight.git");
  }

  const open = unresolved(project);
  if (open.length) throw new Stop(`Finish the last update first. These files still have <<<<<<< in them:\n  ${open.join("\n  ")}`);

  const start = startOf(project);
  const head = git(PACK, "rev-parse", "HEAD").trim();
  const day = git(PACK, "log", "-1", "--format=%cs", "HEAD").trim();
  const short = (commit) => commit.slice(0, 7);
  const result = plan(project, templateAt(start.commit, start.version), templateAt(head, start.version));
  const { writes, ...reports } = result;

  if (!Object.values(reports).some((list) => list.length)) {
    console.log(`Up to date with ${start.version} at ${short(head)} (${day}).`);
    console.log("Newer changes? Run git pull in the pack's folder, then this again.");
    return 0;
  }

  writes.push({ file: STATE, text: `${JSON.stringify({ version: start.version, commit: head }, null, 2)}\n` });
  requireClean(project, writes.map((w) => w.file));

  console.log(`${start.version}: ${short(start.commit)} -> ${short(head)} (${day})`);
  const news = git(PACK, "log", "--no-merges", "--format=%s", `${start.commit}..${head}`, "--", `${start.version}/template`).split("\n").filter(Boolean);
  if (news.length) console.log(`\nNew in the pack:\n${news.map((title) => `  ${title}`).join("\n")}`);
  describe(result, join(PACK, start.version, "template"), dryRun);
  if (dryRun) {
    console.log("\nNothing was written.");
    return 0;
  }

  for (const { file, text, mode } of writes) {
    const target = join(project, file);
    mkdirSync(dirname(target), { recursive: true });
    writeFileSync(target, text, mode === "100755" ? { mode: 0o755 } : undefined);
  }
  console.log(`\nNext: read it with "git diff", then commit it together with ${STATE}.`);
  console.log(`Changed your mind? "git restore ." undoes the edits. Delete the added files by hand.`);
  return result.conflicts.length ? 1 : 0;
}

try {
  process.exitCode = main(process.argv.slice(2));
} catch (error) {
  if (!(error instanceof Stop)) throw error;
  console.error(error.message);
  process.exitCode = 2;
}
