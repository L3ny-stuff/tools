-- Dock movement
-- Drag the window with the navigation locked. Unlock the grip to move navigation separately.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleDockLock",
	title = "Dock movement",
	dock = "Left",
	dockLocked = true,
	showDockLock = true,
	showKeybinds = false,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})
local Page = Tab:createSubTab({text = "General"})
local Section = Page:createSection({text = "Dock movement"})
-- Lock tabs and subtabs hides both grips. Window dragging and resizing remain available.
-- Remove both user switches and keep dockLocked for an author-only lock.
Section:createDockPicker({id = "demo.placement"})
Section:createDockLock({id = "demo.lock"})
Section:createButton({text = "Lock here", callback = function() Library:setDockLocked(true) end})

Library:createProfiles()
Library:mount()
