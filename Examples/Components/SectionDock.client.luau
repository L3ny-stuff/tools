-- Drag a grip across columns or outside the page. Right-click to return.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleSectionDock",
	title = "Movable sections",
	sectionDocking = true,
	settingsTab = true,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Movable sections"})

local Other = Tab:createSection({text = "Actions", position = "Right"})

Section:createToggle({text = "Enabled", id = "demo.enabled"})
Other:createButton({text = "Move controls here", callback = function()
	Section:dock("Right", 1)
end})
Other:createButton({text = "Float controls", callback = function()
	Section:float(0.08, 0.2)
end})
Other:createButton({text = "Reset sections", callback = function()
	Library:resetSectionLayout()
end})

Library:mount()
