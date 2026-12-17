-- Move the slider to update the progress bar.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleProgress",
	title = "Progress",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Progress bar"})

local Progress = Section:createProgress({text = "Progress", default = 60})
Section:createSlider({
	id = "demo.progress",
	text = "Amount",
	default = 60,
	suffix = "%",
	callback = function(value)
		Progress:set(value)
	end,
})

Library:mount()
