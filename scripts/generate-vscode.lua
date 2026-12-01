-- Generate VS Code themes from the proglang_colors palette.
--
-- Usage (from the repo root):
--   nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-vscode.lua vscode/themes

local colors = require("proglang_colors")

local out_dir = (arg and arg[1]) or "vscode/themes"
vim.fn.mkdir(out_dir, "p")

local labels = {
    unilight = "Uni Light",
    unidark = "Uni Dark",
    univerylight = "Uni Very Light",
    univerydark = "Uni Very Dark",
}

-- Uni green: focus and active outlines across all themes.
local OUTLINE = "#00a082"

-- Extra navigation/UI borders that only the Outlined variants turn green.
local OUTLINED_KEYS = {
    "activityBar.activeFocusBorder",
    "activityBar.dropBorder",
    "activityBarTop.activeBorder",
    "activityBarTop.dropBorder",
    "modernActivityBar.border",
    "commandCenter.border",
    "commandCenter.activeBorder",
    "commandCenter.inactiveBorder",
    "editor.border",
    "editorGroup.dropIntoPromptBorder",
    "editorGroup.focusedEmptyBorder",
    "editorGroupHeader.border",
    "panel.dropBorder",
    "panelTitle.border",
    "modernPanel.border",
    "menu.selectionBorder",
    "menubar.selectionBorder",
    "notificationCenter.border",
    "pickerGroup.border",
    "statusBar.debuggingBorder",
    "statusBar.focusBorder",
    "statusBar.noFolderBorder",
    "statusBarItem.focusBorder",
    "tab.activeModifiedBorder",
    "tab.dragAndDropBorder",
    "tab.hoverBorder",
    "tab.inactiveModifiedBorder",
    "tab.lastPinnedBorder",
    "tab.selectedBorderTop",
    "tab.unfocusedActiveBorder",
    "tab.unfocusedActiveBorderTop",
    "tab.unfocusedActiveModifiedBorder",
    "tab.unfocusedHoverBorder",
    "tab.unfocusedInactiveModifiedBorder",
    "terminal.tab.activeBorder",
    "terminal.findMatchBorder",
    "terminal.findMatchHighlightBorder",
    "button.border",
    "button.secondaryBorder",
    "checkbox.border",
    "checkbox.selectBorder",
    "keybindingLabel.border",
    "keybindingLabel.bottomBorder",
    "list.focusOutline",
    "list.inactiveFocusOutline",
    "list.focusAndSelectionOutline",
    "list.filterMatchBorder",
    "editorWidget.resizeBorder",
    "editorStickyScroll.border",
}

local function encode(value)
    local encoded = vim.json.encode(value)
    if vim.fn.executable("jq") == 1 then
        local pretty = vim.fn.system({ "jq", "-S", "." }, encoded)
        if vim.v.shell_error == 0 then
            return pretty
        end
    end
    return encoded
end

