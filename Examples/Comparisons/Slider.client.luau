-- Editable sliders
-- Drag the first track, then compare the named styles. A style on a row overrides the family default.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {Slider = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyMainExample",
	title = "Editable sliders",
	folderName = "LenyMainExample",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Direct creation. These controls are registered immediately, even before mounting.
-- For a page that waits until its first visit, see the Navigation example.
-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Editable sliders"})
local Slider = Section:createSlider({
	id = "demo.slider", text = "Slider",
	min = 0, max = 100, default = 60, suffix = "%",
	callback = function(value, control)
		print(control.text, value)
	end,
})

Section:createSlider({text = "Stacked", id = "demo.stacked", style = "Stacked", default = 70})
Section:createSlider({text = "Classic", id = "demo.classic", style = "Classic", default = 35})
Section:createRangeSlider({text = "Inline range", id = "demo.inlineRange", style = "Inline", default = {10, 80}})

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	local SliderTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24}
	local Prefix = "test.Slider." .. Mode .. "."
	local Split = math.ceil(#SliderTypes / 2)
	local Section = Page:createSection({id = Prefix .. "Left", text = "Sliders"})
	local Controls = {}
	local Choices, Snippets = {}, {}

	for Index, Type in ipairs(SliderTypes) do
		if Index == Split + 1 then
			Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
		end
		local Id = Prefix .. Type
		local Label = string.format("%02d   %s", Type, Leny.types.Slider[Type])
		local Control = Section:createSlider({
			id = Id, text = Label, type = Type, animation = Animation,
			default = (Index * 7 + 13) % 101, suffix = "%",
		})
		table.insert(Controls, Control)

		local Choice = Type .. "   " .. Leny.types.Slider[Type]
		table.insert(Choices, Choice)
		Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
	end

	local Guide = Page:createSection({
		id = Prefix .. "guide", position = #SliderTypes > 1 and "Left" or "Right",
		text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. SliderTypes[1],
	})
	Guide:createParagraph({text = "Drag for direct adjustment. Replay all moves the tracks with the selected easing."})
	Guide:createButton({
		id = Prefix .. "replay", text = "Replay all", animation = 0,
		callback = function()
			for _, Control in ipairs(Controls) do
				Control:set(Control.value > 50 and 15 or 85)
			end
		end,
	})

	local Code = Page:createSection({id = Prefix .. "code", text = "Use in code", position = "Right"})
	local Snippet
	Code:createDropdown({
		id = Prefix .. "choice", text = "Design", list = Choices, default = Choices[1], save = false,
		callback = function(Value)
			if Snippet then Snippet:set(Snippets[Value]) end
		end,
	})
	Snippet = Code:createLabel({id = Prefix .. "snippet", text = Snippets[Choices[1]]})
end

Library:createProfiles()
Library:mount()
