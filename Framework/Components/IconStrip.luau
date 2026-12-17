-- IconStrip presentation and bounds. Shared state and callbacks are handled by Interactive.
local Interactive = require(script.Parent.Interactive)
local IconStrip = {}
local spec = table.freeze({kind = "IconStrip", height = 63, limit = 12})

function IconStrip.create(window, section, options)
	return Interactive.create(window, section, options, spec)
end

return IconStrip
