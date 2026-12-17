-- Add-on popups
-- Open the add-ons and move the slider. The nested control keeps its own value when the popup closes.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExamplePopup",
	title = "Add-on popups",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Add-on popups"})

local Effects = Section:createToggle({
	id = "demo.addons", text = "Toggle with add-ons", state = true,
})
Effects:createSlider({
	id = "intensity", text = "Intensity", style = "Stacked", default = 45, suffix = "%",
	callback = function(value) print("Effect intensity", value) end,
})
Effects:createDropdown({
	id = "choice", text = "Dropdown", values = {"Option 1", "Option 2", "Option 3"},
	default = "Option 1", callback = function(value) print("Dropdown", value) end,
})

Library:mount()
