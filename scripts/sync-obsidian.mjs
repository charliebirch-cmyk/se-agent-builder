#!/usr/bin/env node

/**
 * Sync Obsidian vault markdown files to a Relevance AI knowledge base.
 *
 * Usage:
 *   node scripts/sync-obsidian.mjs                          # Sync changed files
 *   node scripts/sync-obsidian.mjs --full                   # Force full re-sync
 *   node scripts/sync-obsidian.mjs --project personal       # Use specific project
 *   node scripts/sync-obsidian.mjs --vault /path/to/vault   # Override vault path
 *   node scripts/sync-obsidian.mjs --dry-run                # Show what would change
 */

import * as fs from "node:fs";
import * as path from "node:path";
import * as crypto from "node:crypto";

// --- Configuration ---

const DEFAULT_VAULT_DIR = path.resolve(
  import.meta.dirname,
  "../../genai-obsidian"
);
const KNOWLEDGE_SET = "obsidian_vault";
const SKIP_DIRS = new Set([
  ".obsidian",
  ".git",
  "node_modules",
  ".claude",
  "obsidian-mcp",
  ".trash",
]);
const MANIFEST_PATH = path.resolve(import.meta.dirname, "../.sync-manifest.json");
const BATCH_SIZE = 20;

// --- Parse args ---

const args = process.argv.slice(2);
let projectKey = null;
let vaultDir = DEFAULT_VAULT_DIR;
let fullSync = false;
let dryRun = false;

for (let i = 0; i < args.length; i++) {
  if (args[i] === "--project" && args[i + 1]) {
    projectKey = args[++i];
  } else if (args[i] === "--vault" && args[i + 1]) {
    vaultDir = path.resolve(args[++i]);
  } else if (args[i] === "--full") {
    fullSync = true;
  } else if (args[i] === "--dry-run") {
    dryRun = true;
  }
}

// --- Load project credentials ---

const projectsPath = path.resolve(import.meta.dirname, "../projects.json");
if (!fs.existsSync(projectsPath)) {
  console.error("Error: projects.json not found. Run setup.sh first.");
  process.exit(1);
}

const projectsConfig = JSON.parse(fs.readFileSync(projectsPath, "utf-8"));
const activeKey = projectKey || projectsConfig.activeProject;
const project = projectsConfig.projects[activeKey];

if (!project) {
  console.error(`Error: Project "${activeKey}" not found in projects.json`);
  process.exit(1);
}

const BASE_URL = `https://api-${project.region}.stack.tryrelevance.com/latest`;
const AUTH_HEADER = `${project.project}:${project.apiKey}`;

// --- File helpers ---

function getAllMarkdownFiles(dir) {
  const files = [];

  function walk(current) {
    for (const entry of fs.readdirSync(current, { withFileTypes: true })) {
      if (entry.isDirectory()) {
        const relative = path.relative(vaultDir, path.join(current, entry.name));
        const topLevel = relative.split(path.sep)[0];
        if (SKIP_DIRS.has(topLevel)) continue;
        walk(path.join(current, entry.name));
      } else if (entry.name.endsWith(".md")) {
        files.push(path.join(current, entry.name));
      }
    }
  }

  walk(dir);
  return files;
}

function hashContent(content) {
  return crypto.createHash("sha256").update(content).digest("hex");
}

function loadManifest() {
  if (fullSync || !fs.existsSync(MANIFEST_PATH)) return {};
  try {
    return JSON.parse(fs.readFileSync(MANIFEST_PATH, "utf-8"));
  } catch {
    return {};
  }
}

function saveManifest(manifest) {
  fs.writeFileSync(MANIFEST_PATH, JSON.stringify(manifest, null, 2));
}

function filePathToDocId(filePath) {
  const relative = path.relative(vaultDir, filePath);
  // Use a stable hash of the relative path as document_id
  return "obs_" + crypto.createHash("md5").update(relative).digest("hex");
}

// --- API helpers ---

async function addDocuments(documents) {
  const res = await fetch(`${BASE_URL}/knowledge/add`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: AUTH_HEADER,
    },
    body: JSON.stringify({
      knowledge_set: KNOWLEDGE_SET,
      data: documents,
      chunk_and_vectorize_on_upload: true,
    }),
  });

  if (!res.ok) {
    const text = await res.text();
    throw new Error(`Upload failed (${res.status}): ${text}`);
  }

  return res.json();
}

