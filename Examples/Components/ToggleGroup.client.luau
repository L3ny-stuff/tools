-- Turn on Sound and Music to reveal the volume slider.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleToggleGroup",
	title = "Nested toggles",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Nested controls"})

local enabled = Section:createToggle({
	id = "demo.sound",
	text = "Sound",
	state = true,
})

local audio = Section:branch(enabled)
local music = audio:createToggle({id = "demo.music", text = "Music", state = true})
audio:branch(music):createSlider({id = "demo.track", text = "Volume", default = 70})

Library:mount()
