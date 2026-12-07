-- proglang-colors.nvim — Uni Freiburg colourschemes for Neovim.
--
-- Mirrors the four mdBook themes used by https://proglang.github.io:
--   unilight, unidark, univerylight, univerydark
--
-- The UI colours come straight from the site's variables CSS; the syntax
-- colours follow the same Uni Freiburg CD palette (and the site's light
-- highlight.js colours for the very light themes).
--
-- This is an unofficial theme. See README.md for the attribution note.

local M = {}

-- Options: call `require("proglang_colors").setup({...})` before `:colorscheme`.
M.config = {
    transparent = false,
    italic_comments = true,
    terminal_colors = true,
}

local p = {
    dunkelblau = "#00004a",
    blau = "#344A9A",
    blau80 = "#5D6BAD",
    blau60 = "#868DC2",
    blau40 = "#AFB1D8",
    blau20 = "#D7D8EC",
    gruen = "#00a082",
    gruen80 = "#27b29b",
    gruen60 = "#7bc6b4",
    gruen40 = "#afdace",
    gruen20 = "#daede7",
    -- Dark enough for normal text on the light themes.
    gruen_text = "#005f4d",
    -- Kept for compatibility with the light theme builders; use official
    -- Uni green 100 instead of a darker custom green.
    gruen_dunkel = "#00a082",
    gelb = "#ffe863",
    gelb80 = "#ffed82",
    gelb60 = "#fff1a1",
    gelb40 = "#fff6c1",
    gelb20 = "#fffae0",
    braun = "#8f6b30",
    braun80 = "#a58959",
    braun60 = "#bca683",
    braun40 = "#d2c4ac",
    braun20 = "#e9e1d6",
    sand = "#f6f1e3",
    sand50 = "#faf8f1",
    rosa = "#f5c2ed",
    rosa80 = "#f7cef1",
    rosa60 = "#f9daf4",
    rosa40 = "#fbe7f8",
    rosa20 = "#fdf3fb",
    rot = "#ff5252",
    rot_dunkel = "#b52731",
    orange = "#ff8e00",
    cyan = "#40c4ff",
    cyan_dunkel = "#0969da",
    lila = "#9d00ec",
    weiss = "#ffffff",
    schwarz = "#000000",
}

-- Exposed for the terminal/editor generators.
M.palette = p

-- Dark variants ------------------------------------------------------------

local function dark(overrides)
    return vim.tbl_extend("force", {
        background = "dark",
        bg = p.dunkelblau,
        -- desktop wallpaper colour (i3/X root window); the generators read it
        desktop_bg = p.dunkelblau,
        bg_alt = "#080c56",
        bg_sel = "#141c66",
        float_bg = "#080c56",
        fg = p.blau20,
        fg_dim = p.blau40,
        muted = p.blau60,
        subtle = p.blau80,
        accent = p.blau,
        border = p.blau,
        heading = p.weiss,
        link = p.weiss,
        on_accent = p.dunkelblau,
        cursorline_bg = "#080c56",
        comment = p.blau60,
        string = p.gruen,
        number = p.sand,
        constant = p.rosa,
        func = p.weiss,
        keyword = p.gelb,
        type = p.sand,
        operator = p.blau40,
        preproc = p.rosa,
        error = p.rot,
        warn = p.gelb,
        info = p.cyan,
        hint = p.rosa,
        ok = p.gruen,
        diff_add_bg = "#002b1a",
        diff_change_bg = "#101445",
        diff_delete_bg = "#2d1626",
        visual_bg = p.blau,
        visual_fg = p.weiss,
        search_bg = "#1a2370",
        incsearch_bg = p.blau,
        incsearch_fg = p.weiss,
        pmenu_sel_bg = p.blau,
        pmenu_sel_fg = p.weiss,
        statusline_bg = "#080c56",
        statusline_fg = p.blau20,
        tabline_bg = p.dunkelblau,
        tabline_sel_bg = "#080c56",
    }, overrides or {})
end

-- Light variants -----------------------------------------------------------

