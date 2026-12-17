-- Separate two groups of labels.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleDivider",
	title = "Divider",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Dividers"})

Section:createLabel({text = "Controls"})
Section:createDivider({id = "rule.display"})
Section:createLabel({text = "Display"})

Library:mount()
