-- Decimal steps
-- Drag both handles. Each boundary snaps to the configured step independently.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {Slider = 1, RangeSlider = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyMainExampleDecimalSlider",
	title = "Decimal steps",
	folderName = "LenyMainExampleDecimalSlider",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Decimal steps"})
Section:createSlider({id = "demo.speed", text = "Speed", min = 0.25, max = 2, step = 0.05, default = 1, suffix = "x"})
Section:createRangeSlider({id = "demo.window", text = "Trim", min = 0, max = 8, step = 0.125, default = {2, 5.25}})
Section:createSlider({id = "demo.meter", text = "Gain", style = "Meter", min = -1, max = 1, step = 0.1})

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	-- Slider designs
	do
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
				min = 0, max = 2, step = 0.05, default = 1.25,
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
					Control:set(Control.value > 1 and 0.25 or 1.75)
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

	-- RangeSlider designs
	do
		local RangeSliderTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24}
		local Prefix = "test.RangeSlider." .. Mode .. "."
		local Split = math.ceil(#RangeSliderTypes / 2)
		local Section = Page:createSection({id = Prefix .. "Left", text = "Range sliders"})
		local Controls = {}
		local Choices, Snippets = {}, {}

		for Index, Type in ipairs(RangeSliderTypes) do
			if Index == Split + 1 then
				Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
			end
			local Id = Prefix .. Type
			local Label = string.format("%02d   %s", Type, Leny.types.RangeSlider[Type])
			local Control = Section:createRangeSlider({
				id = Id, text = Label, type = Type, animation = Animation,
				min = 0, max = 8, step = 0.125, default = {1.25, 6.5},
			})
			table.insert(Controls, Control)

			local Choice = Type .. "   " .. Leny.types.RangeSlider[Type]
			table.insert(Choices, Choice)
			Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
		end

		local Guide = Page:createSection({
			id = Prefix .. "guide", position = #RangeSliderTypes > 1 and "Left" or "Right",
			text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. RangeSliderTypes[1],
		})
		Guide:createParagraph({text = "Drag either handle. Replay all animates both ends of each range."})
		Guide:createButton({
			id = Prefix .. "replay", text = "Replay all", animation = 0,
			callback = function()
				for _, Control in ipairs(Controls) do
					Control:set(Control.value[1] < 2 and {2.5, 5.25} or {0.5, 7.5})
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
end

Library:createProfiles()
Library:mount()