local function light(overrides)
    return vim.tbl_extend("force", {
        background = "light",
        bg = p.weiss,
        -- plain white is too bright as a wallpaper; Sand keeps it calm
        desktop_bg = p.sand,
        bg_alt = p.sand50,
        bg_sel = p.sand,
        float_bg = p.sand50,
        fg = p.schwarz,
        fg_dim = p.dunkelblau,
        muted = p.blau80,
        subtle = p.blau40,
        accent = p.blau,
        border = p.blau40,
        heading = p.dunkelblau,
        link = p.blau,
        on_accent = p.weiss,
        cursorline_bg = p.sand50,
        comment = p.blau80,
        string = p.gruen_dunkel,
        number = p.braun,
        constant = p.rot_dunkel,
        func = "#0030f2",
        keyword = p.lila,
        type = p.braun,
        operator = p.blau80,
        preproc = p.lila,
        error = p.rot_dunkel,
        warn = p.braun,
        info = p.cyan_dunkel,
        hint = "#8250df",
        ok = p.gruen_dunkel,
        diff_add_bg = "#e6f7f0",
        diff_change_bg = "#eef0fb",
        diff_delete_bg = "#ffeef0",
        visual_bg = p.blau20,
        visual_fg = p.dunkelblau,
        search_bg = p.gelb60,
        incsearch_bg = p.gelb,
        incsearch_fg = p.dunkelblau,
        pmenu_sel_bg = p.blau,
        pmenu_sel_fg = p.weiss,
        statusline_bg = p.blau20,
        statusline_fg = p.dunkelblau,
        tabline_bg = p.weiss,
        tabline_sel_bg = p.sand,
    }, overrides or {})
end

