-- ItemGrid presentation and bounds. Shared state and callbacks are handled by Interactive.
local Interactive = require(script.Parent.Interactive)
local ItemGrid = {}
local spec = table.freeze({kind = "ItemGrid", height = 350, limit = 500})

function ItemGrid.create(window, section, options)
	return Interactive.create(window, section, options, spec)
end

return ItemGrid
