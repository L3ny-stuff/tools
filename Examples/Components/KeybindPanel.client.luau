-- Keybind list and minimize button
-- Minimize the shortcut list, then hide and show it. Visibility and minimization are separate preferences.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	settingsTab = false,
	name = "LenyExampleKeybindPanel",
	title = "Keybind list and minimize button",
	showKeybinds = true,
	keysMinimized = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Keybind list and minimize button"})

local KeyList = Section:createKeybindList({
	text = "Show keybinds",
	callback = function(visible, control)
		print(control.text, visible)
	end,
	onMinimize = function(minimized, window)
		print("Minimized", minimized, "Visible setting", window.showKeybinds)
	end,
})
-- KeyList:setMinimized(true) and Library:setKeysMinimized(true) are equivalent.
-- KeyList:isMinimized() returns the current state.
-- Library:showKeys(false) hides the whole panel, including the header.
Library:bindKey({id = "demo.k", text = "Notify", default = "K", callback = function()
	Library:notify("K still works when minimized.")
end})

Library:mount()
