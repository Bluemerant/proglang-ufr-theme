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

    if has("curl") then
        vim.health.ok("curl found")
    else
        vim.health.warn("curl not found — remote logo URLs cannot be downloaded")
    end

    if has("rsvg-convert") then
        vim.health.ok("rsvg-convert found (sharpest SVG rasterisation)")
    elseif has("magick") or has("convert") then
        vim.health.warn("rsvg-convert not found — falling back to ImageMagick")
        vim.health.info(
            "Install librsvg for sharper output: macOS `brew install librsvg`, Debian `apt install librsvg2-bin`"
        )
    else
        vim.health.error("No SVG rasteriser found — remote SVG logos fall back to text")
        vim.health.info("macOS: brew install librsvg imagemagick")
        vim.health.info("Debian/Ubuntu: sudo apt install librsvg2-bin imagemagick")
        vim.health.info("Fedora: sudo dnf install librsvg2-tools ImageMagick")
        vim.health.info("Arch: sudo pacman -S librsvg imagemagick")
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
