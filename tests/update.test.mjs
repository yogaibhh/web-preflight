// Tests update.mjs on a small made-up pack, then on every version in the real pack's history.
//   node --test tests/update.test.mjs
import assert from "node:assert/strict";
import { execFileSync, spawnSync } from "node:child_process";
import { cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, statSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { after, test } from "node:test";
import { fileURLToPath } from "node:url";

const REPO = join(dirname(fileURLToPath(import.meta.url)), "..");
const work = mkdtempSync(join(tmpdir(), "update-test-"));
after(() => rmSync(work, { recursive: true, force: true, maxRetries: 5 }));

const env = { ...process.env, GIT_CONFIG_GLOBAL: join(work, "gitconfig"), GIT_CONFIG_NOSYSTEM: "1" };
writeFileSync(env.GIT_CONFIG_GLOBAL, "[user]\nname = Test\nemail = test@example.com\n[init]\ndefaultBranch = main\n[core]\nautocrlf = false\n");

const git = (folder, ...args) => execFileSync("git", ["-C", folder, ...args], { encoding: "utf8", env, stdio: ["ignore", "pipe", "pipe"] });
const write = (folder, files) => {
  for (const [file, text] of Object.entries(files)) {
    mkdirSync(dirname(join(folder, file)), { recursive: true });
    if (text === null) rmSync(join(folder, file));
    else writeFileSync(join(folder, file), text);
  }
};
const commit = (folder, files = {}, title = "change") => {
  write(folder, files);
  git(folder, "add", "-A");
  git(folder, "commit", "-qm", title);
  return git(folder, "rev-parse", "HEAD").trim();
};
const repo = (name, files) => {
  const folder = join(work, name);
  mkdirSync(folder, { recursive: true });
  git(folder, "init", "-q");
  commit(folder, files, "start");
  return folder;
};
const read = (folder, file) => readFileSync(join(folder, file), "utf8");
const update = (pack, project, ...flags) => {
  const run = spawnSync(process.execPath, [join(pack, "update.mjs"), project, ...flags], { encoding: "utf8", env });
  return { code: run.status, out: run.stdout + run.stderr };
};

const template = (files, version = "v3-full") => Object.fromEntries(Object.entries(files).map(([f, text]) => [`${version}/template/${f}`, text]));
const lines = (...items) => `${items.join("\n")}\n`;
const RULES = (work_, rules, release) => lines("# Rules", "", "## Work order", ...work_, "", "## Project rules (adapt)", ...rules, "", "## Release", ...release);
const FIRST = {
  "AGENTS.md": RULES(["1. Plan", "2. Code", "3. Look"], ["- Language: Indonesian", "- No secrets"], ["- Ask first"]),
  "DESIGN.md": lines("# Design", "green"),
  "CLAUDE.md": lines("@AGENTS.md"),
  "Dockerfile": lines("FROM node:22", "RUN npm ci", "RUN npm run build", "USER 101"),
  "nginx/default.conf": lines("listen 8080;", "gzip on;", "expires 1y;", "root /app;"),
  ".github/workflows/pipeline.yml": lines("name: Pipeline", "scan: 1.0", "build: yes"),
  ".mwgrc": lines("{}"),
  "old.txt": lines("bye"),
  ".gitignore.additions": lines("# comment", ".env", "dist/"),
};
const SECOND = {
  "AGENTS.md": RULES(["1. Plan", "2. Code", "3. Look twice"], ["- Language: TODO", "- No secrets"], ["- Ask first"]),
  "DESIGN.md": lines("# Design", "neutral"),
  "Dockerfile": lines("FROM node:24", "RUN npm ci", "RUN npm run build", "USER 101"),
  "nginx/default.conf": lines("listen 8080;", "gzip on;", "expires 1y;", "root /srv;"),
  ".github/workflows/pipeline.yml": lines("name: Pipeline", "scan: 2.0", "build: yes"),
  ".github/scripts/deploy.sh": lines("#!/bin/sh", "echo deploy"),
  "ci/deploy.gitlab-ci.yml": lines("deploy: gitlab"),
  "public/config.js": lines("window.x = 1"),
  "old.txt": null,
  ".gitignore.additions": lines("# comment", ".env", "dist/", "zap-*.html"),
};
let count = 0;
/** A made-up pack at its first version, and a project that installed it. */
function setup(changes = {}, { first = FIRST } = {}) {
  const id = ++count;
  const pack = repo(`pack-${id}`, { ...template(first), "README.md": "pack\n" });
  cpSync(join(REPO, "update.mjs"), join(pack, "update.mjs"));
  commit(pack, {}, "Add the updater");
  const { ".gitignore.additions": _, ...files } = first;
  const project = repo(`project ${id}`, { ...files, ".gitignore": lines("node_modules", ".env", "dist/") });
  if (Object.keys(changes).length) commit(project, changes);
  return { pack, project };
}
const release = (pack, files = SECOND, title = "Second version") => {
  write(pack, template(files));
  git(pack, "add", "-A");
  if (files[".github/scripts/deploy.sh"]) git(pack, "update-index", "--chmod=+x", "v3-full/template/.github/scripts/deploy.sh");
  git(pack, "commit", "-qm", title);
  return git(pack, "rev-parse", "HEAD").trim();
};

test("updates unchanged files, adds new ones for parts in use, and records the version", () => {
  const { pack, project } = setup();
  const head = release(pack);
  const { code, out } = update(pack, project);
  assert.equal(code, 0, out);
  assert.equal(read(project, "Dockerfile"), SECOND.Dockerfile);
  assert.equal(read(project, ".github/workflows/pipeline.yml"), SECOND[".github/workflows/pipeline.yml"]);
  assert.equal(read(project, ".github/scripts/deploy.sh"), SECOND[".github/scripts/deploy.sh"]);
  if (process.platform !== "win32") assert.ok(statSync(join(project, ".github/scripts/deploy.sh")).mode & 0o100, "the script can be run");
  assert.ok(!existsSync(join(project, "ci")), "no GitLab files in a GitHub project");
  assert.ok(!existsSync(join(project, "public")), "no API files in an app without an API");
  assert.deepEqual(JSON.parse(read(project, ".web-preflight.json")), { version: "v3-full", commit: head });
  assert.match(out, /Second version/);
  assert.equal(git(project, "log", "--oneline").trim().split("\n").length, 1, "the update does not commit");
});

test("keeps the design and the project rules, also when they still look like the starter", () => {
  const { pack, project } = setup();
  release(pack);
  const { out } = update(pack, project);
  assert.equal(read(project, "DESIGN.md"), FIRST["DESIGN.md"]);
  assert.match(read(project, "AGENTS.md"), /3\. Look twice/);
  assert.match(read(project, "AGENTS.md"), /- Language: Indonesian/);
  assert.doesNotMatch(read(project, "AGENTS.md"), /TODO/);
  assert.match(out, /Left alone[^]*AGENTS\.md, the part "Project rules"[^]*DESIGN\.md/);
});

test("merges when both sides changed different lines", () => {
  const { pack, project } = setup({ Dockerfile: FIRST.Dockerfile.replace("USER 101", "USER 1000") });
  release(pack);
  const { code, out } = update(pack, project);
  assert.equal(code, 0, out);
  assert.equal(read(project, "Dockerfile"), lines("FROM node:24", "RUN npm ci", "RUN npm run build", "USER 1000"));
  assert.match(out, /Merged with your changes:\n {2}Dockerfile/);
});

test("marks a real conflict, and waits until it is solved", () => {
  const { pack, project } = setup({ Dockerfile: FIRST.Dockerfile.replace("node:22", "node:22-slim") });
  release(pack);
  const first = update(pack, project);
  assert.equal(first.code, 1);
  assert.match(first.out, /Needs you[^]*Dockerfile/);
  assert.match(read(project, "Dockerfile"), /<<<<<<< yours\nFROM node:22-slim\n=======\nFROM node:24\n>>>>>>> web-preflight/);

  const second = update(pack, project);
  assert.equal(second.code, 2);
  assert.match(second.out, /Finish the last update first[^]*Dockerfile/);

  commit(project, { Dockerfile: FIRST.Dockerfile.replace("node:22", "node:24-slim") });
  const third = update(pack, project);
  assert.equal(third.code, 0);
  assert.match(third.out, /^Up to date/);
  assert.match(read(project, "Dockerfile"), /node:24-slim/);
});

test("does not bring back what was deleted, and does not touch what was never from the pack", () => {
  const own = lines("FROM php:8", "COPY . /var/www", "EXPOSE 80", "CMD apache");
  const { pack, project } = setup({ ".mwgrc": null, Dockerfile: own });
  release(pack, { ...SECOND, ".mwgrc": lines("{ changed }") });
  const { code, out } = update(pack, project);
  assert.equal(code, 0, out);
  assert.ok(!existsSync(join(project, ".mwgrc")));
  assert.equal(read(project, "Dockerfile"), own);
  assert.match(out, /Left alone[^]* {2}Dockerfile/);
});

test("reports a file the pack no longer has, but does not delete it", () => {
  const { pack, project } = setup();
  release(pack);
  const { out } = update(pack, project);
  assert.ok(existsSync(join(project, "old.txt")));
  assert.match(out, /No longer in the pack[^]*old\.txt/);
});

test("adds only new .gitignore lines", () => {
  const { pack, project } = setup({ ".gitignore": "node_modules\n.env" }); // dist/ removed, no newline at the end
  release(pack);
  update(pack, project);
  assert.equal(read(project, ".gitignore"), "node_modules\n.env\nzap-*.html\n");
});

test("keeps Windows line endings", () => {
  const { pack, project } = setup({ "nginx/default.conf": FIRST["nginx/default.conf"].replaceAll("\n", "\r\n") });
  release(pack);
  const { out } = update(pack, project);
  assert.match(out, /Updated \(you never changed these\):[^]*nginx\/default\.conf/);
  assert.equal(read(project, "nginx/default.conf"), SECOND["nginx/default.conf"].replaceAll("\n", "\r\n"));
});

test("--dry-run writes nothing", () => {
  const { pack, project } = setup();
  release(pack);
  const { code, out } = update(pack, project, "--dry-run");
  assert.equal(code, 0);
  assert.match(out, /Would update[^]*Nothing was written/);
  assert.equal(git(project, "status", "--porcelain"), "");
});

test("refuses when the update could not be undone, and writes nothing", () => {
  const { pack, project } = setup();
  release(pack);
  write(project, { Dockerfile: `${FIRST.Dockerfile}# not committed\n` });
  const dirty = update(pack, project);
  assert.equal(dirty.code, 2);
  assert.match(dirty.out, /Commit these files first[^]*Dockerfile/);
  assert.equal(git(project, "status", "--porcelain").trim(), "M Dockerfile");

  const bare = join(work, "not in git");
  write(bare, FIRST);
  const { code, out } = update(pack, bare);
  assert.equal(code, 2);
  assert.match(out, /not in git yet/);
  assert.equal(read(bare, "Dockerfile"), FIRST.Dockerfile);
});

test("a second update starts from the recorded version", () => {
  const { pack, project } = setup();
  release(pack);
  update(pack, project);
  commit(project);
  assert.match(update(pack, project).out, /^Up to date/);
  const head = release(pack, { Dockerfile: SECOND.Dockerfile.replace("24", "26") }, "Third version");
  const { out } = update(pack, project);
  assert.match(out, /New in the pack:\n {2}Third version\n/);
  assert.doesNotMatch(out, /Second version/);
  assert.match(read(project, "Dockerfile"), /node:26/);
  assert.equal(JSON.parse(read(project, ".web-preflight.json")).commit, head);
});

test("starts from the oldest version that fits, so no change is skipped", () => {
  // The project differs from both versions in the only file that changed.
  const { pack, project } = setup({ Dockerfile: FIRST.Dockerfile.replace("USER 101", "USER 1000") });
  release(pack, { Dockerfile: SECOND.Dockerfile });
  const { out } = update(pack, project);
  assert.match(out, /Merged with your changes/);
  assert.match(read(project, "Dockerfile"), /node:24[^]*USER 1000/);
});

test("tells the smaller versions of the pack apart", () => {
  const id = ++count;
  const v1 = { "AGENTS.md": lines("v1 rules"), "DESIGN.md": FIRST["DESIGN.md"], ".mwgrc": lines("{}") };
  const pack = repo(`pack-${id}`, { ...template(FIRST), ...template(v1, "v1-basic") });
  cpSync(join(REPO, "update.mjs"), join(pack, "update.mjs"));
  commit(pack);
  const project = repo(`project ${id}`, v1);
  commit(pack, { ...template(SECOND), "v1-basic/template/AGENTS.md": lines("v1 rules, better") });
  const { out } = update(pack, project);
  assert.match(out, /^v1-basic:/);
  assert.equal(read(project, "AGENTS.md"), lines("v1 rules, better"));
  assert.ok(!existsSync(join(project, "Dockerfile")));
});

test("explains what is wrong instead of guessing", () => {
  const { pack, project } = setup();
  assert.match(update(pack, repo("other", { "index.html": "hi" })).out, /No unchanged file from the pack/);
  assert.match(update(pack, join(work, "nowhere")).out, /Project folder not found/);
  assert.match(update(pack, project, "--force").out, /Unknown option: --force/);

  const zip = join(work, "zip");
  cpSync(pack, zip, { recursive: true, filter: (source) => !source.endsWith(".git") });
  assert.match(update(zip, project).out, /needs a git clone/);

  release(pack);
  const shallow = join(work, "shallow");
  execFileSync("git", ["clone", "-q", "--depth", "1", `file://${pack.replaceAll("\\", "/").replace(/^([A-Z]:)/i, "/$1")}`, shallow], { env, stdio: "ignore" });
  assert.match(update(shallow, project).out, /git fetch --unshallow/);
});

// The real pack: a project from any earlier commit must end up with the files a new install gets.
const shallowClone = git(REPO, "rev-parse", "--is-shallow-repository").trim() === "true";
test("the real pack updates from every earlier version", { skip: shallowClone && "needs the full git history" }, () => {
  const files = (commitId) =>
    git(REPO, "ls-tree", "-r", "--name-only", "--full-tree", commitId, "--", "v3-full/template/").trim().split("\n")
      .map((f) => f.slice("v3-full/template/".length)).filter((f) => !f.endsWith(".additions"));
  const show = (commitId, file) => git(REPO, "show", `${commitId}:v3-full/template/${file}`);
  const pack = join(work, "real pack");
  execFileSync("git", ["clone", "-q", "--no-local", REPO, pack], { env, stdio: "ignore" });
  cpSync(join(REPO, "update.mjs"), join(pack, "update.mjs"));

  const commits = git(REPO, "log", "--first-parent", "--reverse", "--format=%H", "HEAD", "--", "v3-full/template").trim().split("\n");
  assert.ok(commits.length > 3);
  const now = files("HEAD");
  const agents = /^(\.codex|\.cursor|\.gemini)\/|^opencode\.json$/; // came later, and only for who picked that agent
  for (const from of commits.slice(0, -1)) {
    const project = repo(`from ${from.slice(0, 7)}`, Object.fromEntries(files(from).map((f) => [f, show(from, f)])));
    const { code, out } = update(pack, project);
    assert.equal(code, 0, `${from}\n${out}`);
    const github = existsSync(join(project, ".github/workflows/pipeline.yml"));
    for (const file of now) {
      if (file === "DESIGN.md" || file === "AGENTS.md" || file.startsWith("prompts/")) continue;
      if (file.startsWith(".github/") && !github) continue;
      if (agents.test(file) && !existsSync(join(project, file))) continue;
      assert.equal(read(project, file), show("HEAD", file), `${file} from ${from}`);
    }
    commit(project);
    assert.match(update(pack, project).out, /^Up to date/, `a second run from ${from}`);
  }
});