local function workbench(t, outlined)
    local dark = t.background == "dark"
    local structural = outlined and OUTLINE or t.border
    local c = {
        focusBorder = OUTLINE,
        foreground = t.fg,
        ["widget.shadow"] = dark and "#00000055" or "#00000022",
        ["selection.background"] = t.visual_bg,
        descriptionForeground = t.muted,
        errorForeground = t.error,
        ["icon.foreground"] = t.muted,
        ["sash.hoverBorder"] = OUTLINE,
        ["window.activeBorder"] = OUTLINE,
        ["window.inactiveBorder"] = structural,

        ["textBlockQuote.background"] = t.bg_alt,
        ["textBlockQuote.border"] = t.accent,
        ["textCodeBlock.background"] = t.bg_alt,
        ["textLink.activeForeground"] = t.link,
        ["textLink.foreground"] = t.link,
        ["textPreformat.foreground"] = t.string,
        ["textSeparator.foreground"] = t.muted,

        ["titleBar.activeBackground"] = t.statusline_bg,
        ["titleBar.activeForeground"] = t.statusline_fg,
        ["titleBar.inactiveBackground"] = t.bg_alt,
        ["titleBar.inactiveForeground"] = t.muted,
        ["titleBar.border"] = structural,

        ["activityBar.background"] = t.bg_alt,
        ["activityBar.foreground"] = t.fg,
        ["activityBar.inactiveForeground"] = t.muted,
        ["activityBar.border"] = structural,
        ["activityBar.activeBorder"] = OUTLINE,
        ["activityBarBadge.background"] = t.pmenu_sel_bg,
        ["activityBarBadge.foreground"] = t.pmenu_sel_fg,

        ["sideBar.background"] = t.bg_alt,
        ["sideBar.foreground"] = t.fg,
        ["sideBar.border"] = structural,
        ["sideBarTitle.foreground"] = t.heading,
        ["sideBarSectionHeader.background"] = t.bg_alt,
        ["sideBarSectionHeader.foreground"] = t.heading,
        ["sideBarSectionHeader.border"] = structural,

        ["list.activeSelectionBackground"] = t.pmenu_sel_bg,
        ["list.activeSelectionForeground"] = t.pmenu_sel_fg,
        ["list.inactiveSelectionBackground"] = t.bg_sel,
        ["list.inactiveSelectionForeground"] = t.fg,
        ["list.hoverBackground"] = t.bg_sel,
        ["list.hoverForeground"] = t.fg,
        ["list.focusBackground"] = t.bg_sel,
        ["list.focusForeground"] = t.fg,
        ["list.highlightForeground"] = t.warn,
        ["list.errorForeground"] = t.error,
        ["list.warningForeground"] = t.warn,
        ["list.dropBackground"] = t.visual_bg,
        ["listFilterWidget.background"] = t.float_bg,
        ["listFilterWidget.outline"] = t.accent,
        ["listFilterWidget.noMatchesOutline"] = t.error,

        ["statusBar.background"] = t.statusline_bg,
        ["statusBar.foreground"] = t.statusline_fg,
        ["statusBar.border"] = structural,
        ["statusBar.debuggingBackground"] = t.error,
        ["statusBar.debuggingForeground"] = t.on_accent,
        ["statusBar.noFolderBackground"] = t.bg_alt,
        ["statusBar.noFolderForeground"] = t.muted,
        ["statusBarItem.hoverBackground"] = t.bg_sel,
        ["statusBarItem.remoteBackground"] = t.accent,
        ["statusBarItem.remoteForeground"] = t.on_accent,
        ["statusBarItem.errorBackground"] = t.error,
        ["statusBarItem.errorForeground"] = t.on_accent,
        ["statusBarItem.warningBackground"] = t.warn,
        ["statusBarItem.warningForeground"] = t.on_accent,

        ["tab.activeBackground"] = t.tabline_sel_bg,
        ["tab.activeForeground"] = t.heading,
        ["tab.activeBorder"] = outlined and OUTLINE or t.tabline_sel_bg,
        ["tab.activeBorderTop"] = OUTLINE,
        ["tab.inactiveBackground"] = t.tabline_bg,
        ["tab.inactiveForeground"] = t.muted,
        ["tab.border"] = structural,
        ["tab.unfocusedActiveBackground"] = t.tabline_sel_bg,
        ["tab.unfocusedActiveForeground"] = t.fg,
        ["tab.unfocusedInactiveForeground"] = t.muted,
        ["editorGroupHeader.tabsBackground"] = t.tabline_bg,
        ["editorGroupHeader.tabsBorder"] = structural,
        ["editorGroupHeader.noTabsBackground"] = t.bg,
        ["editorGroup.border"] = structural,
        ["editorGroup.dropBackground"] = t.visual_bg,

        ["panel.background"] = t.bg_alt,
        ["panel.border"] = structural,
        ["panelTitle.activeBorder"] = OUTLINE,
        ["panelTitle.activeForeground"] = t.heading,
        ["panelTitle.inactiveForeground"] = t.muted,
        ["panelSectionHeader.background"] = t.bg_alt,
        ["panelSectionHeader.foreground"] = t.heading,
        ["panelSection.border"] = structural,

        ["editor.background"] = t.bg,
        ["editor.foreground"] = t.fg,
        ["editorLineNumber.foreground"] = t.muted,
        ["editorLineNumber.activeForeground"] = t.heading,
        ["editorCursor.foreground"] = t.fg,
        ["editor.selectionBackground"] = t.visual_bg,
        ["editor.selectionForeground"] = t.visual_fg,
        ["editor.inactiveSelectionBackground"] = t.bg_sel,
        ["editor.selectionHighlightBackground"] = t.bg_sel,
        ["editor.wordHighlightBackground"] = t.bg_sel,
        ["editor.wordHighlightStrongBackground"] = t.bg_sel,
        ["editor.findMatchBackground"] = t.incsearch_bg,
        ["editor.findMatchForeground"] = t.incsearch_fg,
        ["editor.findMatchHighlightBackground"] = t.search_bg,
        ["editor.findRangeHighlightBackground"] = t.bg_sel,
        ["editor.hoverHighlightBackground"] = t.bg_sel,
        ["editor.lineHighlightBackground"] = t.cursorline_bg,
        ["editor.rangeHighlightBackground"] = t.bg_sel,
        ["editorWhitespace.foreground"] = t.subtle,
        ["editorIndentGuide.background1"] = t.subtle,
        ["editorIndentGuide.activeBackground1"] = t.accent,
        ["editorRuler.foreground"] = t.bg_sel,
        ["editorBracketMatch.background"] = t.bg_sel,
        ["editorBracketMatch.border"] = OUTLINE,
        ["editorBracketHighlight.unexpectedBracket.foreground"] = t.error,
        ["editorGutter.background"] = t.bg,
        ["editorGutter.addedBackground"] = t.ok,
        ["editorGutter.modifiedBackground"] = t.warn,
        ["editorGutter.deletedBackground"] = t.error,
        ["editorOverviewRuler.border"] = structural,
        ["editorOverviewRuler.errorForeground"] = t.error,
        ["editorOverviewRuler.warningForeground"] = t.warn,
        ["editorOverviewRuler.infoForeground"] = t.info,
        ["editorOverviewRuler.addedForeground"] = t.ok,
        ["editorOverviewRuler.modifiedForeground"] = t.warn,
        ["editorOverviewRuler.deletedForeground"] = t.error,
        ["editorOverviewRuler.bracketMatchForeground"] = t.accent,
        ["editorOverviewRuler.selectionHighlightForeground"] = t.visual_bg,
        ["editorOverviewRuler.wordHighlightForeground"] = t.subtle,
        ["editorOverviewRuler.wordHighlightStrongForeground"] = t.muted,
        ["editorError.foreground"] = t.error,
        ["editorWarning.foreground"] = t.warn,
        ["editorInfo.foreground"] = t.info,
        ["editorHint.foreground"] = t.hint,
        ["editorLink.activeForeground"] = t.link,
        ["editorCodeLens.foreground"] = t.muted,
        ["editorLightBulb.foreground"] = t.warn,
        ["editorLightBulbAutoFix.foreground"] = t.info,
        ["editorWidget.background"] = t.float_bg,
        ["editorWidget.foreground"] = t.fg,
        ["editorWidget.border"] = structural,
        ["editorSuggestWidget.background"] = t.float_bg,
        ["editorSuggestWidget.foreground"] = t.fg,
        ["editorSuggestWidget.border"] = structural,
        ["editorSuggestWidget.selectedBackground"] = t.pmenu_sel_bg,
        ["editorSuggestWidget.selectedForeground"] = t.pmenu_sel_fg,
        ["editorSuggestWidget.highlightForeground"] = t.warn,
        ["editorHoverWidget.background"] = t.float_bg,
        ["editorHoverWidget.foreground"] = t.fg,
        ["editorHoverWidget.border"] = structural,
        ["editorStickyScroll.background"] = t.bg_alt,
        ["editorStickyScrollHover.background"] = t.bg_sel,
        ["editorInlayHint.foreground"] = t.muted,
        ["editorInlayHint.background"] = t.bg_alt,
        ["editorPlaceholder.foreground"] = t.subtle,
        ["editorGhostText.foreground"] = t.subtle,

        ["terminal.background"] = t.bg,
        ["terminal.foreground"] = t.fg,
        ["terminalCursor.foreground"] = t.fg,
        ["terminal.selectionBackground"] = t.visual_bg,
        ["terminal.selectionForeground"] = t.visual_fg,
        ["terminal.inactiveSelectionBackground"] = t.bg_sel,
        ["terminal.findMatchBackground"] = t.incsearch_bg,
        ["terminal.findMatchHighlightBackground"] = t.search_bg,
        ["terminal.border"] = structural,
        ["terminal.ansiBlack"] = t.bg,
        ["terminal.ansiRed"] = t.error,
        ["terminal.ansiGreen"] = t.ok,
        ["terminal.ansiYellow"] = t.warn,
        ["terminal.ansiBlue"] = t.accent,
        ["terminal.ansiMagenta"] = t.constant,
        ["terminal.ansiCyan"] = t.info,
        ["terminal.ansiWhite"] = t.fg,
        ["terminal.ansiBrightBlack"] = t.subtle,
        ["terminal.ansiBrightRed"] = t.error,
        ["terminal.ansiBrightGreen"] = t.ok,
        ["terminal.ansiBrightYellow"] = dark and "#fff1a1" or "#ffe863",
        ["terminal.ansiBrightBlue"] = dark and "#AFB1D8" or "#344A9A",
        ["terminal.ansiBrightMagenta"] = t.constant,
        ["terminal.ansiBrightCyan"] = t.info,
        ["terminal.ansiBrightWhite"] = dark and "#ffffff" or "#000000",

        ["input.background"] = t.bg_alt,
        ["input.foreground"] = t.fg,
        ["input.border"] = structural,
        ["inputOption.activeBackground"] = t.bg_sel,
        ["inputOption.activeBorder"] = t.accent,
        ["inputOption.activeForeground"] = t.fg,
        ["inputValidation.errorBackground"] = t.diff_delete_bg,
        ["inputValidation.errorBorder"] = t.error,
        ["inputValidation.warningBackground"] = t.diff_change_bg,
        ["inputValidation.warningBorder"] = t.warn,
        ["inputValidation.infoBackground"] = t.bg_sel,
        ["inputValidation.infoBorder"] = t.info,

        ["dropdown.background"] = t.float_bg,
        ["dropdown.foreground"] = t.fg,
        ["dropdown.border"] = structural,
        ["widget.border"] = structural,
        ["menu.border"] = structural,
        ["menu.separatorBackground"] = structural,
        ["button.background"] = t.pmenu_sel_bg,
        ["button.foreground"] = t.pmenu_sel_fg,
        ["button.hoverBackground"] = t.accent,
        ["button.secondaryBackground"] = t.bg_sel,
        ["button.secondaryForeground"] = t.fg,
        ["button.secondaryHoverBackground"] = t.bg_alt,
        ["badge.background"] = t.pmenu_sel_bg,
        ["badge.foreground"] = t.pmenu_sel_fg,
        ["progressBar.background"] = t.accent,

        ["breadcrumb.background"] = t.bg,
        ["breadcrumb.foreground"] = t.muted,
        ["breadcrumb.focusForeground"] = t.fg,
        ["breadcrumb.activeSelectionForeground"] = t.heading,
        ["breadcrumbPicker.background"] = t.float_bg,

        ["notifications.background"] = t.float_bg,
        ["notifications.foreground"] = t.fg,
        ["notifications.border"] = structural,
        ["notificationCenterHeader.background"] = t.bg_alt,
        ["notificationCenterHeader.foreground"] = t.heading,
        ["notificationsErrorIcon.foreground"] = t.error,
        ["notificationsWarningIcon.foreground"] = t.warn,
        ["notificationsInfoIcon.foreground"] = t.info,

        ["peekView.border"] = OUTLINE,
        ["peekViewEditor.background"] = t.bg_alt,
        ["peekViewEditor.matchHighlightBackground"] = t.search_bg,
        ["peekViewResult.background"] = t.bg_alt,
        ["peekViewResult.matchHighlightBackground"] = t.search_bg,
        ["peekViewResult.selectionBackground"] = t.bg_sel,
        ["peekViewResult.selectionForeground"] = t.fg,
        ["peekViewTitle.background"] = t.bg_alt,
        ["peekViewTitleLabel.foreground"] = t.heading,
        ["peekViewTitleDescription.foreground"] = t.muted,

        ["scrollbarSlider.background"] = t.bg_sel .. "66",
        ["scrollbarSlider.hoverBackground"] = t.subtle .. "80",
        ["scrollbarSlider.activeBackground"] = t.muted .. "99",

        ["minimap.background"] = t.bg,
        ["minimap.selectionHighlight"] = t.visual_bg,
        ["minimapGutter.addedBackground"] = t.ok,
        ["minimapGutter.modifiedBackground"] = t.warn,
        ["minimapGutter.deletedBackground"] = t.error,

        ["gitDecoration.addedResourceForeground"] = t.ok,
        ["gitDecoration.modifiedResourceForeground"] = t.warn,
        ["gitDecoration.deletedResourceForeground"] = t.error,
        ["gitDecoration.untrackedResourceForeground"] = t.ok,
        ["gitDecoration.ignoredResourceForeground"] = t.muted,
        ["gitDecoration.conflictingResourceForeground"] = t.constant,
        ["gitDecoration.submoduleResourceForeground"] = t.info,

        ["diffEditor.insertedTextBackground"] = t.diff_add_bg,
        ["diffEditor.removedTextBackground"] = t.diff_delete_bg,
        ["diffEditor.insertedLineBackground"] = t.diff_add_bg,
        ["diffEditor.removedLineBackground"] = t.diff_delete_bg,
        ["diffEditor.diagonalFill"] = t.bg_sel,

        ["merge.currentHeaderBackground"] = t.diff_change_bg,
        ["merge.incomingHeaderBackground"] = t.diff_add_bg,
        ["merge.commonHeaderBackground"] = t.diff_delete_bg,
    }

    local brackets = { t.keyword, t.string, t.type, t.func, t.constant, t.operator }
    for i, color in ipairs(brackets) do
        c["editorBracketHighlight.foreground" .. i] = color
    end

    if outlined then
        for _, key in ipairs(OUTLINED_KEYS) do
            c[key] = OUTLINE
        end
    end

    return c
