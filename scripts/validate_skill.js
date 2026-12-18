#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
  "id": "099",
  "slug": "mob-vscode-ide-extension-builder",
  "title": "Authoring VS Code Extensions with Language Features and Webviews",
  "description": "Builds production VS Code extensions with declarative activation events, tree views, language diagnostics, and CSP-hardened Webview panels.",
  "category": "Mobile, Desktop & Extensions",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Extension Surface",
      "detail": "Commands, sidebar TreeView, WebviewPanel, StatusBar, or Language features."
    },
    {
      "field": "Activation Triggers",
      "detail": "Languages, files, commands, or views that should activate the extension."
    },
    {
      "field": "Bundler & Runtime",
      "detail": "esbuild or webpack bundling for Node/Web extension host compatibility."
    },
    {
      "field": "Distribution Target",
      "detail": "Visual Studio Marketplace, Open VSX, or private .vsix distribution."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Define package.json Contributions and Activation",
      "actions": [
        "Declare contributes (commands, views, menus, configuration) and narrow activationEvents.",
        "Configure esbuild bundling to produce a fast single-file dist/extension.js with vscode marked external."
      ]
    },
    {
      "stepTitle": "Implement Disposable-Safe Extension Activation",
      "actions": [
        "Register commands, TreeDataProviders, and DiagnosticCollections and push all disposables to context.subscriptions.",
        "Keep activate() fast (< 50ms) by deferring heavy workspace scans until views open or commands run."
      ]
    },
    {
      "stepTitle": "Build CSP-Hardened Webview UI",
      "actions": [
        "Generate a cryptographic nonce per render and set Content-Security-Policy restricting scripts to that nonce and webview.cspSource.",
        "Set localResourceRoots to the compiled media/dist folder and convert asset paths via webview.asWebviewUri()."
      ]
    },
    {
      "stepTitle": "Add Extension Tests with @vscode/test-electron",
      "actions": [
        "Write integration tests verifying command execution, diagnostics, and Webview messaging.",
        "Bundle and inspect the .vsix package with vsce package --no-dependencies or clean dependency list."
      ]
    },
    {
      "stepTitle": "Verify Web/Remote Compatibility and Publish",
      "actions": [
        "Avoid hardcoded Node fs paths where vscode.workspace.fs works so Remote/WSL/Codespaces behave cleanly.",
        "Verify .vscodeignore excludes src/, node_modules/, and test fixtures from the final .vsix."
      ]
    }
  ],
  "rules": [
    "Keep activation time under 50-100ms; never run synchronous child_process.execSync during activate().",
    "Every Webview HTML must include <meta http-equiv=\"Content-Security-Policy\" content=\"default-src 'none'; script-src 'nonce-...';\">.",
    "Always use vscode.workspace.fs instead of Node fs when reading workspace files to support virtual/remote filesystems."
  ],
  "pitfalls": [
    "Using activationEvents: ['*'] and slowing down every user's VS Code startup.",
    "Shipping unbundled node_modules inside the .vsix, inflating package size from 200 KB to 50 MB.",
    "Omitting retainContextWhenHidden considerations or losing Webview state on tab switch without getState/setState."
  ],
  "checklist": [
    "Clean package.json with minimal activationEvents and complete contributes schema.",
    "Bundled extension host code with zero leaked Disposables.",
    "Nonce-protected Webview with typed postMessage protocol and state persistence.",
    "Passing @vscode/test-electron suite and lean .vsix package verified with vsce."
  ]
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
