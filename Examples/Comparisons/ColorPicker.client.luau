-- Color pickers
-- Apply an accent, then cancel a second edit. The accent changes the theme. Marker stores its own color.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {ColorPicker = 1}, -- Full kit default. Omit this line in a focused build.
	-- Copy code selects the text in Studio. A host can also supply a copyText function.
	name = "LenyMainExample",
	title = "Color pickers",
	folderName = "LenyMainExample",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true, appearanceSettings = true, saveDesign = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Color pickers"})
local Accent = Section:createPicker({
	text = "Accent", key = "PrimaryColor",
	callback = function(color) print("Accent", color:ToHex()) end,
})
Section:createPicker({
	text = "Reordered", id = "preferences.marker",
	pickerOrder = {"Code","Editor","Transparency","Actions","Preview"},
	default = Color3.fromRGB(246, 175, 89),
	callback = function(color) print("Marker", color:ToHex()) end,
})

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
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

	-- Popup menus. The trigger design and the editor layout are independent.
	local Menus = Page
	if Animation == nil then Menus = Tab:createSubTab({text = "Picker popups"}) end
	local Popups = Menus:createSection({text = "Popup menus", position = "Right"})
	for Id, Name in ipairs(Leny.pickerPopupTypes) do
		Popups:createPicker({
			id = "compare.popup." .. Mode .. "." .. Id, text = Id .. "   " .. Name,
			popupType = Id, motion = Id >= 12, animation = Animation, default = Color3.fromHex("8BADFF"),
		})
	end
end

Library:createProfiles()
Library:mount()
