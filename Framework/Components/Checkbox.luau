-- Explicit Checkbox constructor. Toggle owns the shared value, callbacks and add-ons.
local Toggle = require(script.Parent.Toggle)
local Checkbox = {}

function Checkbox.create(window, section, options)
	return Toggle.create(window, section, options, "Checkbox")
end

return Checkbox
