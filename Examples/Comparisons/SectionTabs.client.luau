-- Section tabs
-- Select the second section tab and restore a profile. Keep the tab names stable for saved selections.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Source = script.Parent:FindFirstChild("Leny") or game:GetService("ReplicatedStorage"):WaitForChild("Leny")
local Leny = require(Source)

local Library = Leny.new({
	types = {Section = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyMainExampleSectionTabs",
	title = "Section tabs",
	folderName = "LenyMainExampleSectionTabs",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Section tabs", tabs = {"Sound", "Display"}})
Section:tab("Sound"):createSlider({id = "demo.volume", text = "Volume", default = 60})
Section:tab("Display"):createToggle({id = "demo.shadow", text = "Shadows", state = true})
Section:selectTab("Display")

-- Design and animation examples. Remove this block when copying Usage.
-- Effects belongs to the library and animates the static artwork on replay.
local Effects = require(Source.Modules.Effects)
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	local SectionTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34}
	for Index, Type in ipairs(SectionTypes) do
		local Id = "test.Section." .. Mode .. "." .. Type
		local Label = string.format("%02d   %s", Type, Leny.types.Section[Type])
		local Section = Page:createSection({
			id = Id, type = Type, animation = Animation, text = Label, tabs = {"Preview", "Details"},
			position = Index <= math.ceil(#SectionTypes / 2) and "Left" or "Right",
		})
		local Content = Section:tab("Preview")
		local Title = Content:createLabel({id = Id .. ".name", text = Label})
		Section:tab("Details"):createLabel({id = Id .. ".info", text = "Section type " .. Type})
		if Animation == nil then
			Content:createToggle({id = Id .. ".toggle", text = Index == 1 and "Default" or "Enabled", state = true})
		else
			local Play = Effects.attach(Library.UI, Title.root:FindFirstChildWhichIsA("GuiObject") or Section.title.Parent, Animation)
			Content:createButton({
				id = Id .. ".replay", text = "Replay title", animation = 0,
				callback = function() Play(false) end,
			})
		end
	end
end

Library:createProfiles()
Library:mount()