M.themes = {
    unidark = dark(),
    uniblue = dark({
        -- Former Uni Dark blue, renamed to Uni Blue and made deeper, with
        -- green selections.
        bg = "#00002e",
        desktop_bg = "#00002e",
        bg_alt = "#000740",
        bg_sel = "#00104f",
        cursorline_bg = "#000740",
        float_bg = "#000740",
        tabline_bg = "#00002e",
        tabline_sel_bg = "#000740",
        statusline_bg = "#000740",
        diff_change_bg = "#00104f",
        search_bg = "#001a5a",
        pmenu_sel_bg = p.gruen,
        pmenu_sel_fg = p.schwarz,
        visual_bg = p.gruen,
        visual_fg = p.schwarz,
    }),
    univerydark = dark({
        -- Former Uni Very Dark; exposed in VS Code as Uni Dark.
        bg = p.schwarz,
        desktop_bg = p.schwarz,
        bg_alt = "#0b0b14",
        bg_sel = "#10142e",
        cursorline_bg = "#10142e",
        float_bg = "#0b0b14",
        border = "#141c66",
        tabline_bg = p.schwarz,
        statusline_bg = "#0b0b14",
        diff_change_bg = "#10142e",
        search_bg = "#10142e",
    }),
    unilight = light(),
    univerylight = light({
        bg = p.weiss,
        bg_alt = p.weiss,
        bg_sel = "#f6f7fb",
        cursorline_bg = "#f6f7fb",
        float_bg = p.weiss,
        border = p.blau20,
        tabline_bg = p.weiss,
        statusline_bg = p.blau20,
        diff_add_bg = "#f0fff4",
        diff_change_bg = "#f5f6fc",
        diff_delete_bg = "#fff0f0",
    }),
    unisand = light({
        -- All background surfaces use Uni sand, with sand/brown shades only
        -- for selection and cursor-line states.
        bg = p.sand,
        desktop_bg = p.sand,
        bg_alt = p.sand,
        bg_sel = p.braun20,
        cursorline_bg = p.braun20,
        float_bg = p.sand,
        fg = p.dunkelblau,
        fg_dim = p.blau,
        muted = p.blau,
        subtle = p.braun60,
        accent = p.blau,
        border = p.braun60,
        heading = p.dunkelblau,
        link = p.blau,
        comment = p.blau,
        string = p.gruen_text,
        number = "#7a5a28",
        constant = p.rot_dunkel,
        func = p.blau,
        keyword = "#7a5a28",
        type = "#7a5a28",
        operator = p.blau,
        preproc = "#7a5a28",
        error = p.rot_dunkel,
        warn = "#7a5a28",
        info = p.blau,
        hint = p.blau,
        ok = p.gruen_text,
        diff_add_bg = p.gruen20,
        diff_change_bg = p.gelb20,
        diff_delete_bg = p.rosa20,
        visual_bg = p.braun20,
        visual_fg = p.dunkelblau,
        search_bg = p.gelb60,
        incsearch_bg = p.gelb,
        incsearch_fg = p.dunkelblau,
        pmenu_sel_bg = p.blau,
        pmenu_sel_fg = p.weiss,
        statusline_bg = p.sand,
        statusline_fg = p.dunkelblau,
        tabline_bg = p.sand,
        tabline_sel_bg = p.sand,
    }),
    unipink = light({
        -- White editor and file picker, with Rosa accents.
        bg = p.weiss,
        desktop_bg = p.weiss,
        bg_alt = p.weiss,
        bg_sel = p.rosa40,
        cursorline_bg = p.rosa20,
        float_bg = p.weiss,
        fg = p.schwarz,
        fg_dim = p.dunkelblau,
        muted = p.blau,
        subtle = p.blau80,
        accent = p.blau,
        border = p.blau80,
        heading = p.dunkelblau,
        link = p.blau,
        comment = p.blau,
        string = p.blau,
        number = p.blau,
        constant = "#a51f29",
        func = p.blau,
        keyword = p.dunkelblau,
        type = p.blau,
        operator = p.blau,
        preproc = p.blau,
        error = "#a51f29",
        warn = p.blau,
        info = p.blau,
        hint = p.blau,
        ok = p.gruen_text,
        diff_add_bg = p.gruen20,
        diff_change_bg = p.gelb20,
        diff_delete_bg = p.rosa20,
        visual_bg = p.rosa,
        visual_fg = p.schwarz,
        search_bg = p.gelb60,
        incsearch_bg = p.gelb,
        incsearch_fg = p.dunkelblau,
        pmenu_sel_bg = p.rosa,
        pmenu_sel_fg = p.schwarz,
        statusline_bg = p.rosa,
        statusline_fg = p.schwarz,
        tabline_bg = p.weiss,
        tabline_sel_bg = p.rosa20,
    }),
    unigreenlight = light({
        -- Soft Grün 20 background with green UI accents and rosa highlights.
        bg = p.gruen20,
        desktop_bg = p.gruen20,
        bg_alt = p.gruen20,
        bg_sel = p.gruen40,
        cursorline_bg = p.gruen40,
        float_bg = p.gruen20,
        fg = p.schwarz,
        fg_dim = p.dunkelblau,
        muted = p.blau,
        subtle = p.blau80,
        accent = p.gruen,
        border = p.gruen,
        heading = p.dunkelblau,
        link = p.blau,
        comment = p.blau,
        string = p.blau,
        number = "#7a5a28",
        constant = p.rot_dunkel,
        func = p.blau,
        keyword = p.dunkelblau,
        type = "#7a5a28",
        operator = p.blau,
        preproc = "#7a5a28",
        error = p.rot_dunkel,
        warn = "#7a5a28",
        info = p.blau,
        hint = "#7a5a28",
        ok = p.gruen_text,
        diff_add_bg = p.gruen20,
        diff_change_bg = p.gelb20,
        diff_delete_bg = p.rosa20,
        visual_bg = p.gruen40,
        visual_fg = p.dunkelblau,
        search_bg = p.gelb60,
        incsearch_bg = p.gelb,
        incsearch_fg = p.dunkelblau,
        pmenu_sel_bg = p.gruen,
        pmenu_sel_fg = p.schwarz,
        statusline_bg = p.gruen,
        statusline_fg = p.schwarz,
        tabline_bg = p.gruen20,
        tabline_sel_bg = p.gruen40,
    }),
    unigreendark = dark({
        -- Deep green surfaces with mint, Uni-green and rosa accents.
        bg = "#001a17",
        desktop_bg = "#001a17",
        bg_alt = "#00241f",
        bg_sel = "#f5c2ed22",
        cursorline_bg = "#00241f",
        float_bg = "#00241f",
        fg = p.gruen20,
        fg_dim = p.gruen40,
        muted = p.gruen60,
        subtle = p.gruen80,
        accent = p.gruen,
        border = p.gruen80,
        heading = p.weiss,
        link = p.gruen,
        comment = p.gruen60,
        string = p.rosa,
        number = p.sand,
        constant = p.rosa,
        func = p.weiss,
        keyword = p.gruen,
        type = p.blau40,
        operator = p.blau40,
        preproc = p.rosa,
        error = p.rot,
        warn = p.gelb,
        info = p.gruen60,
        hint = p.rosa,
        ok = p.gruen,
        diff_add_bg = "#00a08222",
        diff_change_bg = "#ffe86318",
        diff_delete_bg = "#ff525222",
        visual_bg = "#f5c2ed66",
        visual_fg = p.weiss,
        search_bg = p.gelb,
        incsearch_bg = p.gelb,
        incsearch_fg = p.schwarz,
        pmenu_sel_bg = p.rosa,
        pmenu_sel_fg = p.schwarz,
        statusline_bg = "#00241f",
        statusline_fg = p.gruen20,
        tabline_bg = "#001a17",
        tabline_sel_bg = "#00241f",
    }),
}
M.order = { "unilight", "unidark", "univerylight", "univerydark" }

