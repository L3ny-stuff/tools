-- Select several layers and remove one by clicking its chip.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleChipDropdown",
	title = "Filter chips",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Grouped chips"})

Section:createDropdown({
	id = "demo.layers",
	text = "Layers",
	chips = true,
	multi = true,
	default = {"Sky", "Props"},
	pages = {
		{text = "Scene", values = {"Sky", "Ground", "Props", "Water", "Foliage", "Terrain"}},
		{text = "Details", values = {"People", "Lighting", "Effects", "Atmosphere", "Shadows", "Reflections"}},
	},
	callback = function(values)
		print("Layers", table.concat(values, ", "))
	end,
})

Library:mount()
