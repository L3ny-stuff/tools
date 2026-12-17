-- Move the slider and read its value in Output.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleSlider",
	title = "Slider",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Audio"})

Section:createSlider({
	id = "demo.slider",
	text = "Volume",
	min = 0,
	max = 100,
	default = 60,
	suffix = "%",
	callback = function(value, control)
		print(control.text, value)
	end,
})

Library:mount()
