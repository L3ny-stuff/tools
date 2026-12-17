-- Item grids
-- Search finishes, change pages and replay a tile selection.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {ItemGrid = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyExampleItemGrid",
	title = "Item grids",
	folderName = "LenyExampleItemGrid",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Item grids"})
-- Inherit the family default. Use type and animation only for a local override.
Section:createItemGrid({id="demo.ItemGrid",text="Item grids",items={{id="Mint",group="Cool",color=Color3.fromHex("69D8B8")},{id="Ice",group="Cool",color=Color3.fromHex("80AFFF")},{id="Rose",group="Warm",color=Color3.fromHex("F18FA3")},{id="Honey",group="Warm",color=Color3.fromHex("F6C887")},"Slate","Pearl","Ocean"}})

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	local ItemGridTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}
	local Prefix = "test.ItemGrid." .. Mode .. "."
	local Split = math.ceil(#ItemGridTypes / 2)
	local Section = Page:createSection({id = Prefix .. "Left", text = "Item grids"})
	local Controls = {}
	local Choices, Snippets = {}, {}

	for Index, Type in ipairs(ItemGridTypes) do
		if Index == Split + 1 then
			Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
		end
		local Id = Prefix .. Type
		local Label = string.format("%02d   %s", Type, Leny.types.ItemGrid[Type])
		local Control = Section:createItemGrid({
			id = Id, text = Label, type = Type, animation = Animation,
			items = {
				{id = "Mint", group = "Cool", color = Color3.fromHex("69D8B8")},
				{id = "Ice", group = "Cool", color = Color3.fromHex("80AFFF")},
				{id = "Rose", group = "Warm", color = Color3.fromHex("F18FA3")},
				{id = "Honey", group = "Warm", color = Color3.fromHex("F6C887")},
				"Slate", "Pearl", "Ocean",
			},
		})
		table.insert(Controls, Control)

		local Choice = Type .. "   " .. Leny.types.ItemGrid[Type]
		table.insert(Choices, Choice)
		Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
	end

	local Guide = Page:createSection({
		id = Prefix .. "guide", position = #ItemGridTypes > 1 and "Left" or "Right",
		text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. ItemGridTypes[1],
	})
	Guide:createParagraph({text = "Search finishes, change pages and replay a tile selection."})
	Guide:createButton({
		id = Prefix .. "replay", text = "Replay all", animation = 0,
		callback = function()
			for _, Control in ipairs(Controls) do
				local First, Second = Control.items[1].id, Control.items[2].id
				Control:set(Control.value == First and Second or First)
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
