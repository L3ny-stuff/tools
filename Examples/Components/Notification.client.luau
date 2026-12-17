-- Stacked notifications
-- Press the button twice to see how timed notifications stack and expire.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleNotification",
	title = "Stacked notifications",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Stacked notifications"})

Section:createButton({
	text = "Test notifications",
	callback = function()
		Library:notify({title = "Controls", text = "First notification.", duration = 3})
		Library:notify({title = "Layout", text = "Second notification.", duration = 5})
		Library:notify({title = "Profile", text = "Third notification.", duration = 7})
	end,
})
Section:createButton({
	text = "Hide UI",
	callback = function()
		Library:setVisible(false)
		Library:notify({text = Library:getShowHint(), position = "Screen"})
	end,
})

Library:mount()
