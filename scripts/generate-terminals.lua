-- Generate terminal colour schemes from the proglang_colors palette.
--
-- Usage (from the repo root):
--   nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-terminals.lua terminals

local colors = require("proglang_colors")
local p = colors.palette

local out = (arg and arg[1]) or "terminals"
vim.fn.mkdir(out, "p")

local labels = colors.labels

-- The editor schemes plus the desktop ones (uni-theme links the terminal
-- files of the active desktop scheme).
local names = colors.names()
for _, name in ipairs(colors.desktop_order) do
    if not vim.tbl_contains(names, name) then
        names[#names + 1] = name
    end
end

local function hex_to_rgb(hex)
    hex = hex:gsub("#", "")
    return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
end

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

    -- Light: stronger, higher-contrast ANSI palette.
    return {
        t.fg, -- 0 black
        t.error, -- 1 red
        t.ok, -- 2 green
        t.warn, -- 3 yellow
        t.accent, -- 4 blue
        t.preproc, -- 5 magenta
        t.info, -- 6 cyan
        t.border, -- 7 white
        t.muted, -- 8 bright black
        p.rot, -- 9 bright red
        p.gruen, -- 10 bright green
        p.orange, -- 11 bright yellow
        t.func, -- 12 bright blue
        p.lila, -- 13 bright magenta
        p.cyan, -- 14 bright cyan
        p.weiss, -- 15 bright white
    }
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

local function fill(template, values)
    return (template:gsub("@([A-Z_]+)@", function(key)
        return values[key] or error("missing placeholder " .. key)
    end))
end

local function alacritty(t, a, label)
    return ([[
# %s — Alacritty

[colors.primary]
background = "%s"
foreground = "%s"

[colors.cursor]
text = "%s"
cursor = "%s"

[colors.selection]
text = "%s"
background = "%s"

[colors.normal]
black = "%s"
red = "%s"
green = "%s"
yellow = "%s"
blue = "%s"
magenta = "%s"
cyan = "%s"
white = "%s"

[colors.bright]
black = "%s"
red = "%s"
green = "%s"
yellow = "%s"
blue = "%s"
magenta = "%s"
cyan = "%s"
white = "%s"
]]):format(
        label,
        t.bg,
        t.fg,
        t.bg,
        t.fg,
        t.visual_fg,
        t.visual_bg,
        a[1],
        a[2],
        a[3],
        a[4],
        a[5],
        a[6],
        a[7],
        a[8],
        a[9],
        a[10],
        a[11],
        a[12],
        a[13],
        a[14],
        a[15],
        a[16]
    )
end

local function kitty(t, a, label)
    local lines = {
        "# " .. label .. " — Kitty",
        "background " .. t.bg,
        "foreground " .. t.fg,
        "cursor " .. t.fg,
        "cursor_text_color " .. t.bg,
        "selection_background " .. t.visual_bg,
        "selection_foreground " .. t.visual_fg,
        "",
    }
    for i = 0, 15 do
        lines[#lines + 1] = ("color%d %s"):format(i, a[i + 1])
    end
    return table.concat(lines, "\n") .. "\n"
end

local function ghostty(t, a, label)
    local lines = {
        "# " .. label .. " — Ghostty",
        "background = " .. t.bg,
        "foreground = " .. t.fg,
        "cursor-color = " .. t.fg,
        "cursor-text = " .. t.bg,
        "selection-background = " .. t.visual_bg,
        "selection-foreground = " .. t.visual_fg,
        "",
    }
    for i = 0, 15 do
        lines[#lines + 1] = ("palette = %d=%s"):format(i, a[i + 1])
    end
    return table.concat(lines, "\n") .. "\n"
end

local function wezterm(t, a, label)
    return ([[
-- %s — WezTerm
return {
    foreground = "%s",
    background = "%s",
    cursor_bg = "%s",
    cursor_fg = "%s",
    cursor_border = "%s",
    selection_bg = "%s",
    selection_fg = "%s",
    ansi = {
        "%s", "%s", "%s", "%s",
        "%s", "%s", "%s", "%s",
    },
    brights = {
        "%s", "%s", "%s", "%s",
        "%s", "%s", "%s", "%s",
    },
}
]]):format(
        label,
        t.fg,
        t.bg,
        t.fg,
        t.bg,
        t.fg,
        t.visual_bg,
        t.visual_fg,
        a[1],
        a[2],
        a[3],
        a[4],
        a[5],
        a[6],
        a[7],
        a[8],
        a[9],
        a[10],
        a[11],
        a[12],
        a[13],
        a[14],
        a[15],
        a[16]
    )
end

local function iterm_color(name, hex)
    local r, g, b = hex_to_rgb(hex)
    return ([[
        <key>%s</key>
        <dict>
            <key>Alpha Component</key>
            <real>1.0</real>
            <key>Blue Component</key>
            <real>%.10f</real>
            <key>Green Component</key>
            <real>%.10f</real>
            <key>Red Component</key>
            <real>%.10f</real>
        </dict>]]):format(name, b / 255, g / 255, r / 255)
end

local function iterm(t, a)
    local parts = {
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">',
        '<plist version="1.0">',
        "<dict>",
    }
    for i = 0, 15 do
        parts[#parts + 1] = iterm_color("Ansi " .. i .. " Color", a[i + 1])
    end
    parts[#parts + 1] = iterm_color("Background Color", t.bg)
    parts[#parts + 1] = iterm_color("Foreground Color", t.fg)
    parts[#parts + 1] = iterm_color("Bold Color", t.heading)
    parts[#parts + 1] = iterm_color("Cursor Color", t.fg)
    parts[#parts + 1] = iterm_color("Cursor Text Color", t.bg)
    parts[#parts + 1] = iterm_color("Selection Color", t.visual_bg)
    parts[#parts + 1] = iterm_color("Selected Text Color", t.visual_fg)
    parts[#parts + 1] = "</dict>"
    parts[#parts + 1] = "</plist>"
    return table.concat(parts, "\n") .. "\n"
end

local function windows_terminal(t, a, label)
    return encode({
        name = label,
        background = t.bg,
        foreground = t.fg,
        cursorColor = t.fg,
        selectionBackground = t.visual_bg,
        black = a[1],
        red = a[2],
        green = a[3],
        yellow = a[4],
        blue = a[5],
        purple = a[6],
        cyan = a[7],
        white = a[8],
        brightBlack = a[9],
        brightRed = a[10],
        brightGreen = a[11],
        brightYellow = a[12],
        brightBlue = a[13],
        brightPurple = a[14],
        brightCyan = a[15],
        brightWhite = a[16],
    }) .. "\n"
end

local function xresources(t, a, label)
    local lines = {
        "! " .. label .. " — Xresources",
        "*.background: " .. t.bg,
        "*.foreground: " .. t.fg,
        "*.cursorColor: " .. t.fg,
        "*.cursorColor2: " .. t.bg,
        "*.colorBD: " .. t.heading,
        "*.colorUL: " .. t.fg,
        "",
    }
    for i = 0, 15 do
        lines[#lines + 1] = ("*.color%d: %s"):format(i, a[i + 1])
    end
    return table.concat(lines, "\n") .. "\n"
end

local function decimal(hex)
    local r, g, b = hex_to_rgb(hex)
    return ("%d,%d,%d"):format(r, g, b)
end

local function konsole(t, a, label)
    local lines = {
        "[Background]",
        "Color=" .. decimal(t.bg),
        "",
        "[BackgroundFaint]",
        "Color=" .. decimal(t.bg),
        "",
        "[BackgroundIntense]",
        "Color=" .. decimal(t.bg_alt),
        "",
        "[Foreground]",
        "Color=" .. decimal(t.fg),
        "",
        "[ForegroundFaint]",
        "Color=" .. decimal(t.muted),
        "",
        "[ForegroundIntense]",
        "Color=" .. decimal(t.heading),
        "",
    }
    for i = 0, 7 do
        lines[#lines + 1] = ("[Color%d]"):format(i)
        lines[#lines + 1] = "Color=" .. decimal(a[i + 1])
        lines[#lines + 1] = ""
        lines[#lines + 1] = ("[Color%dIntense]"):format(i)
        lines[#lines + 1] = "Color=" .. decimal(a[i + 9])
        lines[#lines + 1] = ""
    end
    lines[#lines + 1] = "[General]"
    lines[#lines + 1] = "Description=" .. label
    lines[#lines + 1] = "Opacity=1"
    return table.concat(lines, "\n") .. "\n"
end

local zsh = [[
# proglang.zsh-theme — Uni Freiburg prompt for oh-my-zsh.
# Uses the terminal ANSI palette, so it matches any Uni terminal scheme.

setopt prompt_subst

autoload -Uz add-zsh-hook vcs_info
add-zsh-hook precmd vcs_info
zstyle ':vcs_info:git:*' formats ' %F{13}(%b)%f'

PROMPT='
%F{10}%n%f@%F{4}%m%f %F{11}%~%f${vcs_info_msg_0_}
%(?.%F{10}λ%f.%F{9}λ%f) '

RPROMPT='%F{6}%D{%H:%M}%f'
]]

local zsh_ghostty = [=[
# proglang-ghostty.zsh-theme — explicit Uni Freiburg prompt for oh-my-zsh.
#
# Unlike proglang.zsh-theme, this variant uses 24-bit Uni colours instead of
# terminal ANSI colours, so it keeps its look even when the Ghostty theme uses
# a different palette. It picks Uni Dark or Uni Light automatically.
#
# Override the detection with:
#   PROGLANG_GHOSTTY_MODE=dark   # or light

setopt prompt_subst

autoload -Uz add-zsh-hook vcs_info
add-zsh-hook precmd _proglang_ghostty_colors
add-zsh-hook precmd vcs_info
add-zsh-hook precmd _proglang_ghostty_prompt

_proglang_ghostty_mode() {
    local mode="${PROGLANG_GHOSTTY_MODE:-}"
    case "${mode:l}" in
        dark | light)
            print -r -- "${mode:l}"
            return
            ;;
    esac

    if [[ -n "${COLORFGBG:-}" ]]; then
        local background="${COLORFGBG##*;}"
        if [[ "$background" =~ '^[0-9]+$' ]]; then
            if ((background >= 8)); then
                print light
            else
                print dark
            fi
            return
        fi
    fi

    if [[ "$OSTYPE" == darwin* ]] && command -v defaults >/dev/null 2>&1; then
        if [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" == "Dark" ]]; then
            print dark
        else
            print light
        fi
        return
    fi

    print dark
}

_proglang_ghostty_colors() {
    if [[ "$(_proglang_ghostty_mode)" == light ]]; then
        typeset -g _pg_user='@LIGHT_USER@'
        typeset -g _pg_host='@LIGHT_HOST@'
        typeset -g _pg_path='@LIGHT_PATH@'
        typeset -g _pg_git='@LIGHT_GIT@'
        typeset -g _pg_ok='@LIGHT_OK@'
        typeset -g _pg_error='@LIGHT_ERROR@'
        typeset -g _pg_time='@LIGHT_TIME@'
        typeset -g _pg_sep='@LIGHT_SEP@'
    else
        typeset -g _pg_user='@DARK_USER@'
        typeset -g _pg_host='@DARK_HOST@'
        typeset -g _pg_path='@DARK_PATH@'
        typeset -g _pg_git='@DARK_GIT@'
        typeset -g _pg_ok='@DARK_OK@'
        typeset -g _pg_error='@DARK_ERROR@'
        typeset -g _pg_time='@DARK_TIME@'
        typeset -g _pg_sep='@DARK_SEP@'
    fi

    zstyle ':vcs_info:git:*' formats " %F{$_pg_git}(%b)%f"
}

_proglang_ghostty_prompt() {
    PROMPT="
%F{$_pg_user}%n%f%F{$_pg_sep}@%f%F{$_pg_host}%m%f %F{$_pg_path}%~%f\${vcs_info_msg_0_}
%(?.%F{$_pg_ok}λ%f.%F{$_pg_error}λ%f) "
    RPROMPT="%F{$_pg_time}%D{%H:%M}%f"
}

_proglang_ghostty_colors
_proglang_ghostty_prompt
]=]

for _, name in ipairs(names) do
    local t = colors.solid(colors.get(name))
    local label = labels[name] or name
    local a = ansi(t)

    write(out .. "/alacritty/" .. name .. ".toml", alacritty(t, a, label))
    write(out .. "/kitty/" .. name .. ".conf", kitty(t, a, label))
    write(out .. "/wezterm/" .. name .. ".lua", wezterm(t, a, label))
    write(out .. "/ghostty/" .. name .. ".conf", ghostty(t, a, label))
    write(out .. "/iterm2/" .. name .. ".itermcolors", iterm(t, a))
    write(out .. "/windows-terminal/" .. name .. ".json", windows_terminal(t, a, label))
    write(out .. "/xresources/" .. name .. ".Xresources", xresources(t, a, label))
    write(out .. "/konsole/" .. name .. ".colorscheme", konsole(t, a, label))
end

write(out .. "/oh-my-zsh/proglang.zsh-theme", zsh)

local dark = colors.solid(colors.get("univerydark"))
local light = colors.solid(colors.get("unilight"))
write(
    out .. "/oh-my-zsh/proglang-ghostty.zsh-theme",
    fill(zsh_ghostty, {
        DARK_USER = dark.ok,
        DARK_HOST = dark.muted,
        DARK_PATH = dark.number,
        DARK_GIT = dark.preproc,
        DARK_OK = dark.ok,
        DARK_ERROR = dark.error,
        DARK_TIME = dark.info,
        DARK_SEP = dark.muted,
        LIGHT_USER = p.gruen_text,
        LIGHT_HOST = light.fg_dim,
        LIGHT_PATH = light.number,
        LIGHT_GIT = light.preproc,
        LIGHT_OK = p.gruen_text,
        LIGHT_ERROR = light.error,
        LIGHT_TIME = light.info,
        LIGHT_SEP = light.muted,
    })
)
