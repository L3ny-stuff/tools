-- Choose an animation on the control. Zero disables motion.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleAnimations",
	title = "Motion",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Playback"})

Section:createToggle({
	id = "motion.play",
	text = "Play audio",
	state = true,
	animation = 2, -- Spring
})

Section:createSlider({
	id = "motion.volume",
	text = "Volume",
	default = 60,
	animation = 0, -- Instant
})

Library:mount()
