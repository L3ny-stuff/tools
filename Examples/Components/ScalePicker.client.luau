-- Choose a preset or enter a whole percentage from 65 to 150.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleScalePicker",
	title = "UI scale",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "UI scale"})

Section:createScalePicker({
	id = "example.scale",
	text = "UI scale",
	style = "Dropdown",
	callback = function(percent)
		print("Scale", percent)
	end,
})

Library:mount()
