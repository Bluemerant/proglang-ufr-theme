-- proglang-dashboard.nvim — a full-screen dashboard with an optional image
-- logo (image.nvim + Kitty graphics) and a text wordmark fallback.
--
-- The logo can be a local file, a runtime-path relative file, or an http(s)
-- URL. Remote SVGs are downloaded to the cache directory once and rasterised
-- to PNG with ImageMagick when it is available.
--
-- This is an unofficial plugin. See README.md for the attribution note.

local M = {}

local defaults = {
    subtitle = "",
    filetype = "dashboard",
    buffer_name = "dashboard",
    auto_open = true,
    -- Local path, runtime-path relative path, URL, or false to disable.
    -- The PNGs ship with the plugin, so the default needs no network or
    -- SVG rasteriser. Override with an http(s) URL to fetch them instead.
    logo = {
        light = "img/proglang-logo-light@2x.png",
        dark = "img/proglang-logo-dark@2x.png",
    },
    logo_aspect = 944 / 483,
    logo_max_width = 52,
    -- function(): string, or false to hide the footer line.
    footer = nil,
    -- function(): table with background/name/mode_text/dark/light.
    theme = nil,
    -- function(): palette table with fg/heading/muted/subtle/accent.
    colors = nil,
    hint = nil,
    -- "auto", "snacks", "telescope", or a table of pick(kind) functions.
    picker = "auto",
    -- Full menu override; each item is { key, desc, run }.
    menu = nil,
    extra_menu = nil,
}

M.config = vim.deepcopy(defaults)

-- Used when a bundled/local logo cannot be read (e.g. only `lua/` was copied).
local LOGO_FALLBACK = {
    light = "https://proglang.github.io/img/proglang-logo-light.svg",
    dark = "https://proglang.github.io/img/proglang-logo-dark.svg",
}

local LOGO_IDS = { "proglang-dashboard-light", "proglang-dashboard-dark" }
local NAMESPACE = vim.api.nvim_create_namespace("ProgLangDashboard")

local function width(text)
    return vim.fn.strdisplaywidth(text)
end

local function centered(W, text)
    return math.max(1, math.floor((W - width(text)) / 2) + 1)
end

local function image_module()
    local ok, api = pcall(require, "image")
    if ok and api and api.from_file then
        return api
    end
    return nil
end

local function cell_size()
    local ok, term = pcall(require, "image/utils/term")
    if ok and term and term.get_size then
        local size = term.get_size()
        if size and size.cell_width and size.cell_height and size.cell_width > 0 and size.cell_height > 0 then
            return size.cell_width, size.cell_height
        end
    end
    return 8, 16
end

-- Logo resolution ----------------------------------------------------------

local function cache_dir()
    local dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "proglang_dashboard")
    if vim.fn.isdirectory(dir) == 0 then
        vim.fn.mkdir(dir, "p")
    end
    return dir
end

local function shell_ok(cmd)
    vim.fn.system(cmd)
    return vim.v.shell_error == 0
end

local function download(url, dest)
    if vim.fn.executable("curl") == 0 then
        return false
    end
    return shell_ok({ "curl", "-fsSL", "--max-time", "10", "-o", dest, url })
end

local W, H = 1888, 966 -- 4x the 472x241.5 viewBox; ~2x a Retina display

local function rasterize(svg, png)
    -- rsvg-convert renders the vector at the target size directly (sharpest).
    if vim.fn.executable("rsvg-convert") == 1 then
        return shell_ok({ "rsvg-convert", "-w", tostring(W), "-h", tostring(H), "-o", png, svg })
    end

    local tool = vim.fn.executable("magick") == 1 and "magick"
        or (vim.fn.executable("convert") == 1 and "convert" or nil)
    if not tool then
        return false
    end
    -- ImageMagick rasterises SVG at its intrinsic size unless -density is set
    -- before the input; without it, -resize would upscale a blurry bitmap.
    return shell_ok({
        tool,
        "-background",
        "none",
        "-density",
        "384",
        svg,
        "-resize",
        ("%dx%d"):format(W, H),
        "PNG32:" .. png,
    })
