-- Generate OMP themes from the proglang_colors palette.
--
-- Usage (from the repo root):
--   nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-omp.lua omp/themes

local colors = require("proglang_colors")
local p = colors.palette

local out = (arg and arg[1]) or "omp/themes"
vim.fn.mkdir(out, "p")

-- The editor schemes plus the desktop ones, matching the terminal/tmux set.
local names = colors.names()
for _, name in ipairs(colors.desktop_order) do
    if not vim.tbl_contains(names, name) then
        names[#names + 1] = name
    end
end

local SCHEMA = "https://raw.githubusercontent.com/can1357/oh-my-pi/main/packages/coding-agent/theme-schema.json"

local function hex_to_rgb(hex)
    hex = hex:gsub("#", "")
    return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
end

local function luminance(hex)
    local r, g, b = hex_to_rgb(hex)

    local function channel(c)
        c = c / 255
        return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
    end

    return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b)
end

local function contrast(a, b)
    local first, second = luminance(a), luminance(b)
    if first < second then
        first, second = second, first
    end
    return (first + 0.05) / (second + 0.05)
end

local function best_on(background)
    if contrast("#ffffff", background) >= contrast("#000000", background) then
        return "#ffffff"
    end
    return "#000000"
end

local function readable(foreground, background, fallback)
    if contrast(foreground, background) >= 4.5 then
        return foreground
    end
    if fallback and contrast(fallback, background) >= 4.5 then
        return fallback
    end
    return best_on(background)
end

local function visible(foreground, background, fallback)
    if contrast(foreground, background) >= 3.0 then
        return foreground
    end
    if fallback and contrast(fallback, background) >= 3.0 then
        return fallback
    end
    return best_on(background)
end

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

local function write(path, content)
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    local file = assert(io.open(path, "w"))
    file:write(content)
    file:close()
    print("wrote " .. path)
end

-- Same ANSI palette as scripts/generate-terminals.lua so terminals and OMP
-- agree on the 16 colours, including colorful Markdown and agent names.
local function ansi(t)
    if t.background == "dark" then
        return {
            t.bg,
            t.error,
            t.ok,
            t.warn,
            t.accent,
            t.constant,
            t.info,
            t.fg,
            t.subtle,
            t.error,
            t.ok,
            p.gelb60,
            p.blau40,
            t.preproc,
            t.info,
            p.weiss,
        }
    end

    return {
        t.fg,
        t.error,
        t.ok,
        t.warn,
        t.accent,
        t.preproc,
        t.info,
        t.border,
        t.muted,
        p.rot,
        p.gruen,
        p.orange,
        t.func,
        p.lila,
        p.cyan,
        p.weiss,
    }
end

local function omp_theme(t, name)
    local bg = t.bg
    local surface = t.statusline_bg or t.bg_alt or bg
    local surface_fg = t.statusline_fg or t.fg
    local float_bg = t.float_bg or t.bg_alt or bg
    local alt = t.bg_alt or bg
    local sel = t.bg_sel or alt

    local text = readable(t.fg, bg, best_on(bg))
    local accent = readable(t.accent, bg, t.fg_dim)
    local border = visible(t.border, bg, t.muted)
    local border_muted = visible(t.subtle, bg, t.muted)
    local success = readable(t.ok, bg, t.background == "dark" and p.gruen or p.gruen_text)
    local error = readable(t.error, bg, text)
    local warning = readable(t.warn, bg, text)
    local muted = readable(t.muted, bg, t.fg_dim)
    local dim = readable(t.subtle, bg, muted)
    local comment = readable(t.comment, bg, muted)
    local string = readable(t.string, bg, success)
    local number = readable(t.number, bg, text)
    local func = readable(t.func, bg, text)
    local keyword = readable(t.keyword, bg, text)
    local type_colour = readable(t.type, bg, text)
    local operator = readable(t.operator, bg, t.fg_dim)
    local preproc = readable(t.preproc, bg, keyword)
    local link = readable(t.link, bg, accent)
    local heading = readable(t.heading, bg, accent)
    local info = readable(t.info, bg, accent)
    local hint = readable(t.hint, bg, preproc)
    local constant = readable(t.constant, bg, error)
    local variable = readable(t.fg_dim, bg, text)

    local function on_status(colour)
        return readable(colour, surface, surface_fg)
    end

    return {
        ["$schema"] = SCHEMA,
        name = name,
        colors = {
            -- Core text and borders
            accent = accent,
            border = border,
            borderAccent = visible(accent, bg, border),
            borderMuted = border_muted,
            success = success,
            error = error,
            warning = warning,
            muted = muted,
            dim = dim,
            text = text,
            assistantMessageText = text,
            thinkingText = muted,

            -- Background blocks
            selectedBg = sel,
            userMessageBg = alt,
            customMessageBg = float_bg,
            toolPendingBg = alt,
            toolSuccessBg = t.diff_add_bg or alt,
            toolErrorBg = t.diff_delete_bg or alt,
            statusLineBg = surface,

            -- Message/tool text
            userMessageText = readable(t.fg, alt, text),
            customMessageText = readable(t.fg, float_bg, text),
            customMessageLabel = readable(preproc, float_bg, accent),
            toolTitle = text,
            toolOutput = readable(variable, alt, text),

            -- Markdown
            mdHeading = heading,
            mdLink = link,
            mdExtensionLink = hint,
            mdLinkUrl = muted,
            mdCode = constant,
            mdCodeBlock = func,
            mdCodeBlockBorder = border_muted,
            mdQuote = muted,
            mdQuoteBorder = border_muted,
            mdHr = border_muted,
            mdListBullet = accent,

            -- Tool diffs + syntax highlighting
            toolDiffAdded = success,
            toolDiffRemoved = error,
            toolDiffContext = muted,
            syntaxComment = comment,
            syntaxKeyword = keyword,
            syntaxFunction = func,
            syntaxVariable = variable,
            syntaxString = string,
            syntaxNumber = number,
            syntaxType = type_colour,
            syntaxOperator = operator,
            syntaxPunctuation = readable(t.operator, bg, variable),

            -- Mode/thinking borders
            thinkingOff = dim,
            thinkingMinimal = muted,
            thinkingLow = accent,
            thinkingMedium = info,
            thinkingHigh = preproc,
            thinkingXhigh = hint,
            thinkingMax = constant,
            thinkingPersistent = keyword,
            bashMode = success,
            pythonMode = warning,
            btwMode = accent,

            -- Status line segment colors
            statusLineSep = on_status(muted),
            statusLineModel = on_status(preproc),
            statusLinePath = on_status(accent),
            statusLineGitClean = on_status(success),
            statusLineGitDirty = on_status(warning),
            statusLineContext = on_status(info),
            statusLineSpend = on_status(link),
            statusLineStaged = on_status(success),
            statusLineDirty = on_status(warning),
            statusLineUntracked = on_status(error),
            statusLineOutput = on_status(variable),
            statusLineCost = on_status(number),
            statusLineSubagents = on_status(preproc),
        },
        export = {
            pageBg = bg,
            cardBg = float_bg,
            infoBg = surface,
        },
        terminal = {
            background = bg,
            foreground = text,
            chrome = surface,
            widget = float_bg,
            ansi = ansi(t),
        },
    }
end

for _, name in ipairs(names) do
    local theme = colors.solid(colors.get(name))
    write(out .. "/" .. name .. ".json", encode(omp_theme(theme, name)) .. "\n")
end
