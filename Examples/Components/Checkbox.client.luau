-- Change the checkbox and read the new value in Output.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleCheckbox",
	title = "Checkbox",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Subtitles"})

Section:createCheckbox({
	id = "captions.enabled",
	text = "Show captions",
	state = true,
	callback = function(enabled)
		print("Captions", enabled)
	end,
})

Library:mount()
