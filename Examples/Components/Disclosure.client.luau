-- Change the angle, close the menu and open it again.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	settingsTab = false,
	name = "LenyExampleDisclosure",
	title = "Nested menus",
})
local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Nested menus"})

local View = Section:createDisclosure({
	id = "demo.view", text = "View options",
	rows = {
		{kind = "Dropdown", flag = "demo.angle", text = "Angle", values = {"Front", "Side", "Top"}, default = "Front"},
		{kind = "Slider", flag = "demo.tilt", text = "Tilt", style = "Classic", min = -45, max = 45, default = 10, suffix = "°"},
	},
})

Library:mount()
