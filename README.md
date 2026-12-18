# Authoring VS Code Extensions with Language Features and Webviews (Phát triển Tiện ích VS Code với Tính năng Ngôn ngữ và Webviews)

> **Category / Danh mục:** Mobile, Desktop & Extensions | **Repository:** `vbc-official/mob-vscode-ide-extension-builder` | **License:** MIT

- **EN:** Builds production VS Code extensions with declarative activation events, tree views, language diagnostics, and CSP-hardened Webview panels.
- **VI:** **Phát triển Tiện ích VS Code với Tính năng Ngôn ngữ và Webviews** - Xây dựng tiện ích VS Code chuẩn production với sự kiện kích hoạt khai báo, tree views, chẩn đoán ngôn ngữ và bảng Webview gia cố CSP.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Authoring VS Code Extensions with Language Features and Webviews** (**Phát triển Tiện ích VS Code với Tính năng Ngôn ngữ và Webviews**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Creating a custom VS Code extension for developer workflows, linters, or interactive sidebars.
- Implementing TreeDataProvider views, CodeLens, Diagnostics, or Language Server Protocol (LSP) clients.
- Embedding a React/HTML Webview UI safely inside VS Code.

**Sample Prompts (EN / VI):**
- *"Use `mob-vscode-ide-extension-builder` to execute Authoring VS Code Extensions with Language Features and Webviews for my current project."*
- *"Áp dụng skill `mob-vscode-ide-extension-builder` (Phát triển Tiện ích VS Code với Tính năng Ngôn ngữ và Webviews) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Authoring VS Code Extensions with Language Features and Webviews."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Use specific activationEvents (onCommand, onLanguage, workspaceContains) and never '*' unless strictly required.
- Register every Disposable (commands, listeners, watchers) in context.subscriptions to prevent memory leaks.
- Lock down Webviews with strict CSP nonces, localResourceRoots, and typed postMessage contracts.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Extension Surface** | Commands, sidebar TreeView, WebviewPanel, StatusBar, or Language features. |
| **Activation Triggers** | Languages, files, commands, or views that should activate the extension. |
| **Bundler & Runtime** | esbuild or webpack bundling for Node/Web extension host compatibility. |
| **Distribution Target** | Visual Studio Marketplace, Open VSX, or private .vsix distribution. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Extension Surface": "<Commands, sidebar TreeView, WebviewPanel, Status>",
  "Activation Triggers": "<Languages, files, commands, or views that should>",
  "Bundler & Runtime": "<esbuild or webpack bundling for Node/Web extensi>",
  "Distribution Target": "<Visual Studio Marketplace, Open VSX, or private >"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Define package.json Contributions and Activation
  - Declare contributes (commands, views, menus, configuration) and narrow activationEvents.
  - Configure esbuild bundling to produce a fast single-file dist/extension.js with vscode marked external.

### Step 2: Implement Disposable-Safe Extension Activation
  - Register commands, TreeDataProviders, and DiagnosticCollections and push all disposables to context.subscriptions.
  - Keep activate() fast (< 50ms) by deferring heavy workspace scans until views open or commands run.

### Step 3: Build CSP-Hardened Webview UI
  - Generate a cryptographic nonce per render and set Content-Security-Policy restricting scripts to that nonce and webview.cspSource.
  - Set localResourceRoots to the compiled media/dist folder and convert asset paths via webview.asWebviewUri().

### Step 4: Add Extension Tests with @vscode/test-electron
  - Write integration tests verifying command execution, diagnostics, and Webview messaging.
  - Bundle and inspect the .vsix package with vsce package --no-dependencies or clean dependency list.

### Step 5: Verify Web/Remote Compatibility and Publish
  - Avoid hardcoded Node fs paths where vscode.workspace.fs works so Remote/WSL/Codespaces behave cleanly.
  - Verify .vscodeignore excludes src/, node_modules/, and test fixtures from the final .vsix.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Keep activation time under 50-100ms; never run synchronous child_process.execSync during activate().
- Every Webview HTML must include <meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'nonce-...';">.
- Always use vscode.workspace.fs instead of Node fs when reading workspace files to support virtual/remote filesystems.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Using activationEvents: ['*'] and slowing down every user's VS Code startup.
- [!] Shipping unbundled node_modules inside the .vsix, inflating package size from 200 KB to 50 MB.
- [!] Omitting retainContextWhenHidden considerations or losing Webview state on tab switch without getState/setState.

### Verification Checklist
- [ ] Clean package.json with minimal activationEvents and complete contributes schema.
- [ ] Bundled extension host code with zero leaked Disposables.
- [ ] Nonce-protected Webview with typed postMessage protocol and state persistence.
- [ ] Passing @vscode/test-electron suite and lean .vsix package verified with vsce.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/mob-vscode-ide-extension-builder.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\mob-vscode-ide-extension-builder` (Windows) or `~/.gemini/config/plugins/mob-vscode-ide-extension-builder` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/mob-vscode-ide-extension-builder/` into `.agents/skills/mob-vscode-ide-extension-builder` or `.claude/skills/mob-vscode-ide-extension-builder`.

### Repository Layout / Cấu trúc tệp
```text
mob-vscode-ide-extension-builder/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/mob-vscode-ide-extension-builder/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
