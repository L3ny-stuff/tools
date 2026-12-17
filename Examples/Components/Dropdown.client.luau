-- Pick a value and read the selection in Output.
-- Long lists reuse visible rows. Read the selection from the callback or control.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleDropdown",
	title = "Dropdown",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Graphics"})

Section:createDropdown({
	id = "demo.dropdown",
	text = "Quality",
	values = {"Low", "Medium", "High"},
	default = "Medium",
	callback = function(value)
		print("Dropdown", value)
	end,
})

Library:mount()