end

local function token_colors(t)
    return {
        {
            name = "Comment",
            scope = { "comment", "punctuation.definition.comment" },
            settings = { foreground = t.comment, fontStyle = "italic" },
        },
        {
            name = "String",
            scope = { "string", "string.quoted", "punctuation.definition.string" },
            settings = { foreground = t.string },
        },
        {
            name = "String escape / regexp",
            scope = { "constant.character.escape", "string.regexp" },
            settings = { foreground = t.constant },
        },
        {
            name = "Number",
            scope = { "constant.numeric" },
            settings = { foreground = t.number },
        },
        {
            name = "Constant",
            scope = { "constant.language", "constant.character", "constant.other", "support.constant" },
            settings = { foreground = t.constant },
        },
        {
            name = "Keyword",
            scope = { "keyword", "keyword.control", "keyword.other" },
            settings = { foreground = t.keyword },
        },
        {
            name = "Operator",
            scope = { "keyword.operator" },
            settings = { foreground = t.operator },
        },
        {
            name = "Function",
            scope = { "entity.name.function", "support.function", "meta.function-call" },
            settings = { foreground = t.func },
        },
        {
            name = "Type",
            scope = {
                "storage.type",
                "storage.modifier",
                "entity.name.type",
                "entity.name.class",
                "support.type",
                "support.class",
            },
            settings = { foreground = t.type },
        },
        {
            name = "Variable",
            scope = { "variable", "variable.other", "meta.object-literal.key", "support.variable" },
            settings = { foreground = t.fg },
        },
        {
            name = "Parameter",
            scope = { "variable.parameter" },
            settings = { foreground = t.fg_dim },
        },
        {
            name = "Property",
            scope = {
                "variable.other.property",
                "variable.other.object.property",
                "support.variable.property",
            },
            settings = { foreground = t.fg_dim },
        },
        {
            name = "Preprocessor / import",
            scope = { "meta.preprocessor", "keyword.control.import", "keyword.control.from", "keyword.control.export" },
            settings = { foreground = t.preproc },
        },
        {
            name = "Tag",
            scope = { "entity.name.tag" },
            settings = { foreground = t.error },
        },
        {
            name = "Attribute",
            scope = { "entity.other.attribute-name" },
            settings = { foreground = t.type },
        },
        {
            name = "Punctuation",
            scope = { "punctuation", "punctuation.separator", "punctuation.terminator", "punctuation.bracket" },
            settings = { foreground = t.operator },
        },
        {
            name = "Markdown heading",
            scope = { "markup.heading", "entity.name.section" },
            settings = { foreground = t.heading, fontStyle = "bold" },
        },
        {
            name = "Markdown link",
            scope = { "markup.underline.link" },
            settings = { foreground = t.link, fontStyle = "underline" },
        },
        { name = "Markdown bold", scope = { "markup.bold" }, settings = { fontStyle = "bold" } },
        { name = "Markdown italic", scope = { "markup.italic" }, settings = { fontStyle = "italic" } },
        {
            name = "Markdown code",
            scope = { "markup.inline.raw", "markup.fenced_code.block" },
            settings = { foreground = t.string },
        },
        {
            name = "Invalid",
            scope = { "invalid", "invalid.illegal" },
            settings = { foreground = t.error, fontStyle = "bold" },
        },
        {
            name = "Deprecated",
            scope = { "invalid.deprecated" },
            settings = { foreground = t.muted, fontStyle = "strikethrough" },
        },
        { name = "Diff inserted", scope = { "markup.inserted" }, settings = { foreground = t.ok } },
        { name = "Diff deleted", scope = { "markup.deleted" }, settings = { foreground = t.error } },
        { name = "Diff changed", scope = { "markup.changed" }, settings = { foreground = t.warn } },
    }
