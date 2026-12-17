-- Turn playback on or off.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleSwitch",
	title = "Switch",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Audio"})

Section:createSwitch({
	id = "audio.play",
	text = "Play audio",
	state = true,
	callback = function(enabled)
		print("Playback", enabled)
	end,
})

Library:mount()
