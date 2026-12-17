-- Tabs only
-- Select either main tab, search for "Outline" and save a profile on the last tab.
-- A direct tab has no secondary list, even when the page holder is enabled.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyTabsOnly",
	title = "Workspace",
	settingsTab = false,
	quickProfiles = true,
	sizeX = 680,
	sizeY = 470,
})
local Tab = Library:createTab({text = "Canvas", icon = "grid"})
local Section = Tab:createSection({text = "Preview"})
Section:createToggle({id = "tabs.preview", text = "Show preview", state = true})
Section:createToggle({id = "tabs.grid", text = "Show grid"})
local Help = Tab:createSection({text = "Shortcuts", position = "Right"})
Help:createLabel({text = "Press Ctrl+F to search across tabs."})
local Text = Library:createTab({text = "Captions", icon = "settings"})
local Style = Text:createSection({text = "Style"})
Style:createToggle({id = "tabs.outline", text = "Outline", state = true})
Library:createProfiles()
Library:mount()