-- Display names, matching the VS Code theme labels (scripts/generate-vscode.lua
-- exposes univerydark as "Uni Dark"; unidark has no VS Code theme).
M.labels = {
    unilight = "Uni Light",
    univerylight = "Uni Very Light",
    unisand = "Uni Sand",
    unipink = "Uni Pink",
    unigreenlight = "Uni Green Light",
    univerydark = "Uni Dark",
    uniblue = "Uni Blue",
    unigreendark = "Uni Green Dark",
    unidark = "Uni Dunkelblau",
}

-- The schemes generated for the Linux desktop (scripts/generate-desktop.lua):
-- the same set as the VS Code themes, so `uni-theme` can switch both.
M.desktop_order = {
    "univerylight",
    "unilight",
    "unisand",
    "unipink",
    "unigreenlight",
    "univerydark",
    "uniblue",
    "unigreendark",
}

-- A copy of theme t with translucent values (#rrggbbaa, as in unigreendark)
-- mixed onto its background, for apps that only take #rrggbb (terminals, i3,
-- rofi, dunst, Spicetify).
function M.solid(t)
    local base = { tonumber(t.bg:sub(2, 3), 16), tonumber(t.bg:sub(4, 5), 16), tonumber(t.bg:sub(6, 7), 16) }
    local out = {}
    for k, v in pairs(t) do
        if type(v) == "string" and v:match("^#%x%x%x%x%x%x%x%x$") then
            local a = tonumber(v:sub(8, 9), 16) / 255
            local mixed = "#"
            for i = 1, 3 do
                local c = tonumber(v:sub(2 * i, 2 * i + 1), 16)
                mixed = mixed .. string.format("%02x", math.floor(c * a + base[i] * (1 - a) + 0.5))
            end
            v = mixed
        end
        out[k] = v
    end
    return out
end

function M.names()
    return vim.deepcopy(M.order)
end

function M.get(name)
    return M.themes[name]
end

function M.setup(opts)
    M.config = vim.tbl_deep_extend("force", M.config, opts or {})
    -- Re-apply if one of our schemes is already active.
    if vim.g.colors_name and M.themes[vim.g.colors_name] then
        M.apply(vim.g.colors_name)
    end
end

-- Highlight groups ---------------------------------------------------------

