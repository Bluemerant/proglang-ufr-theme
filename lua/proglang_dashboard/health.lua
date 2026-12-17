local M = {}

local function has(exe)
    return vim.fn.executable(exe) == 1
end

local function kitty_terminal()
    local env = vim.env
    if env.KITTY_WINDOW_ID or env.WEZTERM_PANE or env.GHOSTTY_RESOURCES_DIR then
        return true
    end
    local program = (env.TERM_PROGRAM or ""):lower()
    if program:find("ghostty", 1, true) or program:find("kitty", 1, true) or program:find("wezterm", 1, true) then
        return true
    end
    local term = (env.TERM or ""):lower()
    return term:find("kitty", 1, true) ~= nil or term:find("ghostty", 1, true) ~= nil
end

---Resolve a logo source to "url", "local" or nil.
local function source(path)
    if type(path) ~= "string" or path == "" then
        return nil
    end
    if path:match("^https?://") then
        return "url"
    end
    local expanded = vim.fn.expand(path)
    if expanded:sub(1, 1) == "/" then
        return vim.fn.filereadable(expanded) == 1 and "local" or nil
    end
    return vim.api.nvim_get_runtime_file(path, false)[1] and "local" or nil
end

function M.check()
    vim.health.start("proglang_dashboard")

    if vim.fn.has("nvim-0.10") == 1 then
        vim.health.ok("Neovim " .. tostring(vim.version()))
    else
        vim.health.error("Neovim 0.10+ is required (vim.fs.joinpath)")
    end

    if pcall(require, "image") then
        vim.health.ok("image.nvim found")
    else
        vim.health.warn("image.nvim not found — the dashboard will use the text wordmark")
        vim.health.info("Install 3rd/image.nvim for the graphical logo (optional)")
    end

    if kitty_terminal() then
        vim.health.ok("Kitty-graphics terminal detected")
    else
        vim.health.warn("No Kitty-graphics terminal detected — the image logo may not render")
        vim.health.info("Works in Ghostty, Kitty and WezTerm; otherwise the text wordmark is used")
    end

    if vim.env.TMUX then
        local passthrough = vim.fn.system({ "tmux", "show", "-Apv", "allow-passthrough" })
        passthrough = vim.fn.trim(passthrough or "")
        if vim.v.shell_error == 0 and (passthrough == "on" or passthrough == "all") then
            vim.health.ok("tmux allow-passthrough is enabled")
        else
            vim.health.warn("tmux is running but allow-passthrough is off — the image logo will not render")
            vim.health.info("Add `set -g allow-passthrough on` to your tmux config, then restart Neovim")
        end
        vim.health.info("Inside tmux, use image.nvim with kitty_method = 'unicode-placeholders'")
    end

    local dashboard = require("proglang_dashboard")
    local logo = dashboard.config.logo
    local needs_remote = false

    if logo == false then
        vim.health.ok("image logo disabled (logo = false)")
    elseif type(logo) == "table" then
        local parts = {}
        for variant, path in pairs(logo) do
            local kind = source(path)
            parts[#parts + 1] = ("%s=%s"):format(variant, kind or "missing")
            if kind ~= "local" then
                needs_remote = true
            end
        end
        table.sort(parts)
        vim.health.info("logo sources: " .. table.concat(parts, ", "))
    elseif type(logo) == "string" then
        local kind = source(logo)
        vim.health.info("logo source: " .. (kind or "missing"))
        needs_remote = kind ~= "local"
    end

    if needs_remote then
        if has("curl") then
            vim.health.ok("curl found")
        else
            vim.health.warn("curl not found — remote logo URLs cannot be downloaded")
        end
        if has("rsvg-convert") then
            vim.health.ok("rsvg-convert found (sharpest SVG rasterisation)")
        elseif has("magick") or has("convert") then
            vim.health.warn("rsvg-convert not found — falling back to ImageMagick")
        else
            vim.health.error("No SVG rasteriser found — remote SVG logos fall back to text")
            vim.health.info("macOS: brew install librsvg imagemagick")
            vim.health.info("Debian/Ubuntu: sudo apt install librsvg2-bin imagemagick")
        end
    else
        vim.health.ok("using bundled/local logos; no curl or SVG rasteriser needed")
    end

    if has("magick") or has("convert") then
        vim.health.ok("ImageMagick found")
    else
        vim.health.warn("ImageMagick not found — image.nvim's magick_cli processor needs it")
    end

    local dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "proglang_dashboard")
    if vim.fn.isdirectory(dir) == 1 then
        local files = vim.fn.globpath(dir, "*", false, true)
        vim.health.ok(("cache: %s (%d file(s))"):format(dir, #files))
    else
        vim.health.info("cache not created yet: " .. dir)
    end
end

return M
