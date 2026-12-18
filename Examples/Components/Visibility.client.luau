-- Hide and show animations
-- Try Zoom, Fade and a slide. Press Right Shift during a hide to reverse it.
-- On touch screens, tap Show UI to bring the window back.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleVisibility",
	title = "Hide and show animations",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Hide and show animations"})

Section:createAnimationPicker({
	text = "Hide animation",
	callback = function(style) print("Visibility style", style) end,
})
Section:createButton({
	text = "Try hide animation",
	callback = function()
		Library:setVisible(false)
		Library:notify(Library:getShowHint())
	end,
})

Library:mount()
