-- proglang_theme — light/dark theme switcher and picker.
--
-- Cross-platform OS appearance detection:
--   macOS   CoreFoundation (FFI) with a `defaults read` fallback
--   Linux   GNOME `gsettings`, then KDE `kreadconfig5/6`
--   Windows `AppsUseLightTheme` registry value
--
-- Settings are persisted as JSON in stdpath("state")/proglang_theme.json.

local M = {}

local defaults = {
    mode = "auto", -- "auto" | "dark" | "light"
    dark = "univerydark",
    light = "unilight",
    settings_path = nil, -- default: stdpath("state")/proglang_theme.json
    interval = nil, -- default: 1000ms on macOS, 5000ms elsewhere
    notify = true,
    labels = {
        unilight = "Uni Light",
        unidark = "Uni Dark",
        univerylight = "Uni Very Light",
        univerydark = "Uni Very Dark",
    },
}

M.config = vim.deepcopy(defaults)
M.settings = vim.deepcopy(defaults)
M.applied_background = nil
M.follow = false
M.override = false
M.os_background = nil
M.timer = nil

local function valid_mode(mode)
    return mode == "auto" or mode == "dark" or mode == "light"
end

local function default_settings_path()
    return vim.fs.joinpath(vim.fn.stdpath("state"), "proglang_theme.json")
end

function M.settings_path()
    return M.settings.settings_path or M.config.settings_path or default_settings_path()
end

local function read_settings(path)
    local file = io.open(path, "r")
    if not file then
        return nil
    end
    local content = file:read("*a")
    file:close()
    local ok, decoded = pcall(vim.json.decode, content)
    if ok and type(decoded) == "table" then
        return decoded
    end
end

local function load_settings(opts)
    local merged = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})
    local saved = read_settings(merged.settings_path or default_settings_path())
    if saved then
        merged = vim.tbl_deep_extend("force", merged, saved)
    end
    return merged
end

function M.save()
    local path = M.settings_path()
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    local ok, encoded = pcall(vim.json.encode, {
        mode = M.settings.mode,
        dark = M.settings.dark,
        light = M.settings.light,
    })
    if not ok then
        return false
    end
    local file = io.open(path, "w")
    if not file then
        return false
    end
    file:write(encoded)
    file:close()
    return true
end

-- OS appearance detection --------------------------------------------------

local function create_macos_reader()
    local ok, ffi = pcall(require, "ffi")
    if not ok then
        return nil
    end

    pcall(
        ffi.cdef,
        [[
        typedef const struct __CFString *CFStringRef;
        typedef const void *CFTypeRef;
        typedef unsigned long CFIndex;
        typedef unsigned int CFStringEncoding;
        typedef unsigned char Boolean;
        CFStringRef CFStringCreateWithCString(void *alloc, const char *cStr, CFStringEncoding encoding);
        Boolean CFStringGetCString(CFStringRef theString, char *buffer, CFIndex bufferSize, CFStringEncoding encoding);
        void CFRelease(CFTypeRef cf);
        CFTypeRef CFPreferencesCopyAppValue(CFStringRef key, CFStringRef applicationID);
        extern const CFStringRef kCFPreferencesAnyApplication;
    ]]
    )

    local loaded, cf = pcall(ffi.load, "/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation")
    if not loaded then
        return nil
    end

    local created, reader = pcall(function()
        local key = cf.CFStringCreateWithCString(nil, "AppleInterfaceStyle", 0x08000100)
        local any_app = cf.kCFPreferencesAnyApplication
        return function()
            local value = cf.CFPreferencesCopyAppValue(key, any_app)
            if value == nil then
                return "light"
            end
            local buffer = ffi.new("char[64]")
            local success = cf.CFStringGetCString(value, buffer, 64, 0x08000100)
            cf.CFRelease(value)
            return success ~= 0 and ffi.string(buffer) or "light"
        end
    end)
    return created and reader or nil
end

local macos_reader

local function macos_background()
    if not macos_reader then
        macos_reader = create_macos_reader()
            or function()
                vim.fn.system({ "defaults", "read", "-g", "AppleInterfaceStyle" })
                return vim.v.shell_error == 0 and "Dark" or "light"
            end
    end
    return macos_reader() == "Dark" and "dark" or "light"
end

local function linux_background()
    if vim.fn.executable("gsettings") == 1 then
        local out = vim.fn.system({ "gsettings", "get", "org.gnome.desktop.interface", "color-scheme" })
        if vim.v.shell_error == 0 then
            if out:find("dark") then
                return "dark"
            end
            if out:find("light") then
                return "light"
            end
        end
    end

    local tool = vim.fn.executable("kreadconfig6") == 1 and "kreadconfig6"
        or (vim.fn.executable("kreadconfig5") == 1 and "kreadconfig5" or nil)
    if tool then
        local out = vim.fn.system({ tool, "--file", "kdeglobals", "--group", "General", "--key", "ColorScheme" })
        if vim.v.shell_error == 0 then
            if out:lower():find("dark") then
                return "dark"
            end
            if out:lower():find("light") then
                return "light"
            end
        end
    end

    return vim.o.background
end

local function windows_background()
    local out = vim.fn.system({
        "reg",
        "query",
        "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize",
        "/v",
        "AppsUseLightTheme",
    })
    if vim.v.shell_error == 0 then
        local value = out:match("AppsUseLightTheme%s+REG_DWORD%s+(0x%x+)")
        if value then
            return value == "0x0" and "dark" or "light"
        end
    end
    return vim.o.background
