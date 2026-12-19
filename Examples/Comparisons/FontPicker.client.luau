-- Typography by label type
-- Choose a label role before editing its font. Reset the role to inherit the window font again.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {Dropdown = 1, Slider = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyMainExample",
	title = "Typography by label type",
	folderName = "LenyMainExample",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Typography by label type"})
Section:createFontPicker({property = "role"})
Section:createFontPicker({property = "font"})
Section:createFontPicker({property = "fontStyle"})
Section:createFontPicker({
	property = "size",
	callback = function(size) print("Text size", size) end,
})
Section:createButton({
	text = "Reset current typography",
	callback = function() Library:setLabelFont(Library.fontRole, nil) end,
})

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	-- Dropdown designs
	do
		local DropdownTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24}
		local Prefix = "test.Dropdown." .. Mode .. "."
		local Split = math.ceil(#DropdownTypes / 2)
		local Section = Page:createSection({id = Prefix .. "Left", text = "Dropdowns"})
		local Choices, Snippets = {}, {}

		for Index, Type in ipairs(DropdownTypes) do
			if Index == Split + 1 then
				Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
			end
			local Id = Prefix .. Type
			local Label = string.format("%02d   %s", Type, Leny.types.Dropdown[Type])
			Section:createFontPicker({
				id = Id, text = Label, type = Type, animation = Animation,
				property = "font",
			})

			local Choice = Type .. "   " .. Leny.types.Dropdown[Type]
			table.insert(Choices, Choice)
			Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
		end

		local Guide = Page:createSection({
			id = Prefix .. "guide", position = #DropdownTypes > 1 and "Left" or "Right",
			text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. DropdownTypes[1],
		})
		Guide:createParagraph({text = "Change the font or size. All pickers reflect the current typography."})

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

	-- Slider designs
	do
		local SliderTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24}
		local Prefix = "test.Slider." .. Mode .. "."
		local Split = math.ceil(#SliderTypes / 2)
		local Section = Page:createSection({id = Prefix .. "Left", text = "Sliders"})
		local Choices, Snippets = {}, {}

		for Index, Type in ipairs(SliderTypes) do
			if Index == Split + 1 then
				Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
			end
			local Id = Prefix .. Type
			local Label = string.format("%02d   %s", Type, Leny.types.Slider[Type])
			Section:createFontPicker({
				id = Id, text = Label, type = Type, animation = Animation,
				property = "size",
			})

			local Choice = Type .. "   " .. Leny.types.Slider[Type]
			table.insert(Choices, Choice)
			Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
		end

		local Guide = Page:createSection({
			id = Prefix .. "guide", position = #SliderTypes > 1 and "Left" or "Right",
			text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. SliderTypes[1],
		})
		Guide:createParagraph({text = "Change the font or size. All pickers reflect the current typography."})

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
