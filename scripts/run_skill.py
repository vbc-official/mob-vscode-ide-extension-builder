#!/usr/bin/env python3
"""Python runner and input validator for mob-vscode-ide-extension-builder."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