local function groups(t)
    local g = {
        Normal = { fg = t.fg, bg = t.bg },
        NormalNC = { fg = t.fg_dim, bg = t.bg },
        NormalFloat = { fg = t.fg, bg = t.float_bg },
        FloatBorder = { fg = t.border, bg = t.float_bg },
        FloatTitle = { fg = t.heading, bg = t.float_bg, bold = true },
        FloatFooter = { fg = t.muted, bg = t.float_bg },

        Cursor = { fg = t.bg, bg = t.fg },
        lCursor = { fg = t.bg, bg = t.fg },
        CursorIM = { fg = t.bg, bg = t.fg },
        TermCursor = { fg = t.bg, bg = t.fg },
        CursorLine = { bg = t.cursorline_bg or t.bg_alt },
        CursorColumn = { bg = t.cursorline_bg or t.bg_alt },
        ColorColumn = { bg = t.bg_sel },

        LineNr = { fg = t.muted },
        LineNrAbove = { fg = t.subtle },
        LineNrBelow = { fg = t.subtle },
        CursorLineNr = { fg = t.heading, bold = true },
        SignColumn = { bg = t.bg },
        FoldColumn = { fg = t.muted, bg = t.bg },
        Folded = { fg = t.muted, bg = t.bg_alt },

        EndOfBuffer = { fg = t.bg },
        NonText = { fg = t.subtle },
        SpecialKey = { fg = t.subtle },
        Whitespace = { fg = t.subtle },
        Conceal = { fg = t.subtle },

        Visual = { fg = t.visual_fg, bg = t.visual_bg },
        VisualNOS = { fg = t.visual_fg, bg = t.visual_bg },
        Search = { fg = t.fg, bg = t.search_bg },
        IncSearch = { fg = t.incsearch_fg, bg = t.incsearch_bg },
        CurSearch = { fg = t.incsearch_fg, bg = t.incsearch_bg },
        Substitute = { fg = t.incsearch_fg, bg = t.incsearch_bg },
        MatchParen = { fg = t.ok, bold = true, underline = true },

        Pmenu = { fg = t.fg, bg = t.float_bg },
        PmenuSel = { fg = t.pmenu_sel_fg, bg = t.pmenu_sel_bg, bold = true },
        PmenuKind = { fg = t.string, bg = t.float_bg },
        PmenuKindSel = { fg = t.pmenu_sel_fg, bg = t.pmenu_sel_bg },
        PmenuExtra = { fg = t.muted, bg = t.float_bg },
        PmenuExtraSel = { fg = t.pmenu_sel_fg, bg = t.pmenu_sel_bg },
        PmenuSbar = { bg = t.bg_sel },
        PmenuThumb = { bg = t.subtle },
        PmenuMatch = { fg = t.warn, bold = true },
        PmenuMatchSel = { fg = t.warn, bold = true },

        StatusLine = { fg = t.statusline_fg, bg = t.statusline_bg },
        StatusLineNC = { fg = t.muted, bg = t.bg_alt },
        WinBar = { fg = t.fg, bg = t.bg },
        WinBarNC = { fg = t.muted, bg = t.bg },
        TabLine = { fg = t.muted, bg = t.tabline_bg },
        TabLineFill = { bg = t.tabline_bg },
        TabLineSel = { fg = t.heading, bg = t.tabline_sel_bg, bold = true },
        WinSeparator = { fg = t.border },
        VertSplit = { fg = t.border },

        Title = { fg = t.heading, bold = true },
        Directory = { fg = t.fg_dim },
        ErrorMsg = { fg = t.error },
        WarningMsg = { fg = t.warn },
        MoreMsg = { fg = t.ok },
        Question = { fg = t.warn },
        ModeMsg = { fg = t.fg, bold = true },
        MsgArea = { fg = t.fg, bg = t.bg },
        MsgSeparator = { fg = t.border, bg = t.statusline_bg },
        QuickFixLine = { bg = t.bg_sel },

        DiffAdd = { bg = t.diff_add_bg },
        DiffChange = { bg = t.diff_change_bg },
        DiffDelete = { bg = t.diff_delete_bg },
        DiffText = { fg = t.pmenu_sel_fg, bg = t.pmenu_sel_bg },
        Added = { fg = t.ok },
        Changed = { fg = t.warn },
        Removed = { fg = t.error },

        GitSignsAdd = { fg = t.ok },
        GitSignsChange = { fg = t.warn },
        GitSignsDelete = { fg = t.error },
        GitSignsAddNr = { fg = t.ok },
        GitSignsChangeNr = { fg = t.warn },
        GitSignsDeleteNr = { fg = t.error },

        DiagnosticError = { fg = t.error },
        DiagnosticWarn = { fg = t.warn },
        DiagnosticInfo = { fg = t.info },
        DiagnosticHint = { fg = t.hint },
        DiagnosticOk = { fg = t.ok },
        DiagnosticVirtualTextError = { fg = t.error, bg = t.bg_alt },
        DiagnosticVirtualTextWarn = { fg = t.warn, bg = t.bg_alt },
        DiagnosticVirtualTextInfo = { fg = t.info, bg = t.bg_alt },
        DiagnosticVirtualTextHint = { fg = t.hint, bg = t.bg_alt },
        DiagnosticVirtualTextOk = { fg = t.ok, bg = t.bg_alt },
        DiagnosticUnderlineError = { undercurl = true, sp = t.error },
        DiagnosticUnderlineWarn = { undercurl = true, sp = t.warn },
        DiagnosticUnderlineInfo = { undercurl = true, sp = t.info },
        DiagnosticUnderlineHint = { undercurl = true, sp = t.hint },
        DiagnosticUnderlineOk = { undercurl = true, sp = t.ok },
        DiagnosticFloatingError = { fg = t.error, bg = t.float_bg },
        DiagnosticFloatingWarn = { fg = t.warn, bg = t.float_bg },
        DiagnosticFloatingInfo = { fg = t.info, bg = t.float_bg },
        DiagnosticFloatingHint = { fg = t.hint, bg = t.float_bg },
        DiagnosticFloatingOk = { fg = t.ok, bg = t.float_bg },

        HealthError = { fg = t.error },
        HealthWarning = { fg = t.warn },
        HealthSuccess = { fg = t.ok },
        HealthInfo = { fg = t.info },

        SpellBad = { undercurl = true, sp = t.error },
        SpellCap = { undercurl = true, sp = t.warn },
        SpellRare = { undercurl = true, sp = t.info },
        SpellLocal = { undercurl = true, sp = t.ok },

        -- classic syntax groups -------------------------------------------
        Comment = { fg = t.comment, italic = M.config.italic_comments },
        Constant = { fg = t.constant },
        String = { fg = t.string },
        Character = { fg = t.string },
        Number = { fg = t.number },
        Boolean = { fg = t.constant },
        Float = { fg = t.number },
        Identifier = { fg = t.fg },
        Function = { fg = t.func },
        Statement = { fg = t.keyword },
        Conditional = { fg = t.keyword },
        Repeat = { fg = t.keyword },
        Label = { fg = t.keyword },
        Operator = { fg = t.operator },
        Keyword = { fg = t.keyword },
        Exception = { fg = t.keyword },
        PreProc = { fg = t.preproc },
        Include = { fg = t.preproc },
        Define = { fg = t.preproc },
        Macro = { fg = t.preproc },
        PreCondit = { fg = t.preproc },
        Type = { fg = t.type },
        StorageClass = { fg = t.type },
        Structure = { fg = t.type },
        Typedef = { fg = t.type },
        Special = { fg = t.constant },
        SpecialChar = { fg = t.constant },
        Tag = { fg = t.error },
        Delimiter = { fg = t.operator },
        SpecialComment = { fg = t.muted },
        Debug = { fg = t.error },
        Underlined = { fg = t.link or t.accent, underline = true },
        Ignore = { fg = t.subtle },
        Error = { fg = t.error, bold = true },
        Todo = { fg = t.warn, bold = true, italic = true },

        -- treesitter ------------------------------------------------------
        ["@comment"] = { link = "Comment" },
        ["@comment.documentation"] = { link = "Comment" },
        ["@comment.error"] = { fg = t.error, bold = true },
        ["@comment.warning"] = { fg = t.warn, bold = true },
        ["@comment.todo"] = { link = "Todo" },
        ["@comment.note"] = { fg = t.info, bold = true },

        ["@constant"] = { link = "Constant" },
        ["@constant.builtin"] = { fg = t.constant, italic = true },
        ["@constant.macro"] = { link = "PreProc" },
        ["@module"] = { fg = t.type },
        ["@module.builtin"] = { fg = t.constant },
        ["@label"] = { link = "Label" },

        ["@string"] = { link = "String" },
        ["@string.regexp"] = { fg = t.string },
        ["@string.escape"] = { fg = t.constant },
        ["@string.special"] = { fg = t.constant },
        ["@string.special.symbol"] = { fg = t.constant },
        ["@string.special.url"] = { fg = t.link or t.accent, underline = true },
        ["@character"] = { link = "Character" },
        ["@character.special"] = { fg = t.constant },
        ["@boolean"] = { link = "Boolean" },
        ["@number"] = { link = "Number" },
        ["@number.float"] = { link = "Float" },

        ["@variable"] = { fg = t.fg },
        ["@variable.builtin"] = { fg = t.constant },
        ["@variable.parameter"] = { fg = t.fg_dim },
        ["@variable.parameter.builtin"] = { fg = t.constant },
        ["@variable.member"] = { fg = t.fg_dim },
        ["@property"] = { fg = t.fg_dim },
        ["@field"] = { fg = t.fg_dim },

        ["@function"] = { link = "Function" },
        ["@function.builtin"] = { fg = t.constant },
        ["@function.call"] = { fg = t.func },
        ["@function.macro"] = { link = "PreProc" },
        ["@function.method"] = { fg = t.func },
        ["@function.method.call"] = { fg = t.func },
        ["@constructor"] = { fg = t.type },

        ["@operator"] = { link = "Operator" },
        ["@keyword"] = { link = "Keyword" },
        ["@keyword.function"] = { link = "Keyword" },
        ["@keyword.return"] = { link = "Keyword" },
        ["@keyword.operator"] = { link = "Operator" },
        ["@keyword.import"] = { link = "PreProc" },
        ["@keyword.type"] = { link = "Keyword" },
        ["@keyword.modifier"] = { link = "Keyword" },
        ["@keyword.repeat"] = { link = "Repeat" },
        ["@keyword.conditional"] = { link = "Conditional" },
        ["@keyword.exception"] = { link = "Exception" },
        ["@conditional"] = { link = "Conditional" },
        ["@repeat"] = { link = "Repeat" },
        ["@exception"] = { link = "Exception" },

        ["@type"] = { link = "Type" },
        ["@type.builtin"] = { fg = t.type, italic = true },
        ["@type.qualifier"] = { link = "Keyword" },
        ["@type.definition"] = { link = "Type" },
        ["@attribute"] = { link = "PreProc" },
        ["@attribute.builtin"] = { fg = t.constant },

        ["@punctuation"] = { fg = t.operator },
        ["@punctuation.bracket"] = { fg = t.operator },
        ["@punctuation.delimiter"] = { fg = t.operator },
        ["@punctuation.special"] = { fg = t.constant },

        ["@tag"] = { link = "Tag" },
        ["@tag.attribute"] = { fg = t.type },
        ["@tag.delimiter"] = { fg = t.operator },
        ["@tag.builtin"] = { fg = t.error },

        ["@markup.heading"] = { fg = t.heading, bold = true },
        ["@markup.heading.1"] = { fg = t.heading, bold = true },
        ["@markup.heading.2"] = { fg = t.accent, bold = true },
        ["@markup.italic"] = { italic = true },
        ["@markup.strong"] = { bold = true },
        ["@markup.strikethrough"] = { strikethrough = true },
        ["@markup.underline"] = { underline = true },
        ["@markup.link"] = { fg = t.link or t.accent, underline = true },
        ["@markup.link.label"] = { fg = t.link or t.accent },
        ["@markup.link.url"] = { fg = t.link or t.accent, underline = true },
        ["@markup.raw"] = { fg = t.string },
        ["@markup.raw.block"] = { fg = t.string },
        ["@markup.list"] = { fg = t.keyword },
        ["@markup.quote"] = { fg = t.muted, italic = true },

        ["@diff.plus"] = { fg = t.ok },
        ["@diff.minus"] = { fg = t.error },
        ["@diff.delta"] = { fg = t.warn },

        ["@lsp.type.class"] = { link = "Type" },
        ["@lsp.type.enum"] = { link = "Type" },
        ["@lsp.type.interface"] = { link = "Type" },
        ["@lsp.type.struct"] = { link = "Type" },
        ["@lsp.type.type"] = { link = "Type" },
        ["@lsp.type.typeParameter"] = { fg = t.type, italic = true },
        ["@lsp.type.parameter"] = { link = "@variable.parameter" },
        ["@lsp.type.property"] = { link = "@property" },
        ["@lsp.type.function"] = { link = "Function" },
        ["@lsp.type.method"] = { link = "Function" },
        ["@lsp.type.variable"] = { link = "@variable" },
        ["@lsp.type.keyword"] = { link = "Keyword" },
        ["@lsp.type.comment"] = { link = "Comment" },
        ["@lsp.type.string"] = { link = "String" },
        ["@lsp.type.number"] = { link = "Number" },
        ["@lsp.type.regexp"] = { link = "@string.regexp" },
        ["@lsp.type.operator"] = { link = "Operator" },

        -- plugins / UI ----------------------------------------------------
        IblIndent = { fg = t.subtle },
        IblScope = { fg = t.accent },
        IndentBlanklineChar = { fg = t.subtle },
        IndentBlanklineContextChar = { fg = t.accent },

        BufferLineFill = { bg = t.tabline_bg },
        BufferLineBackground = { fg = t.muted, bg = t.tabline_bg },
        BufferLineBufferSelected = { fg = t.heading, bg = t.tabline_sel_bg, bold = true },
        BufferLineBufferVisible = { fg = t.fg_dim, bg = t.tabline_bg },
        BufferLineSeparator = { fg = t.border, bg = t.tabline_bg },
        BufferLineIndicatorSelected = { fg = t.ok, bg = t.tabline_sel_bg },

        TelescopeNormal = { fg = t.fg, bg = t.float_bg },
        TelescopeBorder = { fg = t.border, bg = t.float_bg },
        TelescopeTitle = { fg = t.heading, bg = t.float_bg, bold = true },
        TelescopeSelection = { fg = t.fg, bg = t.bg_sel },
        TelescopeSelectionCaret = { fg = t.ok, bg = t.bg_sel },
        TelescopeMatching = { fg = t.warn, bold = true },
        TelescopePromptNormal = { fg = t.fg, bg = t.float_bg },
        TelescopePromptBorder = { fg = t.border, bg = t.float_bg },

        LazyNormal = { fg = t.fg, bg = t.float_bg },
        LazyButton = { fg = t.fg, bg = t.bg_sel },
        LazyButtonActive = { fg = t.pmenu_sel_fg, bg = t.pmenu_sel_bg, bold = true },
        LazyH1 = { fg = t.pmenu_sel_fg, bg = t.pmenu_sel_bg, bold = true },
        LazySpecial = { fg = t.string },
        LazyProgressDone = { fg = t.ok },
        LazyProgressTodo = { fg = t.subtle },

        WhichKey = { fg = t.keyword },
        WhichKeyGroup = { fg = t.accent },
        WhichKeyDesc = { fg = t.fg },
        WhichKeySeparator = { fg = t.muted },
        WhichKeyFloat = { bg = t.float_bg },
        WhichKeyBorder = { fg = t.border, bg = t.float_bg },

        NoiceCmdline = { fg = t.fg, bg = t.float_bg },
        NoiceCmdlineIcon = { fg = t.accent },
        NoiceCmdlinePopupBorder = { fg = t.border, bg = t.float_bg },
        NoiceCmdlinePopupTitle = { fg = t.heading, bold = true },
        NoiceConfirm = { fg = t.fg, bg = t.float_bg },
        NoiceConfirmBorder = { fg = t.border, bg = t.float_bg },
        NoiceMini = { fg = t.fg, bg = t.statusline_bg },

        SnacksNotifierInfo = { fg = t.info, bg = t.float_bg },
        SnacksNotifierWarn = { fg = t.warn, bg = t.float_bg },
        SnacksNotifierError = { fg = t.error, bg = t.float_bg },
        SnacksNotifierBorder = { fg = t.border, bg = t.float_bg },
        SnacksNotifierTitle = { fg = t.heading, bold = true },
        SnacksPicker = { fg = t.fg, bg = t.float_bg },
        SnacksPickerBorder = { fg = t.border, bg = t.float_bg },
        SnacksPickerTitle = { fg = t.heading, bold = true },
        SnacksPickerMatch = { fg = t.warn, bold = true },
        SnacksPickerDir = { fg = t.muted },
        SnacksPickerFile = { fg = t.fg },
        SnacksPickerRow = { fg = t.muted },
        SnacksPickerCol = { fg = t.muted },
    }

    if M.config.transparent then
        for _, name in ipairs({
            "Normal",
            "NormalNC",
            "NormalFloat",
            "SignColumn",
            "EndOfBuffer",
            "MsgArea",
        }) do
            if g[name] then
                g[name].bg = "NONE"
            end
        end
    end

    return g
