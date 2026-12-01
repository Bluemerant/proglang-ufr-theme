const vscode = require("vscode");

const FILE_COLOR = "proglang.outlined.file";
const DIRECTORY_COLOR = "proglang.outlined.directory";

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

function activate(context) {
    const provider = new ProglangDecorationProvider();

    context.subscriptions.push(
        vscode.window.registerFileDecorationProvider(provider),
        vscode.window.onDidChangeActiveColorTheme(() => provider.refresh()),
        vscode.workspace.onDidChangeConfiguration((event) => {
            if (event.affectsConfiguration("workbench.colorTheme")) {
                provider.refresh();
            }
        })
    );

    provider.refresh();
}

function deactivate() {}

module.exports = { activate, deactivate };