end

function M.detect()
    if vim.fn.has("mac") == 1 then
        return macos_background()
    elseif vim.fn.has("linux") == 1 then
        return linux_background()
    elseif vim.fn.has("win32") == 1 or vim.fn.has("win64") == 1 then
        return windows_background()
    end
    return vim.o.background
end

-- Applying themes ----------------------------------------------------------

function M.theme_name(background)
    background = background or M.applied_background or vim.o.background
    return background == "light" and M.settings.light or M.settings.dark
end

function M.current()
    local background = M.applied_background or vim.o.background
    local mode = M.settings.mode
    local mode_text
    if mode == "auto" then
        mode_text = M.override and "manual · auto" or ("auto · " .. background)
    else
        mode_text = mode
    end
    return {
        name = vim.g.colors_name or M.theme_name(background),
        background = background,
        mode = mode,
        mode_text = mode_text,
        dark = M.settings.dark,
        light = M.settings.light,
    }
end

function M.is_light()
    return (M.applied_background or vim.o.background) == "light"
end

function M.apply(background)
    background = background or M.applied_background or vim.o.background
    vim.o.background = background
    local name = M.theme_name(background)
    if name and name ~= "" then
        local ok = pcall(vim.cmd.colorscheme, name)
        if not ok and M.config.notify then
            vim.notify(("Theme: could not load colourscheme %q"):format(name), vim.log.levels.ERROR)
        end
    end
    M.applied_background = background
end

function M.sync()
    if not M.follow then
        return
    end

    local background = M.detect()
    if background ~= M.os_background then
        M.os_background = background
        M.override = false
    end

    if not M.override and background ~= M.applied_background then
        M.apply(background)
    end
end

function M.toggle()
    M.override = M.follow
    local current = M.applied_background or vim.o.background
    local target = current == "dark" and "light" or "dark"
    if not M.follow then
        M.settings.mode = target
        M.save()
    end
    M.apply(target)
    if M.config.notify then
        vim.notify("Theme: " .. M.theme_name(target) .. " (" .. target .. ")", vim.log.levels.INFO)
    end
end

function M.set_slot(slot, name)
    if slot ~= "dark" and slot ~= "light" then
        return false
    end
    M.settings[slot] = name
    M.apply(M.applied_background or vim.o.background)
    return true
end

local function start_watcher()
    if M.timer then
        M.timer:stop()
        M.timer:close()
        M.timer = nil
    end

    vim.api.nvim_create_autocmd({ "FocusGained", "VimResume" }, {
        group = vim.api.nvim_create_augroup("ProglangThemeAutoSwitch", { clear = true }),
        callback = M.sync,
    })

    local interval = M.config.interval or (vim.fn.has("mac") == 1 and 1000 or 5000)
    M.timer = vim.uv.new_timer()
    M.timer:start(interval, interval, vim.schedule_wrap(M.sync))
end

local function stop_watcher()
    if M.timer then
        M.timer:stop()
        M.timer:close()
        M.timer = nil
    end
    pcall(vim.api.nvim_del_augroup_by_name, "ProglangThemeAutoSwitch")
end

function M.set_mode(mode)
    if not valid_mode(mode) then
        return false
    end

    M.settings.mode = mode
    if mode == "auto" then
        M.follow = true
        M.override = false
        M.os_background = M.detect()
        start_watcher()
        M.apply(M.os_background)
    else
        M.follow = false
        M.override = false
        M.os_background = nil
        stop_watcher()
        M.apply(mode)
    end
    return true
end

function M.setup(opts)
    M.config = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})
    M.settings = load_settings(opts)

    if not valid_mode(M.settings.mode) then
        if M.config.notify then
            vim.notify(
                ("Invalid theme mode %q, expected auto, dark or light"):format(tostring(M.settings.mode)),
                vim.log.levels.WARN
            )
        end
        M.settings.mode = "auto"
    end

    vim.api.nvim_create_user_command("ThemeToggle", function()
        M.toggle()
    end, { desc = "Toggle light/dark theme" })

    vim.api.nvim_create_user_command("ThemePick", function()
        M.open()
    end, { desc = "Pick a theme" })

    vim.api.nvim_create_user_command("ThemeMode", function()
        M.open_mode()
    end, { desc = "Pick the theme mode" })

    vim.api.nvim_create_user_command("ThemeStatus", function()
        local current = M.current()
        vim.notify(
            ("theme: %s (%s), mode %s"):format(current.name, current.background, current.mode),
            vim.log.levels.INFO
        )
    end, { desc = "Show the current theme" })

    if M.settings.mode == "auto" then
        M.follow = true
        M.override = false
        M.os_background = M.detect()
        vim.o.background = M.os_background
        start_watcher()
    else
        M.follow = false
        M.override = false
        M.os_background = nil
        vim.o.background = M.settings.mode
        stop_watcher()
    end

    M.apply(M.applied_background or vim.o.background)
    M.save()
end

function M.open()
    return require("proglang_theme.ui").open()
end

function M.open_mode()
    return require("proglang_theme.ui").open_mode()
end

function M.open_theme(slot)
    return require("proglang_theme.ui").open_theme(slot)
end

return M
