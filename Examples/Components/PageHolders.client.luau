-- Select a page style, then resize the window to test the Preferences group.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyPageHolders",
	title = "Page subtabs",
	settingsTab = true,
	appearanceSettings = true,
	header = {subtabs = "Page"}, saveDesign = true, quickProfiles = true,
})

local Tab = Library:createTab({text = "Preview", icon = "grid"})
local Page = Tab:createSubTab({text = "General"})
local Main = Page:createSection({text = "Page styles", id = "styles"})
local More = Page:createSection({text = "More styles", id = "more", position = "Right"})
for id, name in ipairs(Leny.subtabStyles) do
	local Card = id <= 12 and Main or More
	Card:createButton({text = string.format("%02d   %s", id, name), id = "holder."..id, callback = function()
		Library:setHeader({
			subtabs = Library.header.subtabs == "Page header" and "Page header" or "Page",
			subtabType = id,
		})
	end})
end
Main:createDropdown({text = "Indicator alignment", list = {"Left", "Center", "Right"}, default = "Left", save = false,
	callback = function(value) Library:setHeader({markAlign = value}) end})
Main:createDropdown({text = "Page alignment", list = {"Auto", "Left", "Center", "Right"}, default = "Auto", save = false,
	callback = function(value) Library:setHeader({tabAlign = value}) end})
More:createButton({
	text = "Share title and filter row",
	callback = function()
		Library:setHeader({subtabs = "Page header"})
	end,
})
More:createButton({
	text = "Separate page row",
	callback = function()
		Library:setHeader({subtabs = "Page"})
	end,
})
More:createButton({
	text = "Adjust size and padding",
	callback = function()
		Library:openSettings("Header")
	end,
})
local Display = Tab:createSubTab({text = "Display", group = "Preferences"})
local Labels = Display:createSection({text = "Display"})
Labels:createSwitch({text = "Show labels", state = true})

local Audio = Tab:createSubTab({text = "Audio", group = "Preferences"})
local Sound = Audio:createSection({text = "Audio"})
Sound:createSlider({text = "Volume", default = 57, suffix = "%"})

Library:mount()
