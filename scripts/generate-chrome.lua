-- Generate Chrome themes from the proglang_colors palette.
--
-- Usage (from the repo root):
--   nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-chrome.lua chrome

local colors = require("proglang_colors")

local out = (arg and arg[1]) or "chrome"
vim.fn.mkdir(out, "p")

local labels = {
    unilight = "Uni Light",
    unidark = "Uni Dark",
    univerylight = "Uni Very Light",
    univerydark = "Uni Very Dark",
}

local OUTLINE = "#00a082"
local OUTLINE_TEXT = "#007a63"

local function rgb(hex)
    hex = hex:gsub("#", "")
    return {
        tonumber(hex:sub(1, 2), 16),
        tonumber(hex:sub(3, 4), 16),
        tonumber(hex:sub(5, 6), 16),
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

local function manifest(label, t, outlined)
    local dark = t.background == "dark"
    local accent = dark and OUTLINE or OUTLINE_TEXT
    local c = {
        frame = rgb(t.bg_alt or t.bg),
        frame_inactive = rgb(t.bg),
        frame_incognito = rgb(t.bg_alt or t.bg),
        frame_incognito_inactive = rgb(t.bg),
        toolbar = rgb(t.bg),
        toolbar_text = rgb(t.fg),
        toolbar_button_icon = rgb(t.fg),
        tab_text = rgb(t.fg),
        tab_background_text = rgb(t.muted),
        tab_background_separator = rgb(t.border),
        bookmark_text = rgb(t.fg),
        ntp_background = rgb(t.bg),
        ntp_text = rgb(t.fg),
        ntp_link = rgb(t.link or t.accent),
        ntp_header = rgb(t.heading),
        ntp_section_text = rgb(t.fg),
        ntp_section_link = rgb(t.link or t.accent),
        omnibox_background = rgb(t.bg_alt or t.bg),
        omnibox_text = rgb(t.fg),
        button_background = rgb(t.bg_sel or t.bg_alt or t.bg),
    }

    if outlined then
        c.tab_text = rgb(accent)
        c.tab_background_separator = rgb(OUTLINE)
        c.toolbar_button_icon = rgb(accent)
        c.toolbar_text = rgb(accent)
        c.ntp_link = rgb(accent)
        c.ntp_header = rgb(accent)
        c.ntp_section_link = rgb(accent)
    end

    return {
        manifest_version = 3,
        name = label,
        version = "1.0.0",
        description = "Uni Freiburg " .. (dark and "dark" or "light") .. " theme for Chrome.",
        icons = {
            ["16"] = "icons/16.png",
            ["32"] = "icons/32.png",
            ["48"] = "icons/48.png",
            ["128"] = "icons/128.png",
        },
        theme = {
            colors = c,
            properties = {
                ntp_logo_alternate = dark and 1 or 0,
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
    end
end