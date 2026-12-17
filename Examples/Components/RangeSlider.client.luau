-- Drag either handle and read both limits in Output.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleRangeSlider",
	title = "Range slider",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Two-handle ranges"})

Section:createRangeSlider({
	id = "demo.range",
	text = "Range slider",
	min = 0, max = 100, default = {15, 85}, suffix = "%",
	callback = function(pair)
		print("Minimum", pair[1], "Maximum", pair[2])
	end,
})

Library:mount()
