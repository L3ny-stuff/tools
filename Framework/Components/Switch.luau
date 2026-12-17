-- Explicit Switch constructor. Toggle owns the shared value, callbacks and add-ons.
local Toggle = require(script.Parent.Toggle)
local Switch = {}

function Switch.create(window, section, options)
	return Toggle.create(window, section, options, "Switch")
end

return Switch
