-- Enter a short display name.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleInput",
	title = "Text input",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Single-line input"})

Section:createInput({
	id = "demo.username",
	text = "Display name",
	placeholder = "Choose a name",
	maxLength = 24,
	callback = function(text)
		print("Display name", text)
	end,
})

Library:mount()
