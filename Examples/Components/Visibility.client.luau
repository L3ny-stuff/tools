-- Hide and show animations
-- Select a hide animation and try it. Use the displayed shortcut to show the window again.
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
