-- Place two sections side by side.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleSection",
	title = "Columns",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Controls", position = "Left"})
local Options = Tab:createSection({text = "Actions", position = "Right"})

Section:createLabel({text = "Left column"})
Options:createLabel({text = "Right column"})

Library:mount()