end

function M.cache_dir()
    return cache_dir()
end

---Delete the downloaded/rasterised logo files. The next render refetches them.
---@return integer number of files removed
function M.clear_cache()
    local dir = cache_dir()
    local files = vim.fn.globpath(dir, "*", false, true)
    for _, file in ipairs(files) do
        vim.fn.delete(file)
    end
    return #files
end

local function resolve_local(src)
    src = vim.fn.expand(src)
    local candidates = { src }
    local base, ext = src:match("^(.*)(%.[^./\\]+)$")
    if base and not base:match("@2x$") then
        candidates[#candidates + 1] = base .. "@2x" .. ext
    end
    for _, path in ipairs(candidates) do
        if path:sub(1, 1) == "/" or path:match("^%a:[/\\]") then
            if vim.fn.filereadable(path) == 1 then
                return path
            end
        else
            local found = vim.api.nvim_get_runtime_file(path, false)[1]
            if found then
                return found
            end
        end
    end
end

local function resolve_logo(src)
    if type(src) ~= "string" or src == "" then
        return nil
    end
    if src:match("^https?://") then
        local name = vim.fn.fnamemodify(src, ":t")
        local base = name:gsub("%.svg$", "")
        local svg = vim.fs.joinpath(cache_dir(), name)
        local png = vim.fs.joinpath(cache_dir(), base .. "@2x.png")
        if vim.fn.filereadable(png) == 1 then
            return png
        end
        if vim.fn.filereadable(svg) == 0 and not download(src, svg) then
            return nil
        end
        if rasterize(svg, png) then
            return png
        end
        return svg
    end
    return resolve_local(src)
end

local function logo_for_background()
    local logo = M.config.logo
    if logo == false then
        return nil
    end
    if type(logo) == "string" then
        return resolve_logo(logo)
    end
    if type(logo) == "table" then
        local variant = vim.o.background == "light" and "light" or "dark"
        local path = resolve_logo(logo[variant] or logo.dark or logo.light)
        if not path then
            path = resolve_logo(LOGO_FALLBACK[variant])
        end
        return path
    end
end

local function clear_logo()
    local api = image_module()
    if not api then
        return
    end
    for _, id in ipairs(LOGO_IDS) do
        pcall(api.clear, id)
    end
end

-- Layout -------------------------------------------------------------------

local function logo_geometry(win, menu_h)
    local W = vim.api.nvim_win_get_width(win)
    local H = vim.api.nvim_win_get_height(win)
    local cw, ch = cell_size()
    local aspect = M.config.logo_aspect

    local room_for_logo = math.max(3, H - menu_h - 9 - 2)
    local max_h = math.max(3, math.min(math.floor(H * 0.5), room_for_logo))
    local max_w = math.min(M.config.logo_max_width, math.max(18, W - 8))

    local w = max_w
    local h = math.max(1, math.floor(w * cw / ch / aspect))
    if h > max_h then
        h = max_h
        w = math.max(18, math.floor(h * ch * aspect / cw))
    end
    if w > W - 2 then
        w = math.max(10, W - 2)
    end

    local x = math.max(1, math.floor((W - w) / 2) + 1)
    return w, h, x
end

local function render_logo(buf, win, w, h, x, top)
    local api = image_module()
    if not api then
        return nil
    end
    local path = logo_for_background()
    if not path then
        return nil
    end

    local variant = vim.o.background == "light" and "light" or "dark"
    local id = "proglang-dashboard-" .. variant
    local other = "proglang-dashboard-" .. (variant == "light" and "dark" or "light")

    pcall(api.clear, other)
    pcall(api.clear, id)

    local ok, img = pcall(api.from_file, path, {
        id = id,
        window = win,
        buffer = buf,
        x = x - 1,
        y = top - 1,
        width = w,
        height = h,
    })
    if not ok or not img then
        return nil
    end

    img.window = win
    img.buffer = buf
    local rendered, err = pcall(img.render, img, { x = x - 1, y = top - 1, width = w, height = h })
    if not rendered then
        vim.notify("proglang-dashboard: " .. tostring(err), vim.log.levels.DEBUG)
        return nil
    end
    return h
end

-- Theme / palette ----------------------------------------------------------

local function theme_info()
    local info
    local provider = M.config.theme
    if type(provider) == "function" then
        local ok, res = pcall(provider)
        info = ok and type(res) == "table" and res or nil
    elseif type(provider) == "table" then
        info = provider
    end
    info = info or {}
    info.background = info.background or vim.o.background
    info.name = info.name or vim.g.colors_name or "default"
    return info
end

local function palette()
    local provider = M.config.colors
    if type(provider) == "function" then
        local ok, res = pcall(provider)
        if ok and type(res) == "table" then
            return res
        end
    end
    local ok, mod = pcall(require, "proglang_colors")
    if ok and mod.get then
        return mod.get(vim.g.colors_name or "") or {}
    end
    return {}
end

local function set_highlights()
    local t = palette()
    local dark = vim.o.background ~= "light"
    local fg = t.fg or (dark and "#D7D8EC" or "#000000")
    local heading = t.heading or (dark and "#ffffff" or "#00004a")
    local muted = t.muted or "#868DC2"
    local subtle = t.subtle or "#5D6BAD"
    local accent = t.accent or "#344A9A"
    local green = "#00a082"

    vim.api.nvim_set_hl(0, "ProgTitle", { fg = heading, bold = true })
    vim.api.nvim_set_hl(0, "ProgLambda", { fg = green, bold = true })
    vim.api.nvim_set_hl(0, "ProgSubtitle", { fg = muted })
    vim.api.nvim_set_hl(0, "ProgLabel", { fg = accent, bold = true })
    vim.api.nvim_set_hl(0, "ProgValue", { fg = heading, bold = true })
    vim.api.nvim_set_hl(0, "ProgMode", { fg = green })
    vim.api.nvim_set_hl(0, "ProgKey", { fg = green, bold = true })
    vim.api.nvim_set_hl(0, "ProgMenu", { fg = fg })
    vim.api.nvim_set_hl(0, "ProgHint", { fg = accent })
    vim.api.nvim_set_hl(0, "ProgFooter", { fg = subtle })
end

-- Picker / menu ------------------------------------------------------------

local function snacks()
    local ok, mod = pcall(require, "snacks")
    if ok and type(mod.picker) == "table" then
        return mod
    end
end

local function telescope()
    local ok, mod = pcall(require, "telescope.builtin")
    if ok then
        return mod
    end
end

local function pick(kind)
    local custom = M.config.picker
    if type(custom) == "table" and custom[kind] then
        return custom[kind]()
    end

    local s, t
    if M.config.picker ~= "telescope" then
        s = snacks()
    end
    if not s and M.config.picker ~= "snacks" then
        t = telescope()
    end

    if kind == "files" then
        if s then
            return s.picker.files()
        end
        if t then
            return t.find_files()
        end
        vim.ui.input({ prompt = "File: ", completion = "file" }, function(value)
            if value and value ~= "" then
                vim.cmd.edit(vim.fn.fnameescape(value))
            end
        end)
    elseif kind == "recent" then
        if s then
            return s.picker.recent()
        end
        if t then
            return t.oldfiles()
        end
    elseif kind == "grep" then
        if s then
            return s.picker.grep()
        end
        if t then
            return t.live_grep()
        end
    elseif kind == "config" then
        local dir = vim.fn.stdpath("config")
        if s then
            return s.picker.files({ cwd = dir })
        end
        if t then
            return t.find_files({ cwd = dir })
        end
    end
end

local function default_menu()
    return {
        {
            key = "f",
            desc = "Find File",
            run = function()
                pick("files")
            end,
        },
        {
            key = "n",
            desc = "New File",
            run = function()
                vim.cmd("ene")
                vim.schedule(function()
                    vim.cmd("startinsert")
                end)
            end,
        },
        {
            key = "r",
            desc = "Recent Files",
            run = function()
                pick("recent")
            end,
        },
        {
            key = "g",
            desc = "Find Text",
            run = function()
                pick("grep")
            end,
        },
        {
            key = "c",
            desc = "Config",
            run = function()
                pick("config")
            end,
        },
        {
            key = "s",
            desc = "Restore Session",
            run = function()
                local ok, persistence = pcall(require, "persistence")
                if ok and persistence.load then
                    persistence.load()
                end
            end,
        },
        {
            key = "x",
            desc = "Lazy Extras",
            run = function()
                if vim.fn.exists(":LazyExtras") == 2 then
                    vim.cmd("LazyExtras")
                else
                    vim.cmd("Lazy")
                end
            end,
        },
        {
            key = "l",
            desc = "Lazy",
            run = function()
                vim.cmd("Lazy")
            end,
        },
        {
            key = "q",
            desc = "Quit",
            run = function()
                vim.cmd("qa")
            end,
        },
    }
end

local function menu()
    local items = M.config.menu
    if items == nil then
        items = default_menu()
    end
    local out = {}
    for _, item in ipairs(items) do
        out[#out + 1] = item
    end
    for _, item in ipairs(M.config.extra_menu or {}) do
        out[#out + 1] = item
    end
    return out
end

local function hint_text()
    if M.config.hint ~= nil then
        return M.config.hint
    end
    local parts = {}
    for _, item in ipairs(M.config.extra_menu or {}) do
        parts[#parts + 1] = ("%s  %s"):format(item.key, item.desc)
    end
    return table.concat(parts, "      ")
end

local function footer_text()
    local provider = M.config.footer
    if provider == false then
        return ""
    end
    if type(provider) == "function" then
        local ok, res = pcall(provider)
        return ok and type(res) == "string" and res or ""
    end
    local ok, lazy = pcall(require, "lazy")
    if ok and lazy and lazy.stats then
        local s = lazy.stats()
        return ("neovim · %d/%d plugins · %.1fms"):format(s.loaded, s.count, s.startup or s.startuptime or 0)
    end
    return "neovim"
end

-- Rendering ----------------------------------------------------------------

local function render(buf)
    if not vim.api.nvim_buf_is_valid(buf) then
        return
    end
    local win = vim.api.nvim_get_current_win()
    if vim.api.nvim_win_get_buf(win) ~= buf then
        return
    end

    local W = math.max(20, vim.api.nvim_win_get_width(win))
    local H = math.max(6, vim.api.nvim_win_get_height(win))

    set_highlights()

    local items = menu()
    local info = theme_info()
    local has_slots = type(info.dark) == "string" and type(info.light) == "string"
    local hint = hint_text()
    local footer = footer_text()

    local step = H >= 46 and 2 or 1
    local menu_h = math.max(1, (#items - 1) * step + 1)
    local logo_w, logo_h, logo_x = logo_geometry(win, menu_h)

    local function layout(logo_rows)
        local block_h = logo_rows + menu_h + 9 + (has_slots and 1 or 0)
        local top = math.max(1, math.floor((H - block_h) / 2) + 1)
        local rows = {
            logo = top,
            subtitle = top + logo_rows + 1,
        }
        rows.theme = rows.subtitle + 2
        if has_slots then
            rows.slots = rows.theme + 1
        end
        rows.menu = (rows.slots or rows.theme) + 2
        rows.hint = rows.menu + menu_h + 1
        rows.footer = rows.hint + 1
        return rows
    end

    local rows

    local function paint(title_fallback)
        local logo_rows = title_fallback and 1 or logo_h
        rows = layout(logo_rows)

        local lines, highlights = {}, {}
        for y = 1, H do
            lines[y] = ""
        end

        local function put(row, col, text, hl)
            if not text or text == "" then
                return
            end
            row, col = math.floor(row + 0.5), math.max(1, math.floor(col + 0.5))
            if row < 1 or row > H then
                return
            end
            local line = lines[row] or ""
            local pad = col - 1 - #line
            if pad > 0 then
                line = line .. string.rep(" ", pad)
            end
            local start = #line
            lines[row] = line .. text
            if hl then
                highlights[#highlights + 1] = { row - 1, start, start + #text, hl }
            end
        end

        if title_fallback then
            local title = "progλang"
            local col = centered(W, title)
            put(rows.logo, col, "prog", "ProgTitle")
            put(rows.logo, col + 3, "λ", "ProgLambda")
            put(rows.logo, col + 4, "ang", "ProgTitle")
        else
            for y = rows.logo, math.min(H, rows.logo + logo_rows - 1) do
                lines[y] = string.rep(" ", logo_x + 1)
            end
        end

        if M.config.subtitle ~= "" then
            put(rows.subtitle, centered(W, M.config.subtitle), M.config.subtitle, "ProgSubtitle")
        end

        local light = info.background == "light"
        local icon = light and "☀" or "☾"
        local theme_value = icon .. "  " .. info.name
        local mode_text = info.mode_text
        local theme_line = "theme   " .. theme_value
        if mode_text and mode_text ~= "" then
            theme_line = theme_line .. "   ·   " .. mode_text
        end
        local theme_col = centered(W, theme_line)
        put(rows.theme, theme_col, "theme", "ProgLabel")
        put(rows.theme, theme_col + 8, theme_value, "ProgValue")
        if mode_text and mode_text ~= "" then
            put(rows.theme, theme_col + 8 + width(theme_value) + 5, "·   " .. mode_text, "ProgMode")
        end

        if has_slots then
            local slots_value = "dark " .. info.dark .. "   ·   light " .. info.light
            local slots_line = "slots   " .. slots_value
            local slots_col = centered(W, slots_line)
            put(rows.slots, slots_col, "slots", "ProgLabel")
            put(rows.slots, slots_col + 8, slots_value, "ProgSubtitle")
        end

        local gap = 4
        local maxdesc = 0
        for _, item in ipairs(items) do
            maxdesc = math.max(maxdesc, width(item.desc or ""))
        end
        local menu_left = math.max(1, math.floor((W - (gap + maxdesc)) / 2) + 1)

        for i, item in ipairs(items) do
            local row = rows.menu + (i - 1) * step
            put(row, menu_left, item.key, "ProgKey")
            put(row, menu_left + gap, item.desc, "ProgMenu")
        end

        put(rows.hint, centered(W, hint), hint, "ProgHint")
        put(rows.footer, centered(W, footer), footer, "ProgFooter")

        vim.bo[buf].modifiable = true
        vim.api.nvim_buf_clear_namespace(buf, NAMESPACE, 0, -1)
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        for _, h in ipairs(highlights) do
            vim.api.nvim_buf_add_highlight(buf, NAMESPACE, h[4], h[1], h[2], h[3])
        end
        vim.bo[buf].modifiable = false
    end

    paint(false)
    local rendered = render_logo(buf, win, logo_w, logo_h, logo_x, rows.logo)
    if not rendered then
        clear_logo()
        paint(true)
    end
end

local function attach(buf)
    for _, item in ipairs(menu()) do
        if item.key and item.run then
            vim.keymap.set("n", item.key, item.run, {
                buffer = buf,
                nowait = true,
                silent = true,
                desc = item.desc,
            })
        end
    end
end

local WINDOW_OPTS = {
    "number",
    "relativenumber",
    "signcolumn",
    "foldcolumn",
    "cursorline",
    "wrap",
    "list",
    "spell",
    "winbar",
    "statuscolumn",
    "scrolloff",
    "sidescrolloff",
}

local function window_setup(win)
    local saved = {}
    for _, opt in ipairs(WINDOW_OPTS) do
        saved[opt] = vim.api.nvim_get_option_value(opt, { win = win })
    end
    vim.api.nvim_set_option_value("number", false, { win = win })
    vim.api.nvim_set_option_value("relativenumber", false, { win = win })
    vim.api.nvim_set_option_value("signcolumn", "no", { win = win })
    vim.api.nvim_set_option_value("foldcolumn", "0", { win = win })
    vim.api.nvim_set_option_value("cursorline", false, { win = win })
    vim.api.nvim_set_option_value("wrap", false, { win = win })
    vim.api.nvim_set_option_value("list", false, { win = win })
    vim.api.nvim_set_option_value("spell", false, { win = win })
    vim.api.nvim_set_option_value("winbar", "", { win = win })
    vim.api.nvim_set_option_value("statuscolumn", "", { win = win })
    vim.api.nvim_set_option_value("scrolloff", 0, { win = win })
    vim.api.nvim_set_option_value("sidescrolloff", 0, { win = win })
    return saved
end

function M.open()
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].buftype = "nofile"
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].swapfile = false
    vim.bo[buf].buflisted = false
    vim.bo[buf].filetype = M.config.filetype
    pcall(vim.api.nvim_buf_set_name, buf, M.config.buffer_name)

    local win = vim.api.nvim_get_current_win()
    local old = vim.api.nvim_get_current_buf()
    vim.api.nvim_win_set_buf(win, buf)

    if
        old ~= buf
        and vim.api.nvim_buf_is_valid(old)
        and #vim.fn.win_findbuf(old) == 0
        and vim.api.nvim_buf_get_name(old) == ""
        and vim.bo[old].buftype == ""
        and not vim.bo[old].modified
    then
        local old_lines = vim.api.nvim_buf_get_lines(old, 0, -1, false)
        if #old_lines == 1 and old_lines[1] == "" then
            pcall(vim.api.nvim_buf_delete, old, { force = true })
        end
    end

    local saved = window_setup(win)

    render(buf)
    attach(buf)

    local group = vim.api.nvim_create_augroup("ProgLangDashboard", { clear = true })

    local restore_id
    restore_id = vim.api.nvim_create_autocmd("BufWinEnter", {
        group = group,
        callback = function(args)
            if args.buf == buf or vim.api.nvim_get_current_win() ~= win then
                return
            end
            pcall(vim.api.nvim_del_autocmd, restore_id)
            if not vim.api.nvim_win_is_valid(win) then
                return
            end
            for opt, value in pairs(saved) do
                pcall(vim.api.nvim_set_option_value, opt, value, { win = win })
            end
        end,
    })

    vim.api.nvim_create_autocmd({ "VimResized", "ColorScheme" }, {
        group = group,
        callback = function()
            if vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_get_current_buf() == buf then
                clear_logo()
                render(buf)
            end
        end,
    })

    vim.api.nvim_create_autocmd("BufWipeout", {
        group = group,
        buffer = buf,
        once = true,
        callback = clear_logo,
    })

    vim.api.nvim_create_autocmd("VimLeavePre", {
        group = group,
        once = true,
        callback = clear_logo,
    })

    return buf
end

function M.setup(opts)
    M.config = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})

    vim.api.nvim_create_user_command("Dashboard", function()
        M.open()
    end, { desc = "Open the dashboard" })

    vim.api.nvim_create_user_command("DashboardClearCache", function()
        local count = M.clear_cache()
        vim.notify(("proglang-dashboard: cleared %d cached file(s)"):format(count), vim.log.levels.INFO)
    end, { desc = "Clear the dashboard logo cache" })

    if not M.config.auto_open then
        return
    end

    local function should_open()
        if vim.fn.argc() ~= 0 then
            return false
        end
        local b = vim.api.nvim_get_current_buf()
        if vim.api.nvim_buf_get_name(b) ~= "" or vim.bo[b].buftype ~= "" then
            return false
        end
        local lines = vim.api.nvim_buf_get_lines(b, 0, -1, false)
        return #lines == 1 and lines[1] == ""
    end

    local function open_if_needed()
        if should_open() then
            M.open()
        end
    end

    if vim.v.vim_did_enter == 1 then
        vim.schedule(open_if_needed)
    else
        vim.api.nvim_create_autocmd("VimEnter", {
            group = vim.api.nvim_create_augroup("ProgLangDashboardStart", { clear = true }),
            once = true,
            callback = function()
                vim.schedule(open_if_needed)
            end,
        })
    end
end

return M
