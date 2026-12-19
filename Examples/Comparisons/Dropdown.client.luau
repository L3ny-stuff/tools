-- Single-selection dropdowns
-- Choose a workspace, browse another page, then save and load. Selection and page are independent.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {Dropdown = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyMainExample",
	title = "Dropdowns",
	folderName = "LenyMainExample",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Single-selection dropdowns"})
local Choice = Section:createDropdown({
	id = "demo.dropdown", text = "Dropdown",
	values = {"Option 1", "Option 2", "Option 3"}, default = "Option 1",
	callback = function(value) print("Dropdown", value) end,
})

-- Pick a workspace, then browse another page without selecting an item.
-- Save and reload. Both the choice and the last browsed page should return.
local Workspace = Section:createDropdown({
	id = "demo.workspace", text = "Workspace", searchAll = true, default = "Draft",
	pages = {
		{text = "Local", values = {"Draft", "Sandbox"}},
		{text = "Team", values = {"Review", "Shared"}},
		{text = "Archive", values = {"Final", "Reference"}},
	},
})

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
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
		Section:createDropdown({
			id = Id, text = Label, type = Type, animation = Animation,
			list = {"Studio", "Daylight", "Twilight", "Night"}, default = "Studio", search = true,
		})

		local Choice = Type .. "   " .. Leny.types.Dropdown[Type]
		table.insert(Choices, Choice)
		Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
	end

	local Guide = Page:createSection({
		id = Prefix .. "guide", position = #DropdownTypes > 1 and "Left" or "Right",
		text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. DropdownTypes[1],
	})
	Guide:createParagraph({text = "Open a menu to test its entrance. Select a value, then reopen it."})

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
