-- A full-height grouped rail, profile selector and four matching settings cards.
-- Enable only this LocalScript in the examples folder. All values are local preferences.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleOnyx",
	title = "Workspace",
	monogram = "WS",
	railSubtitle = "Studio tools",
	account = "Workspace",
	subtitle = "Local profile",
	sizeX = 800,
	sizeY = 612,
	quickProfiles = true,
	header = {subtabs = "Page header"},
	appearanceSettings = true,
	saveDesign = true,
})
-- Also try Cobalt, Jade, Slate and Dusk in Settings > Appearance > Layout & style.
Library:setLayoutPreset("Onyx")
-- In Settings > Appearance > Header, edit Grouped sidebar and Profile shortcuts.
-- Use Library:setHeader({showBadge=false,showFooter=false}) to remove the top icon and user row.
-- Save a profile, re-enable both parts and load it. The tabs should reclaim
-- the same space above and below, including after a change of window size.
-- Keep only the footer shortcut with Library:setHeader({showFooter=true,showFooterText=false,showFooterIcon=true}).
local Tab = Library:createTab({text = "Overview", category = "Project", icon = "focus"})
local Page = Tab:createSubTab({text = "Global"})
local Main = Page:createSection({text = "Main", id = "main"})
local Selection = Page:createSection({text = "Selection", id = "selection"})
local Other = Page:createSection({text = "Other", position = "Right", id = "other"})
local View = Page:createSection({text = "Viewport", position = "Right", id = "view"})

Main:createSwitch({
	text = "Enabled",
	id = "enabled",
	addons = {{kind = "Slider", text = "Amount", flag = "amount", default = 35}},
})
Main:createSwitch({text = "Live preview", id = "live", state = true})
Main:createSwitch({text = "Auto refresh", id = "refresh", state = true})
Main:createSwitch({
	text = "Limit updates",
	id = "limit",
	addons = {{kind = "Slider", text = "Interval", flag = "interval", default = 50}},
})
Main:createSwitch({
	text = "Smooth motion",
	id = "motion",
	state = true,
	addons = {{kind = "Slider", text = "Speed", flag = "speed", default = 40}},
})
Main:createSlider({
	text = "View angle",
	id = "angle",
	type = 8,
	min = 0,
	max = 180,
	default = 180,
	suffix = "°",
})

Selection:createDropdown({
	text = "Layers",
	id = "layers",
	values = {"Labels", "Grid", "Guides"},
	multi = true,
	default = {"Labels", "Grid"},
})
Selection:createSlider({text = "Opacity", id = "opacity", type = 8, default = 50, suffix = "%"})
Selection:createSlider({text = "Scale", id = "scale", type = 8, default = 65, suffix = "%"})
Selection:createSlider({text = "Spacing", id = "space", type = 8, default = 100})
Selection:createSwitch({
	text = "Snap to grid",
	id = "snap",
	state = true,
	addons = {{kind = "Slider", text = "Step", flag = "step", default = 10}},
})
Selection:createSwitch({text = "Lock selection", id = "lock"})

Other:createDropdown({
	text = "Quality",
	id = "quality",
	values = {"Low", "Medium", "High"},
	default = "High",
})
Other:createDropdown({
	text = "Details",
	id = "detail",
	values = {"Edges", "Shadows", "Color"},
	multi = true,
	default = {"Edges", "Shadows"},
})
Other:createDropdown({
	text = "Overlay",
	id = "overlay",
	values = {"Off", "Outline", "Fill"},
	default = "Off",
})
Other:createSwitch({text = "Show guides", id = "guides"})
Other:createSwitch({
	text = "Show handles",
	id = "handles",
	addons = {{kind = "Slider", text = "Radius", flag = "radius", default = 25}},
})
Other:createSwitch({text = "Double click", id = "double"})

View:createSwitch({
	text = "Enabled",
	id = "view.enabled",
	addons = {{kind = "Slider", text = "Amount", flag = "view.amount", default = 25}},
})
View:createSwitch({text = "Reduce motion", id = "view.reduce"})
View:createSwitch({text = "Hover highlights", id = "view.hover"})
for i, title in ipairs({"Orbit", "Zoom", "Mouse controls"}) do
	View:createDisclosure({
		text = title,
		id = "action."..i,
		rows = {{kind = "Slider", text = "Sensitivity", flag = "sensitivity."..i, default = 50}},
	})
end
local Canvas = Tab:createSubTab({text = "Canvas"})
local Grid = Canvas:createSection({text = "Grid"})
Grid:createSlider({text = "Grid size", id = "canvas.grid", type = 8, default = 24})

for _, item in ipairs({
	{"Camera", "camera", "Project"},
	{"Visuals", "eye", "Common"},
	{"Assets", "cube", "Common"},
	{"Tools", "tool", "Common"},
	{"Extensions", "apps", "Extensions"},
}) do
	local Entry = Library:createTab({text = item[1], icon = item[2], category = item[3]})
	local Card = Entry:createSection({text = item[1]})
	Card:createSwitch({text = "Enabled", id = item[2]..".enabled", state = true})
	Card:createSlider({text = "Intensity", id = item[2]..".level", type = 8, default = 60, suffix = "%"})
end
Library:mount()
