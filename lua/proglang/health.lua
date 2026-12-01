local M = {}

function M.check()
    vim.health.start("proglang")

    local ok, colors = pcall(require, "proglang_colors")
    if ok then
        vim.health.ok("colourschemes: " .. table.concat(colors.names(), ", "))
    else
        vim.health.error("proglang_colors failed to load")
    end

    require("proglang_theme.health").check()
    require("proglang_dashboard.health").check()
end

return M
