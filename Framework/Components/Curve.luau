-- Curve presentation and bounds. Shared state and callbacks are handled by Interactive.
local Interactive = require(script.Parent.Interactive)
local Curve = {}
local spec = table.freeze({kind = "Curve", height = 195, limit = 16})

function Curve.create(window, section, options)
	return Interactive.create(window, section, options, spec)
end

return Curve
