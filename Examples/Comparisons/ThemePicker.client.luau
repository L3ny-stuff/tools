-- Theme presets and custom keys
-- Switch presets and edit a theme key. Every control bound to that key updates together.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {Dropdown = 1, ColorPicker = 1}, -- Full kit default. Omit this line in a focused build.
	themeKey = "P", -- Use false to omit the built-in shortcut.
	name = "LenyMainExample",
	title = "Theme presets and custom keys",
	folderName = "LenyMainExample",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Theme presets and custom keys"})
Section:createThemePicker({
	text = "Theme Preset",
	callback = function(name) print("Preset", name) end,
})
Section:createButtons({text = "Palette", buttons = {
	{text = "Light", callback = function() Library:setPreset("Light") end},
	{text = "Midnight", callback = function() Library:setPreset("Midnight") end},
	{text = "Random", callback = function() print(Library:randomPreset()) end},
}})
Section:createPicker({text = "Selected tab", key = "TabOnColor"})
Section:createPicker({text = "Icon rail", key = "Rail"})
Section:createPicker({text = "Tab list", key = "Sidebar"})
Section:createPicker({text = "Page background", key = "Page"})
Section:createToggle({
	text = "Alternate highlight", id = "look.alternate", state = true,
	theme = {PrimaryColor = "PrimaryTextColor"},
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
			Section:createThemePicker({
				id = Id, text = Label, type = Type, animation = Animation,
			})

			local Choice = Type .. "   " .. Leny.types.Dropdown[Type]
			table.insert(Choices, Choice)
			Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
		end

		local Guide = Page:createSection({
			id = Prefix .. "guide", position = #DropdownTypes > 1 and "Left" or "Right",
			text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. DropdownTypes[1],
		})
		Guide:createParagraph({text = "Open a theme menu to apply a palette."})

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

	-- ColorPicker designs
	do
		local ColorPickerTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22}
		local Prefix = "test.ColorPicker." .. Mode .. "."
		local Split = math.ceil(#ColorPickerTypes / 2)
		local Section = Page:createSection({id = Prefix .. "Left", text = "Color pickers"})
		local Colors = {"86ACFF", "80D8BF", "F4B86A", "F695B4", "AE98ED", "80C9ED"}
		local Choices, Snippets = {}, {}

		for Index, Type in ipairs(ColorPickerTypes) do
			if Index == Split + 1 then
				Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
			end
			local Id = Prefix .. Type
			local Label = string.format("%02d   %s", Type, Leny.types.ColorPicker[Type])
			Section:createColorPicker({
				id = Id, text = Label, type = Type, animation = Animation,
				default = Color3.fromHex(Colors[(Type - 1) % #Colors + 1]),
			})

			local Choice = Type .. "   " .. Leny.types.ColorPicker[Type]
			table.insert(Choices, Choice)
			Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
		end

		local Guide = Page:createSection({
			id = Prefix .. "guide", position = #ColorPickerTypes > 1 and "Left" or "Right",
			text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. ColorPickerTypes[1],
		})
		Guide:createParagraph({text = "Click a swatch to open its editor. Apply a color or cancel to discard the draft."})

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
