-- Built-in and custom settings
-- Under Window, pick a scale or type a whole percentage between 65 and 150.
-- In General, try Hide UI and restore with Right Shift. Cancel Destroy UI first,
-- then confirm it to remove this window. Run the example again to start over.
-- Set builtIn to false to replace Settings. The preferences button then targets the custom tab.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local builtIn = true

local Library = Leny.new({
	title = "Preferences",
	showKeybinds = false,
	settingsTab = builtIn, -- Omit this option for the default Settings tab.
	theme = {Highlight = Color3.fromRGB(255, 183, 77)},
})

local Home = Library:createTab({text = "Home", icon = "eye"})
local Overview = Home:createSubTab({text = "Overview"})
local View = Overview:createSection({text = "Display"})
View:createToggle({
	id = "display.highlight", text = "Highlight", state = true,
	theme = {PrimaryColor = "Highlight"},
})
View:createButton({text = "Open preferences", callback = function()
	Library:selectTab(builtIn and 3 or 2)
end})

if not builtIn then
	local Preferences = Library:createTab({text = "Preferences", icon = "settings"})
	local Page = Preferences:createSubTab({text = "Display"})
	local Custom = Page:createSection({text = "Appearance"})
	Custom:createThemePicker()
	Custom:createScalePicker({style = "Dropdown"})
	Custom:createPicker({text = "Highlight", key = "Highlight"})
	-- A custom Settings tab can use the same confirmation and cleanup path.
	Custom:createButton({
		text = "Destroy UI", important = true, confirmLabel = "Destroy UI",
		confirmText = "Unsaved changes will be lost. Run the UI again to reopen it.",
		callback = function() Library:destroy() end,
	})
end

Library:createProfiles()
Library:mount()
