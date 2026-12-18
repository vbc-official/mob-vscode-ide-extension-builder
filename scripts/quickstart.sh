#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="099"
SKILL_SLUG="mob-vscode-ide-extension-builder"
REPO_URL="https://github.com/vbc-official/mob-vscode-ide-extension-builder.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Extension Surface" "Commands, sidebar TreeView, WebviewPanel, StatusBar, or Language features."
  printf '  - %s: %s\n' "Activation Triggers" "Languages, files, commands, or views that should activate the extension."
  printf '  - %s: %s\n' "Bundler & Runtime" "esbuild or webpack bundling for Node/Web extension host compatibility."
  printf '  - %s: %s\n' "Distribution Target" "Visual Studio Marketplace, Open VSX, or private .vsix distribution."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Clean package.json with minimal activationEvents and complete contributes schema."
  printf '%s\n' "2. [ ] Bundled extension host code with zero leaked Disposables."
  printf '%s\n' "3. [ ] Nonce-protected Webview with typed postMessage protocol and state persistence."
  printf '%s\n' "4. [ ] Passing @vscode/test-electron suite and lean .vsix package verified with vsce."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Define package.json Contributions and Activation"
  printf '   - %s\n' "Declare contributes (commands, views, menus, configuration) and narrow activationEvents."
  printf '   - %s\n' "Configure esbuild bundling to produce a fast single-file dist/extension.js with vscode marked external."
  printf '%s\n' "2. Implement Disposable-Safe Extension Activation"
  printf '   - %s\n' "Register commands, TreeDataProviders, and DiagnosticCollections and push all disposables to context.subscriptions."
  printf '   - %s\n' "Keep activate() fast (< 50ms) by deferring heavy workspace scans until views open or commands run."
  printf '%s\n' "3. Build CSP-Hardened Webview UI"
  printf '   - %s\n' "Generate a cryptographic nonce per render and set Content-Security-Policy restricting scripts to that nonce and webview.cspSource."
  printf '   - %s\n' "Set localResourceRoots to the compiled media/dist folder and convert asset paths via webview.asWebviewUri()."
  printf '%s\n' "4. Add Extension Tests with @vscode/test-electron"
  printf '   - %s\n' "Write integration tests verifying command execution, diagnostics, and Webview messaging."
  printf '   - %s\n' "Bundle and inspect the .vsix package with vsce package --no-dependencies or clean dependency list."
  printf '%s\n' "5. Verify Web/Remote Compatibility and Publish"
  printf '   - %s\n' "Avoid hardcoded Node fs paths where vscode.workspace.fs works so Remote/WSL/Codespaces behave cleanly."
  printf '   - %s\n' "Verify .vscodeignore excludes src/, node_modules/, and test fixtures from the final .vsix."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Keep activation time under 50-100ms; never run synchronous child_process.execSync during activate()."
  printf '  * %s\n' "Every Webview HTML must include <meta http-equiv='Content-Security-Policy' content='default-src 'none'; script-src 'nonce-...';'>."
  printf '  * %s\n' "Always use vscode.workspace.fs instead of Node fs when reading workspace files to support virtual/remote filesystems."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
