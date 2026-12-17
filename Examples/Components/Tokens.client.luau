-- Spacing, corners and typography
-- Edit the token table and restart. Geometry, theme colors and the saved slider value are independent.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleTokens", title = "Reading preferences", settingsTab = false,
	-- Measurements use unscaled UI units. Tokens override matching numeric design fields.
	tokens = {
		SectionPadding = 14, SectionRadius = 10, ControlRadius = 6,
		RowHeight = 42, ComponentSpacing = 8, HeadingSize = 16, LabelSize = 14,
	},
	theme = {PrimaryColor = Color3.fromHex("87D9BE")},
})
local Page = Library:createTab({text = "Reader", icon = "grid"}):createSubTab({text = "Appearance"})
local Display = Page:createSection({id = "display", text = "Display"})
Display:createSlider({text = "Brightness", id = "display.brightness", default = 70, suffix = "%"})
Display:createToggle({text = "Show page numbers", id = "display.numbers", state = true})
local Preview = Page:createSection({id = "preview", text = "Preview", position = "Right"})
Preview:createParagraph({text = "Resize the window to see how text wraps inside the card padding."})
-- Keys bind to the palette. The color editor can change this without rebuilding the window.
Preview:createPicker({text = "Accent", key = "PrimaryColor"})
Library:createProfiles()
Library:mount()
