---
name: mob-vscode-ide-extension-builder
description: >-
  Use when: Creating a custom VS Code extension for developer workflows, linters, or interactive sidebars. Builds production VS Code extensions with declarative activation events, tree views, language diagnostics, and CSP-hardened Webview panels. Produces: Clean package.json with minimal activationEvents and complete contributes schema. | Kích hoạt khi cần: Phát triển Tiện ích VS Code với Tính năng Ngôn ngữ và Webviews - Xây dựng tiện ích VS Code chuẩn production với sự kiện kích hoạt khai báo, tree views, chẩn đoán ngôn ngữ và bảng Webview gia cố CSP..
---

# Authoring VS Code Extensions with Language Features and Webviews (Phát triển Tiện ích VS Code với Tính năng Ngôn ngữ và Webviews)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Mobile, Desktop & Extensions | **Repository:** `vbc-official/mob-vscode-ide-extension-builder`
> **VI Summary:** Xây dựng tiện ích VS Code chuẩn production với sự kiện kích hoạt khai báo, tree views, chẩn đoán ngôn ngữ và bảng Webview gia cố CSP.

## 1. When to Use / Khi nào kích hoạt
- Creating a custom VS Code extension for developer workflows, linters, or interactive sidebars.
- Implementing TreeDataProvider views, CodeLens, Diagnostics, or Language Server Protocol (LSP) clients.
- Embedding a React/HTML Webview UI safely inside VS Code.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Use specific activationEvents (onCommand, onLanguage, workspaceContains) and never '*' unless strictly required.
- Register every Disposable (commands, listeners, watchers) in context.subscriptions to prevent memory leaks.
- Lock down Webviews with strict CSP nonces, localResourceRoots, and typed postMessage contracts.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Extension Surface** | Commands, sidebar TreeView, WebviewPanel, StatusBar, or Language features. |
| **Activation Triggers** | Languages, files, commands, or views that should activate the extension. |
| **Bundler & Runtime** | esbuild or webpack bundling for Node/Web extension host compatibility. |
| **Distribution Target** | Visual Studio Marketplace, Open VSX, or private .vsix distribution. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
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

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Keep activation time under 50-100ms; never run synchronous child_process.execSync during activate().
- Every Webview HTML must include <meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'nonce-...';">.
- Always use vscode.workspace.fs instead of Node fs when reading workspace files to support virtual/remote filesystems.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Using activationEvents: ['*'] and slowing down every user's VS Code startup.
- [!] Shipping unbundled node_modules inside the .vsix, inflating package size from 200 KB to 50 MB.
- [!] Omitting retainContextWhenHidden considerations or losing Webview state on tab switch without getState/setState.

### Verification Checklist
- [ ] Clean package.json with minimal activationEvents and complete contributes schema.
- [ ] Bundled extension host code with zero leaked Disposables.
- [ ] Nonce-protected Webview with typed postMessage protocol and state persistence.
- [ ] Passing @vscode/test-electron suite and lean .vsix package verified with vsce.
