const vscode = require("vscode");
const crypto = require("crypto");

const FILE_COLOR = "proglang.outlined.file";
const DIRECTORY_COLOR = "proglang.outlined.directory";
const START_PAGE_COMMAND = "proglang.showStartPage";

let startPagePanel;

function isDarkOutlinedTheme() {
    const theme = vscode.workspace.getConfiguration("workbench").get("colorTheme") || "";
    const kind = vscode.window.activeColorTheme.kind;
    const dark = kind === vscode.ColorThemeKind.Dark || kind === vscode.ColorThemeKind.HighContrast;
    return dark && /\(Outlined\)/i.test(theme);
}

class ProglangDecorationProvider {
    constructor() {
        this._onDidChange = new vscode.EventEmitter();
        this.onDidChangeFileDecorations = this._onDidChange.event;
        this._enabled = false;
    }

    refresh() {
        const enabled = isDarkOutlinedTheme();
        if (enabled !== this._enabled) {
            this._enabled = enabled;
            this._onDidChange.fire(undefined);
        }
    }

    async provideFileDecoration(uri) {
        if (!this._enabled || uri.scheme !== "file") {
            return undefined;
        }

        let stat;
        try {
            stat = await vscode.workspace.fs.stat(uri);
        } catch {
            return undefined;
        }

        const directory = (stat.type & vscode.FileType.Directory) !== 0;
        return {
            color: new vscode.ThemeColor(directory ? DIRECTORY_COLOR : FILE_COLOR),
        };
    }
}

function startPageHtml(context, webview) {
    const lightLogo = webview.asWebviewUri(
        vscode.Uri.joinPath(context.extensionUri, "media", "proglang-logo-light.png")
    );
    const darkLogo = webview.asWebviewUri(
        vscode.Uri.joinPath(context.extensionUri, "media", "proglang-logo-dark.png")
    );
    const nonce = crypto.randomBytes(16).toString("hex");

    return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<meta http-equiv="Content-Security-Policy"
      content="default-src 'none'; img-src ${webview.cspSource} data:; style-src 'unsafe-inline'; script-src 'nonce-${nonce}';">
<style>
  html, body {
    height: 100%;
    margin: 0;
  }
  body {
    position: relative;
    display: flex;
    align-items: center;
    justify-content: center;
    overflow: hidden;
    color: var(--vscode-foreground);
    background: var(--vscode-editor-background);
    font-family: var(--vscode-font-family);
  }
  .background-logo {
    position: fixed;
    inset: 0;
    background-image: url("${darkLogo}");
    background-repeat: no-repeat;
    background-position: center;
    background-size: min(78vw, 980px) auto;
    opacity: 0.075;
    pointer-events: none;
  }
  body.vscode-light .background-logo {
    background-image: url("${lightLogo}");
    opacity: 0.09;
  }
  main {
    position: relative;
    width: min(760px, 86vw);
    padding: 48px 24px;
    text-align: center;
  }
  .hero img {
    width: min(440px, 74vw);
    height: auto;
    max-height: 230px;
    object-fit: contain;
  }
  .hero .logo-dark {
    display: none;
  }
  body.vscode-dark .hero .logo-light,
  body.vscode-high-contrast .hero .logo-light {
    display: none;
  }
  body.vscode-dark .hero .logo-dark,
  body.vscode-high-contrast .hero .logo-dark {
    display: block;
  }
  .subtitle {
    margin: 14px 0 0;
    color: var(--vscode-descriptionForeground);
    font-size: 1.05rem;
  }
  .actions {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 10px;
    margin-top: 34px;
  }
  button {
    border: 1px solid var(--vscode-button-border, transparent);
    border-radius: 6px;
    background: var(--vscode-button-background);
    color: var(--vscode-button-foreground);
    padding: 10px 16px;
    font: inherit;
    cursor: pointer;
  }
  button:hover {
    background: var(--vscode-button-hoverBackground);
  }
  button.secondary {
    background: var(--vscode-button-secondaryBackground);
    color: var(--vscode-button-secondaryForeground);
  }
  button.secondary:hover {
    background: var(--vscode-button-secondaryHoverBackground);
  }
  .hint {
    margin-top: 30px;
    color: var(--vscode-descriptionForeground);
    font-size: 12px;
    opacity: 0.85;
  }
</style>
</head>
<body>
  <div class="background-logo"></div>
  <main>
    <div class="hero">
      <img class="logo-light" src="${lightLogo}" alt="progλang">
      <img class="logo-dark" src="${darkLogo}" alt="progλang">
    </div>
    <p class="subtitle">Programming Languages Group · University of Freiburg</p>
    <div class="actions">
      <button data-command="workbench.action.files.openFolder">Open Folder</button>
      <button class="secondary" data-command="workbench.action.openRecent">Recent</button>
      <button class="secondary" data-command="workbench.action.files.newUntitledFile">New File</button>
      <button class="secondary" data-command="workbench.action.selectTheme">Colour Theme</button>
      <button class="secondary" data-command="workbench.action.openSettings">Settings</button>
    </div>
    <p class="hint">ProgLang UFR Theme · run “ProgLang: Show Start Page” to reopen this page</p>
  </main>
  <script nonce="${nonce}">
    const vscode = acquireVsCodeApi();
    document.querySelectorAll("button[data-command]").forEach((button) => {
      button.addEventListener("click", () => {
        vscode.postMessage({ command: button.dataset.command });
      });
    });
  </script>
</body>
</html>`;
}

function showStartPage(context) {
    if (startPagePanel) {
        startPagePanel.reveal(vscode.ViewColumn.One);
        return;
    }

    const panel = vscode.window.createWebviewPanel(
        "proglang.startPage",
        "ProgLang",
        vscode.ViewColumn.One,
        {
            enableScripts: true,
            retainContextWhenHidden: true,
            localResourceRoots: [vscode.Uri.joinPath(context.extensionUri, "media")],
        }
    );

    panel.iconPath = vscode.Uri.joinPath(context.extensionUri, "icon.png");
    panel.webview.html = startPageHtml(context, panel.webview);

    panel.webview.onDidReceiveMessage(
        async (message) => {
            if (message && typeof message.command === "string") {
                await vscode.commands.executeCommand(message.command);
            }
        },
        null,
        context.subscriptions
    );

    panel.onDidDispose(
        () => {
            startPagePanel = undefined;
        },
        null,
        context.subscriptions
    );

    startPagePanel = panel;
}

function shouldOpenStartPage() {
    if (!vscode.workspace.getConfiguration("proglang.startPage").get("enabled", true)) {
        return false;
    }
    if (vscode.workspace.workspaceFolders && vscode.workspace.workspaceFolders.length > 0) {
        return false;
    }
    return vscode.window.visibleTextEditors.length === 0;
}

function activate(context) {
    const provider = new ProglangDecorationProvider();

    context.subscriptions.push(
        vscode.window.registerFileDecorationProvider(provider),
        vscode.window.onDidChangeActiveColorTheme(() => provider.refresh()),
        vscode.workspace.onDidChangeConfiguration((event) => {
            if (event.affectsConfiguration("workbench.colorTheme")) {
                provider.refresh();
            }
        }),
        vscode.commands.registerCommand(START_PAGE_COMMAND, () => showStartPage(context))
    );

    provider.refresh();

    setTimeout(() => {
        if (shouldOpenStartPage()) {
            showStartPage(context);
        }
    }, 400);
}

function deactivate() {}

module.exports = { activate, deactivate };
