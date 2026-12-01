local M = {}

function M.check()
    vim.health.start("proglang_theme")

    local theme = require("proglang_theme")
    vim.health.ok(("mode=%s dark=%s light=%s"):format(theme.settings.mode, theme.settings.dark, theme.settings.light))
    vim.health.ok("settings: " .. theme.settings_path())

    if pcall(require, "proglang_colors") then
        vim.health.ok("proglang_colors available")
    else
        vim.health.warn("proglang_colors not available")
    end

    vim.health.ok("detected OS background: " .. theme.detect())
end

return M
