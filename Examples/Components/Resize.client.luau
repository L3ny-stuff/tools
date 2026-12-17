-- Window size and position
-- Try Compact layout, then Reset layout. This sample inherits 840 × 660.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleResize",
	title = "Window size and position",
	showKeybinds = false,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})
local Page = Tab:createSubTab({text = "General"})
local Section = Page:createSection({text = "Window size and position"})
Library:setDragSmoothing(130)
Library:setSmoothDragging(true)
Section:createButton({
	id = "resize.compact", text = "Compact layout",
	callback = function()
		Library:applyLayout({width = 560, height = 450, tabWidth = 120, x = 0.5, y = 0.5})
	end,
})
Section:createButton({
	id = "resize.reset", text = "Reset layout",
	callback = function() Library:resetLayout() end,
})

-- Moving the title into the tab holder keeps it draggable.
Section:createButton({
	id = "drag.classic", text = "Classic",
	callback = function() Library:setLayoutPreset("Classic", "Layout only") end,
})
Section:createButton({
	id = "drag.onyx", text = "Onyx",
	callback = function() Library:setLayoutPreset("Onyx", "Layout only") end,
})
Section:createButton({
	id = "drag.topbar", text = "Toggle top bar",
	callback = function() Library:setHeader({showTopBar = not Library.header.showTopBar}) end,
})

Library:createProfiles()
Library:mount()
