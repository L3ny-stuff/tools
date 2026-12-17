-- Confirm important actions
-- Cancel a change, then accept it. Only a confirmed user action should change the lock.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleConfirmation",
	title = "Confirm important actions",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Confirm important actions"})

local Lock = Section:createToggle({
	id = "preferences.locked", text = "Confirm changes", state = false,
	important = true, confirmTitle = "Change lock?",
	confirmText = "Change the lock setting for this profile?",
	confirmLabel = "Change",
	callback = function(enabled) print("Locked", enabled) end,
})

Library:mount()
