local M = {}

local theme = require("proglang_theme")

local function telescope()
    local ok, mods = pcall(function()
        return {
            pickers = require("telescope.pickers"),
            finders = require("telescope.finders"),
            conf = require("telescope.config").values,
            actions = require("telescope.actions"),
            action_state = require("telescope.actions.state"),
        }
    end)
    if not ok then
        return nil
    end
    return mods
end

local function colorschemes()
    local colors = vim.fn.getcompletion("", "color")
    local lazy = package.loaded["lazy.core.util"]
    if lazy and lazy.get_unloaded_rtp then
        local paths = lazy.get_unloaded_rtp("")
        local files = vim.fn.globpath(table.concat(paths, ","), "colors/*", false, true)
        for _, file in ipairs(files) do
            local name = vim.fn.fnamemodify(file, ":t:r")
            if not vim.tbl_contains(colors, name) then
                colors[#colors + 1] = name
            end
        end
    end
    table.sort(colors)
    return colors
end

local function notify(message, level)
    if theme.config.notify then
        vim.notify(message, level or vim.log.levels.INFO)
    end
end

local function apply_named(name)
    local ok, colors = pcall(require, "proglang_colors")
    local spec = ok and colors.get(name) or nil
    if not spec then
        notify("Unknown theme " .. name, vim.log.levels.ERROR)
        return
    end
    theme.set_slot(spec.background, name)
    theme.set_mode(spec.background)
    theme.save()
    notify(("Theme: %s (%s)"):format(name, spec.background))
end

local function pick_theme(slot)
    local t = telescope()
    if not t then
        vim.ui.select(colorschemes(), {
            prompt = slot == "dark" and "Dark theme" or "Light theme",
        }, function(choice)
            if not choice then
                return
            end
            theme.set_slot(slot, choice)
            theme.save()
            notify("Theme: " .. slot .. " = " .. choice)
        end)
        return
    end

    local before_background = theme.applied_background or vim.o.background
    local before_theme = vim.g.colors_name or theme.theme_name(before_background)
    local confirmed = false

    local picker = t.pickers.new({}, {
        prompt_title = slot == "dark" and "Dark Theme" or "Light Theme",
        finder = t.finders.new_table({ results = colorschemes() }),
        sorter = t.conf.generic_sorter({}),
        attach_mappings = function(prompt_bufnr)
            t.actions.select_default:replace(function()
                local selection = t.action_state.get_selected_entry()
                if not selection then
                    return
                end
                confirmed = true
                t.actions.close(prompt_bufnr)
                theme.set_slot(slot, selection.value)
                theme.save()
                notify("Theme: " .. slot .. " = " .. selection.value)
            end)
            return true
        end,
    })

    local set_selection = picker.set_selection
    picker.set_selection = function(self, row, ...)
        set_selection(self, row, ...)
        local selection = t.action_state.get_selected_entry()
        if selection then
            vim.o.background = before_background
            pcall(vim.cmd.colorscheme, selection.value)
        end
    end

    local close_windows = picker.close_windows
    picker.close_windows = function(self, status, ...)
        close_windows(self, status, ...)
        if not confirmed then
            vim.o.background = before_background
            if before_theme then
                pcall(vim.cmd.colorscheme, before_theme)
            end
        end
    end

    picker:find()
end

local function pick_mode()
    local modes = { "auto", "dark", "light" }
    local t = telescope()
    if not t then
        vim.ui.select(modes, { prompt = "Theme mode" }, function(choice)
            if not choice then
                return
            end
            theme.set_mode(choice)
            theme.save()
            notify("Theme mode: " .. choice)
        end)
        return
    end

    local picker = t.pickers.new({}, {
        prompt_title = "Theme Mode",
        finder = t.finders.new_table({
            results = modes,
            entry_maker = function(mode)
                local suffix = mode == theme.settings.mode and "  (current)" or ""
                return {
                    value = mode,
                    display = mode .. suffix,
                    ordinal = mode,
                }
            end,
        }),
        sorter = t.conf.generic_sorter({}),
        attach_mappings = function(prompt_bufnr)
            t.actions.select_default:replace(function()
                local selection = t.action_state.get_selected_entry()
                if not selection then
                    return
                end
                t.actions.close(prompt_bufnr)
                theme.set_mode(selection.value)
                theme.save()
                notify("Theme mode: " .. selection.value)
            end)
            return true
        end,
    })

    picker:find()
end

local function entries()
    local out = {}
    local ok, colors = pcall(require, "proglang_colors")
    if ok then
        for _, name in ipairs(colors.names()) do
            out[#out + 1] = {
                value = "apply:" .. name,
                label = theme.config.labels[name] or name,
                current = "apply now",
            }
        end
    end
    out[#out + 1] = { value = "dark", label = "Dark slot theme…", current = theme.settings.dark }
    out[#out + 1] = { value = "light", label = "Light slot theme…", current = theme.settings.light }
    out[#out + 1] = { value = "mode", label = "Mode", current = theme.settings.mode }
    return out
end

local function dispatch(value)
    if value:sub(1, 6) == "apply:" then
        apply_named(value:sub(7))
    elseif value == "mode" then
        M.open_mode()
    else
        M.open_theme(value)
    end
end

local function pick_main()
    local items = entries()
    local t = telescope()
    if not t then
        local labels, by_label = {}, {}
        for _, item in ipairs(items) do
            local text = string.format("%-20s %s", item.label, item.current)
            labels[#labels + 1] = text
            by_label[text] = item.value
        end
        vim.ui.select(labels, { prompt = "Theme" }, function(choice)
            if choice then
                dispatch(by_label[choice])
            end
        end)
        return
    end

    local picker = t.pickers.new({}, {
        prompt_title = "Theme",
        finder = t.finders.new_table({
            results = items,
            entry_maker = function(entry)
                return {
                    value = entry.value,
                    display = string.format("%-20s %s", entry.label, entry.current),
                    ordinal = entry.label .. " " .. entry.current,
                }
            end,
        }),
        sorter = t.conf.generic_sorter({}),
        attach_mappings = function(prompt_bufnr)
            t.actions.select_default:replace(function()
                local selection = t.action_state.get_selected_entry()
                if not selection then
                    return
                end
                t.actions.close(prompt_bufnr)
                vim.schedule(function()
                    dispatch(selection.value)
                end)
            end)
            return true
        end,
    })

    picker:find()
end

function M.open()
    pick_main()
end

function M.open_mode()
    pick_mode()
end

function M.open_theme(slot)
    pick_theme(slot)
end

return M
