-- Open the built-in layout editor in Settings.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyAppearance",
	title = "Appearance",
	settingsTab = true,
	appearanceSettings = true,
	quickProfiles = true,
	saveDesign = true,
})

Library:mount()
-- Respect the saved destination on autoload.
if not Library.SaveManager.active then Library:openSettings("Layout & style") end
