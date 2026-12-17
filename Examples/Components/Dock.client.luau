-- Docking and detached tabs
-- In a full-height sidebar, compare direct pages and inline subtabs. The first
-- section should clear the toolbar divider at both large and small page padding.
-- Float the navigation and change its position. Docking changes navigation placement within the layout.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleDock",
	title = "Docking and detached tabs",
	showKeybinds = false,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})
local Page = Tab:createSubTab({text = "General"})
local Section = Page:createSection({text = "Docking and detached tabs"})
Section:createDockPicker({
	text = "Tab holder",
	callback = function(edge) print("Tab holder", edge) end,
})
Section:createButton({
	text = "Float above window",
	callback = function() Library:setDock("Outside", 0.5, 0.02, "Top") end,
})
Section:createButton({
	text = "Collapse or expand tabs",
	callback = function() Library:setSidebarCollapsed(not Library.collapsed) end,
})

Library:createProfiles()
Library:mount()
