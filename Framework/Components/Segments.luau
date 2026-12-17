-- Segments presentation and bounds. Shared state and callbacks are handled by Interactive.
local Interactive = require(script.Parent.Interactive)
local Segments = {}
local spec = table.freeze({kind = "Segments", height = 57, limit = 8})

function Segments.create(window, section, options)
	return Interactive.create(window, section, options, spec)
end

return Segments
