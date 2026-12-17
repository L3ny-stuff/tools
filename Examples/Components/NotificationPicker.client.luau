-- Notification location
-- Change the message position, then move the window to compare the two coordinate spaces.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleNotificationPicker",
	title = "Notification location",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Notification location"})

Section:createNotificationPicker({
	text = "Position",
	callback = function(position) print("Message position", position) end,
})

Section:createButton({text = "Preview notification", callback = function()
	Library:notify("Check the message position.")
end})

Library:mount()
