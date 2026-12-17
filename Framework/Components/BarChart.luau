-- BarChart presentation and bounds. Shared state and callbacks are handled by Interactive.
local Interactive = require(script.Parent.Interactive)
local BarChart = {}
local spec = table.freeze({kind = "BarChart", height = 176, limit = 48})

function BarChart.create(window, section, options)
	return Interactive.create(window, section, options, spec)
end

return BarChart
