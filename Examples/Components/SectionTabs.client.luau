-- Choose which tab should open first.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleSectionTabs",
	title = "Section tabs",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({
	text = "Section tabs",
	tabs = {"Sound", "Display"},
	-- In the full catalog, use type = 31 through 34 for custom panel tabs.
})

Section:tab("Sound"):createSlider({
	id = "demo.volume",
	text = "Volume",
	default = 60,
})

Section:tab("Display"):createToggle({
	id = "demo.shadow",
	text = "Shadows",
	state = true,
})

Section:selectTab("Display")

Library:mount()
