-- Try the seven control groups independently. Save a configuration, change
-- the glow color and switch to Off, then reload to restore the first look.
-- Try Shorter shadow, then Automatic blur. Only the window blur changes.
-- Classic starts at 26 px blur, 4 px spread, 6 px down and 64% opacity.
-- Restore defaults returns every group to this sample's starting settings.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyEffects",
	title = "Surface effects",
	settingsTab = true,
	appearanceSettings = true,
	quickProfiles = true,
	saveDesign = true,
	surfaceEffects = {
		checkboxes = "Glow",
		switches = "Shadow",
		sliders = "Glow",
		dropdowns = "Both",
		buttons = "Shadow",
		inputs = "Glow",
		colorPickers = "Glow",
		tabs = "Glow",
		subtabs = "Glow",
		sections = "Shadow", sectionShadowOpacity = 30, sectionShadowBlur = 6,
		sectionShadowOffset = 2, sectionShadowSpread = 0,
		glowOpacity = 45,
	},
})

local Tab = Library:createTab({text = "Preview", icon = "grid"})
local Page = Tab:createSubTab({text = "Controls"})
local Main = Page:createSection({text = "Controls", id = "sample"})
Main:createCheckbox({text = "Enabled", id = "sample.check", state = true})
Main:createSwitch({text = "Live updates", id = "sample.switch", state = true})
Main:createSlider({text = "Amount", id = "sample.amount", default = 57, suffix = "%"})
Main:createDropdown({
	text = "Quality",
	id = "sample.dropdown",
	list = {"Low", "Medium", "High"},
	default = "High",
})
Main:createInput({text = "Title", id = "sample.title", default = "Preview"})
Main:createPicker({text = "Swatch", id = "sample.color", default = Color3.fromRGB(114, 220, 188)})
local Options = Page:createSection({text = "Try effects", id = "sample.effects", position = "Right"})
Options:createButton({
	text = "Edit effects",
	callback = function()
		Library:openSettings("Effects")
	end,
})
Options:createButton({id = "sample.shortShadow", text = "Shorter shadow", callback = function()
	Library:setSurfaceEffects({windowShadowBlur = 14})
end})
Options:createButton({id = "sample.autoBlur", text = "Automatic blur", callback = function()
	Library:setSurfaceEffects({windowShadowBlur = "Auto"})
end})
Options:createButton({text = "Warm glow", callback = function()
	Library:setSurfaceEffects({glowColor = "FFAD74", glowBlur = 12, glowOpacity = 58})
end})
Options:createButton({
	text = "Restore defaults",
	callback = function()
		Library:setSurfaceEffects(nil)
	end,
})
Options:createParagraph({text = "Set a shared effect under All controls. Choose Inherit on a control group to follow it."})

local More = Tab:createSubTab({text = "More"})
local Navigation = More:createSection({text = "Navigation"})
Navigation:createLabel({text = "Only the selected subtab glows."})

Library:mount()
