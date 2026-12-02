-- Generate Chrome themes from the proglang_colors palette.
--
-- Usage (from the repo root):
--   nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-chrome.lua chrome

local colors = require("proglang_colors")
local palette = colors.palette

local out = (arg and arg[1]) or "chrome"
vim.fn.mkdir(out, "p")

local labels = {
    unilight = "Uni Light",
    unidark = "Uni Dark",
    univerylight = "Uni Very Light",
    univerydark = "Uni Very Dark",
}

local OUTLINE = "#00a082"

local function rgb(hex)
    hex = hex:gsub("#", "")
    return {
        tonumber(hex:sub(1, 2), 16),
        tonumber(hex:sub(3, 4), 16),
        tonumber(hex:sub(5, 6), 16),
    }
end

local function darken(hex, factor)
    local c = rgb(hex)
    return string.format(
        "#%02x%02x%02x",
        math.floor(c[1] * factor + 0.5),
        math.floor(c[2] * factor + 0.5),
        math.floor(c[3] * factor + 0.5)
    )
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

local function manifest(label, t, outlined)
    local dark = t.background == "dark"
    local accent = dark and palette.gruen or palette.gruen_dunkel
    -- Chrome merges the tab strip and the toolbar into one top chrome. Mirror
    -- the VS Code surfaces: on dark themes the tab strip is the darkest
    -- surface, on light themes it is the Uni-blue band. The active tab lifts
    -- onto the toolbar colour, and the omnibox is a distinct input surface.
    -- Chrome ignores tab separators and NTP section colours, so depth has to
    -- come from layering.
    local strip = dark and darken(t.bg, 0.5) or palette.blau40
    local strip_text = dark and t.muted or palette.dunkelblau
    local toolbar = dark and (t.bg_alt or t.bg) or (t.statusline_bg or t.bg_alt or t.bg)
    local input_bg = dark and (t.bg_sel or t.bg_alt or t.bg) or (t.bg_alt or t.bg)
    local c = {
        frame = rgb(strip),
        frame_inactive = rgb(strip),
        frame_incognito = rgb(strip),
        frame_incognito_inactive = rgb(strip),
        toolbar = rgb(toolbar),
        toolbar_text = rgb(t.heading),
        toolbar_button_icon = rgb(accent),
        tab_text = rgb(t.heading),
        tab_background_text = rgb(strip_text),
        tab_background_text_inactive = rgb(strip_text),
        tab_background_text_incognito = rgb(strip_text),
        tab_background_text_incognito_inactive = rgb(strip_text),
        background_tab = rgb(strip),
        background_tab_inactive = rgb(strip),
        background_tab_incognito = rgb(strip),
        background_tab_incognito_inactive = rgb(strip),
        bookmark_text = rgb(t.fg),
        ntp_background = rgb(t.bg),
        ntp_text = rgb(t.fg),
        ntp_link = rgb(t.link or t.accent),
        ntp_header = rgb(accent),
        omnibox_background = rgb(input_bg),
        omnibox_text = rgb(t.fg),
        button_background = rgb(input_bg),
    }

    if outlined then
        c.tab_text = rgb(accent)
        c.toolbar_text = rgb(accent)
        c.ntp_link = rgb(accent)
    end

    return {
        manifest_version = 3,
        name = label,
        version = "1.1.0",
        description = "Uni Freiburg " .. (dark and "dark" or "light") .. " theme for Chrome.",
        icons = {
            ["16"] = "icons/16.png",
            ["32"] = "icons/32.png",
            ["48"] = "icons/48.png",
            ["128"] = "icons/128.png",
        },
        theme = {
            colors = c,
            images = {
                theme_ntp_background = "images/ntp-background.png",
            },
            properties = {
                ntp_logo_alternate = dark and 1 or 0,
                ntp_background_alignment = "center",
                ntp_background_repeat = "no-repeat",
            },
        },
    }
end

local function make_icons(dir, t, outlined)
    local logo = t.background == "dark" and "img/proglang-logo-dark@2x.png"
        or "img/proglang-logo-light@2x.png"
    local master = vim.fn.tempname() .. ".png"

    local args = {
        "magick",
        "-size",
        "512x512",
        "xc:" .. t.bg,
        "(",
        logo,
        "-resize",
        "440x",
        ")",
        "-gravity",
        "center",
        "-composite",
    }
    if outlined then
        vim.list_extend(args, { "-bordercolor", OUTLINE, "-border", "20" })
    end
    vim.list_extend(args, { "-depth", "8", "-strip", master })
    vim.fn.system(args)
    if vim.v.shell_error ~= 0 then
        error("ImageMagick failed to build the icon master for " .. dir)
    end

    for _, size in ipairs({ 16, 32, 48, 128 }) do
        local path = dir .. "/icons/" .. size .. ".png"
        vim.fn.system({ "magick", master, "-resize", size .. "x" .. size, "-depth", "8", "-strip", path })
        if vim.v.shell_error ~= 0 then
            error("ImageMagick failed to resize " .. path)
        end
    end

    os.remove(master)
end

local function make_ntp_background(dir, t)
    local dark = t.background == "dark"
    local width, height = 1920, 1200
    local path = dir .. "/images/ntp-background.png"
    vim.fn.mkdir(dir .. "/images", "p")

    -- Soft glow from an elevated surface to the page background, plus a quiet
    -- dot grid so the New Tab page does not read as one flat block.
    local center = t.bg_sel or t.bg_alt or t.bg
    local dots = dark and "rgba(93,107,173,0.05)" or "rgba(175,177,216,0.10)"
    local draw = {}
    for y = 32, height, 64 do
        for x = 32, width, 64 do
            draw[#draw + 1] = string.format("circle %d,%d %d,%d", x, y, x, y + 1)
        end
    end

    vim.fn.system({
        "magick",
        "-size",
        width .. "x" .. height,
        "radial-gradient:" .. center .. "-" .. t.bg,
        "-fill",
        dots,
        "-stroke",
        "none",
        "-draw",
        table.concat(draw, " "),
        "-depth",
        "8",
        "-strip",
        "PNG24:" .. path,
    })
    if vim.v.shell_error ~= 0 then
        error("ImageMagick failed to build the NTP background for " .. dir)
    end
end

local variants = {
    { suffix = "", label = "", outlined = false },
    { suffix = "-outlined", label = " (Outlined)", outlined = true },
}

for _, name in ipairs(colors.names()) do
    local t = colors.get(name)
    for _, variant in ipairs(variants) do
        local label = (labels[name] or name) .. variant.label
        local dir = out .. "/" .. name .. variant.suffix
        vim.fn.mkdir(dir .. "/icons", "p")
        write(dir .. "/manifest.json", encode(manifest(label, t, variant.outlined)) .. "\n")
        make_icons(dir, t, variant.outlined)
        make_ntp_background(dir, t)
    end
end