-- proglang-ufr-theme — Uni Freiburg colourschemes and an optional dashboard.
--
-- Each half can be used on its own:
--   require("proglang_colors")    four colourschemes
--   require("proglang_dashboard") the dashboard buffer
--
-- This aggregator is only a convenience for people who want both.

local M = {}

function M.setup(opts)
    opts = opts or {}
    require("proglang_colors").setup(opts.colors or {})
    if opts.theme then
        require("proglang_theme").setup(opts.theme)
    end
    if opts.dashboard then
        require("proglang_dashboard").setup(opts.dashboard)
    end
end

return M
