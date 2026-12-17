-- Tabs and collapsible groups
-- General and Notes use direct calls. Only Layout uses the optional build callback.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleNavigation",
	title = "Workspace", monogram = "WS", railSubtitle = "Personal project",
	header = {
		tabDisplay = "Grouped",
		titlePlacement = "Tab holder",
		subtabs = "Page",
		subtabType = 3,
		tabAlign = "Left",
		tabIconGap = 5,
		subtabIconGap = 4,
	},
	showKeybinds = false,
})

local Tab = Library:createTab({text = "Components", icon = "grid", category = "Library"})
local Page = Tab:createSubTab({text = "General", icon = "grid"})
local Section = Page:createSection({text = "Tabs and collapsible groups"})
Section:createParagraph({text = "Notes and Layout appear directly when they fit. Narrow the row to use the Workspace menu. Side docks keep collapsible groups."})

local Notes = Tab:createSubTab({text = "Notes", group = "Workspace"})
Notes:createSection({text = "Notes"}):createLabel({text = "Notebook"})

-- Deferred creation is optional. The first visit to Layout creates this slider.
-- The callback receives its own page. Later visits reuse the same slider.
-- A stable ID lets a profile loaded before the visit restore the saved value.
Tab:createSubTab({
	text = "Layout", group = "Workspace",
	build = function(page)
		local Layout = page:createSection({text = "Layout"})
		Layout:createSlider({id = "layout.gap", text = "Spacing", default = 12})
	end,
})

-- Categories are visual labels. Nested rows remain ordinary, addressable tabs.
local Display = Library:createTab({text = "Display", icon = "eye", indent = true})
local DisplayOptions = Display:createSection({text = "Display"})
DisplayOptions:createSwitch({text = "Preview", state = true})

local Notebook = Library:createTab({text = "Notes", icon = "apps", category = "Workspace"})
local Fields = Notebook:createSection({text = "Notes"})
Fields:createInput({text = "Title"})

-- Keep profile operations outside build. Mount once for both paths.
Library:createProfiles()
Library:mount()
