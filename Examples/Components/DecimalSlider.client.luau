-- Use step for fractional increments.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleDecimalSlider",
	title = "Decimal slider",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Decimal steps"})

Section:createSlider({
	id = "demo.speed",
	text = "Speed",
	min = 0.25,
	max = 2,
	step = 0.05,
	default = 1,
	suffix = "x",
})

Section:createRangeSlider({
	id = "demo.window",
	text = "Trim",
	min = 0,
	max = 8,
	step = 0.125,
	default = {2, 5.25},
})

Section:createSlider({
	id = "demo.meter",
	text = "Gain",
	style = "Meter",
	min = -1,
	max = 1,
	step = 0.1,
})

Library:mount()
