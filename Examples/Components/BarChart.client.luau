-- Each bar has a stable ID and a numeric value.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleBarChart",
	title = "Bar chart",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Bar charts"})

Section:createBarChart({
	id = "demo.BarChart",
	text = "Bar charts",
	items = {
		{id = "A", value = 31},
		{id = "B", value = 62},
		{id = "C", value = 40},
		{id = "D", value = 85},
	},
})

Library:mount()
