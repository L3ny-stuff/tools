-- Window and visibility
-- Leave sizeX and sizeY out to use Classic at 840 × 660 before viewport fitting.
-- Try adding sizeX = 720 to Leny.new below. The height stays at 660.
-- Remove that setting to inherit both dimensions again.
-- Hide the window and use the shortcut shown in the notification to reopen it.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleWindow",
	title = "Window and visibility",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Window and visibility"})

Section:createButton({text = "Hide window", callback = function()
	Library:setVisible(false)
	Library:notify(Library:getShowHint())
end})

Library:mount()
