-- Switch themes or edit individual colors.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleThemePicker",
	title = "Theme",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Theme presets and custom keys"})

Section:createThemePicker({
	text = "Theme Preset",
	callback = function(name)
		print("Preset", name)
	end,
})

Section:createButtons({text = "Palette", buttons = {
	{text = "Light", callback = function() Library:setPreset("Light") end},
	{text = "Midnight", callback = function() Library:setPreset("Midnight") end},
	{text = "Random", callback = function() print(Library:randomPreset()) end},
}})
Section:createPicker({text = "Selected tab", key = "TabOnColor"})
Section:createPicker({text = "Icon rail", key = "Rail"})
Section:createPicker({text = "Tab list", key = "Sidebar"})
Section:createPicker({text = "Page background", key = "Page"})

Library:mount()