async function deleteDocuments(documentIds) {
  const res = await fetch(`${BASE_URL}/knowledge/delete`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: AUTH_HEADER,
    },
    body: JSON.stringify({
      knowledge_set: KNOWLEDGE_SET,
      filters: [
        {
          field: "document_id",
          condition: "==",
          condition_value: documentIds,
          filter_type: "or",
        },
      ],
    }),
  });

  if (!res.ok) {
    const text = await res.text();
    throw new Error(`Delete failed (${res.status}): ${text}`);
  }

  return res.json();
}

// --- Main ---

async function main() {
  console.log(`\n📓 Obsidian Vault Sync`);
  console.log(`   Vault: ${vaultDir}`);
  console.log(`   Project: ${project.name} (${activeKey})`);
  console.log(`   Knowledge set: ${KNOWLEDGE_SET}`);
  console.log(`   Mode: ${fullSync ? "full" : "incremental"}${dryRun ? " (dry run)" : ""}\n`);

  if (!fs.existsSync(vaultDir)) {
    console.error(`Error: Vault directory not found: ${vaultDir}`);
    process.exit(1);
  }

  // Discover files
  const files = getAllMarkdownFiles(vaultDir);
  console.log(`📂 Found ${files.length} markdown files\n`);

  // Load previous manifest
  const oldManifest = loadManifest();
  const newManifest = {};

  // Diff: find new/changed files
  const toUpload = [];
  for (const filePath of files) {
    const relative = path.relative(vaultDir, filePath);
    const content = fs.readFileSync(filePath, "utf-8");
    const hash = hashContent(content);
    const docId = filePathToDocId(filePath);

    newManifest[relative] = { hash, docId };

    if (oldManifest[relative]?.hash === hash) continue;

    toUpload.push({
      filePath: relative,
      docId,
      content,
    });
  }

  // Diff: find deleted files
  const currentPaths = new Set(Object.keys(newManifest));
  const toDelete = [];
  for (const [relativePath, entry] of Object.entries(oldManifest)) {
    if (!currentPaths.has(relativePath)) {
      toDelete.push({ filePath: relativePath, docId: entry.docId });
    }
  }

  // Summary
  const unchanged = files.length - toUpload.length;
  console.log(`   ⬆️  ${toUpload.length} to upload (new/changed)`);
  console.log(`   🗑️  ${toDelete.length} to delete (removed)`);
  console.log(`   ✅ ${unchanged} unchanged\n`);

  if (toUpload.length === 0 && toDelete.length === 0) {
    console.log("Nothing to sync — vault is up to date.\n");
    return;
  }

  if (dryRun) {
    if (toUpload.length > 0) {
      console.log("Would upload:");
      for (const f of toUpload) console.log(`  + ${f.filePath}`);
    }
    if (toDelete.length > 0) {
      console.log("Would delete:");
      for (const f of toDelete) console.log(`  - ${f.filePath}`);
    }
    console.log("\nDry run — no changes made.\n");
    return;
  }

  // Upload in batches
  if (toUpload.length > 0) {
    console.log("Uploading...");
    for (let i = 0; i < toUpload.length; i += BATCH_SIZE) {
      const batch = toUpload.slice(i, i + BATCH_SIZE);
      const documents = batch.map((f) => ({
        type: "text",
        value: `# ${f.filePath}\n\n${f.content}`,
        document_id: f.docId,
      }));

      await addDocuments(documents);
      console.log(
        `   ✅ Uploaded batch ${Math.floor(i / BATCH_SIZE) + 1}/${Math.ceil(toUpload.length / BATCH_SIZE)} (${batch.length} files)`
      );
    }
  }

  // Delete removed files
  if (toDelete.length > 0) {
    console.log("Deleting removed notes...");
    const deleteIds = toDelete.map((f) => f.docId);
    // Delete in batches too
    for (let i = 0; i < deleteIds.length; i += BATCH_SIZE) {
      const batch = deleteIds.slice(i, i + BATCH_SIZE);
      try {
        await deleteDocuments(batch);
        console.log(`   🗑️  Deleted batch ${Math.floor(i / BATCH_SIZE) + 1}`);
      } catch (err) {
        console.warn(`   ⚠️  Delete failed: ${err.message}`);
      }
    }
  }

  // Save manifest
  saveManifest(newManifest);
  console.log(`\n✅ Sync complete. Manifest saved.\n`);
}

main().catch((err) => {
  console.error("Error:", err.message);
  process.exit(1);
});
