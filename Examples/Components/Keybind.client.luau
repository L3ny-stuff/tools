-- Shortcuts and modes
-- Press K, then rebind it in the row. Keep global shortcuts available before opening deferred pages.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	settingsTab = false,
	name = "LenyExampleKeybind",
	title = "Shortcuts and modes",
	showKeybinds = true,
	keysMinimized = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Shortcuts and modes"})

local Shortcut = Section:createKeybind({
	id = "shortcuts.sidebar", text = "Sidebar", default = "K", mode = "Press",
	callback = function(active, binding)
		if active == nil then active = not Library.collapsed end
		Library:setSidebarCollapsed(active)
		print(binding.key, binding.mode, active)
	end,
})
-- For a shortcut with no settings row, use Library:bindKey with the same options.

Library:mount()