end

-- Terminal ANSI palette ----------------------------------------------------

local function terminal_colors(t)
    local dark = t.background == "dark"
    return {
        [0] = t.bg,
        [1] = t.error,
        [2] = t.ok,
        [3] = t.warn,
        [4] = t.accent,
        [5] = p.rosa,
        [6] = t.info,
        [7] = t.fg,
        [8] = t.subtle,
        [9] = t.error,
        [10] = t.ok,
        [11] = dark and p.gelb60 or p.gelb,
        [12] = dark and p.blau40 or p.blau,
        [13] = p.rosa,
        [14] = t.info,
        [15] = dark and p.weiss or p.schwarz,
    }
end

function M.apply(name)
    local t = M.themes[name]
    if not t then
        error(("unknown ProgLang colourscheme %q"):format(tostring(name)))
    end

    vim.o.termguicolors = true
    vim.o.background = t.background
    vim.cmd("hi clear")
    if vim.fn.exists("syntax_on") == 1 then
        vim.cmd("syntax reset")
    end
    vim.g.colors_name = name

    for group, spec in pairs(groups(t)) do
        vim.api.nvim_set_hl(0, group, spec)
    end

    if M.config.terminal_colors then
        local term = terminal_colors(t)
        for i = 0, 15 do
            vim.g["terminal_color_" .. i] = term[i]
        end
    end

    return t
end

-- Lualine ----------------------------------------------------------------
-- lualine's "auto" theme resolves the colourscheme name to
-- lua/lualine/themes/<name>.lua, which calls back into this function.

function M.lualine(name)
    local t = M.themes[name] or M.themes.unidark
    local function a(color)
        return { fg = t.on_accent, bg = color, gui = "bold" }
    end
    local function b(color)
        return { fg = t.fg_dim, bg = t.statusline_bg }
    end
    local c = { fg = t.muted, bg = t.bg }
    return {
        normal = { a = a(t.pmenu_sel_bg), b = b(), c = c },
        insert = { a = a(t.ok), b = b(), c = c },
        visual = { a = a(t.visual_bg), b = b(), c = c },
        replace = { a = a(t.error), b = b(), c = c },
        command = { a = a(t.warn), b = b(), c = c },
        terminal = { a = a(t.info), b = b(), c = c },
        inactive = {
            a = { fg = t.muted, bg = t.bg_alt },
            b = { fg = t.muted, bg = t.bg_alt },
            c = { fg = t.muted, bg = t.bg_alt },
        },
    }
end

return M