end

local function semantic(t)
    return {
        ["class"] = t.type,
        ["struct"] = t.type,
        ["enum"] = t.type,
        ["interface"] = t.type,
        ["typeParameter"] = { foreground = t.type, italic = true },
        ["function"] = t.func,
        ["method"] = t.func,
        ["parameter"] = t.fg_dim,
        ["property"] = t.fg_dim,
        ["variable"] = t.fg,
        ["variable.readonly"] = t.constant,
        ["keyword"] = t.keyword,
        ["comment"] = { foreground = t.comment, italic = true },
        ["string"] = t.string,
        ["number"] = t.number,
    }
end

local variants = {
    { suffix = "", label = "", outlined = false },
    { suffix = "-outlined", label = " (Outlined)", outlined = true },
}

for _, name in ipairs(colors.names()) do
    local t = colors.get(name)
    for _, variant in ipairs(variants) do
        local theme = {
            ["$schema"] = "vscode://schemas/color-theme",
            name = (labels[name] or name) .. variant.label,
            type = t.background,
            semanticHighlighting = true,
            colors = workbench(t, variant.outlined),
            tokenColors = token_colors(t),
            semanticTokenColors = semantic(t),
        }

        local path = out_dir .. "/" .. name .. variant.suffix .. ".json"
        local file = assert(io.open(path, "w"))
        file:write(encode(theme))
        file:write("\n")
        file:close()
        print("wrote " .. path)
    end
end