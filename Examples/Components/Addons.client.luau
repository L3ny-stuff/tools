-- Add-on flags
-- Adjust Level inside Effects. The parent and each add-on need separate, stable flags.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleAddons",
	title = "Add-on flags",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Add-on flags"})

local Effects = Section:createToggle({text = "Effects", id = "fx", state = true})
Effects:createSlider({
	flag = "fx.level", text = "Level", default = 40,
	callback = function(value, control) print(control.id, value) end,
})
local Level = Effects:getAddon("fx.level")
assert(Library.Flags["fx.level"] == Level)
Effects:createButtonRows({
	{
		{text = "Soft", callback = function() Level:set(20) end},
		{text = "Strong", callback = function() Level:set(80) end},
	},
	{
		{text = "Off", callback = function() Effects:set(false) end},
		{text = "On", callback = function() Effects:set(true) end},
	},
})
Effects:createButtonColumn({id = "levels", buttons = {
	{text = "Reset level", callback = function() Level:set(40) end},
	{text = "Maximum level", callback = function() Level:set(100) end},
}})
-- Effects:getAddon("levels"):press(1) also works when the menu is closed.

Library:mount()
