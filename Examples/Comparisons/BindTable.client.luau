-- Shortcut tables
-- Click a key to rebind it or replay a mode change. Each table shows the same shortcuts.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {BindTable = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyExampleBindTable",
	title = "Shortcut tables",
	folderName = "LenyExampleBindTable",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

local shortcut = Library:bindKey({id="demo.bind",text="Preview",default="V",group="Tools"})
Library:bindKey({id="demo.focus",text="Focus",default="B",group="View"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Shortcut tables"})
-- Inherit the family default. Use type and animation only for a local override.
Section:createBindTable({id="demo.BindTable",text="Shortcut tables"})

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	local BindTableTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}
	local Prefix = "test.BindTable." .. Mode .. "."
	local Split = math.ceil(#BindTableTypes / 2)
	local Section = Page:createSection({id = Prefix .. "Left", text = "Shortcut tables"})
	local Choices, Snippets = {}, {}

	for Index, Type in ipairs(BindTableTypes) do
		if Index == Split + 1 then
			Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
		end
		local Id = Prefix .. Type
		local Label = string.format("%02d   %s", Type, Leny.types.BindTable[Type])
		Section:createBindTable({
			id = Id, text = Label, type = Type, animation = Animation,
		})

		local Choice = Type .. "   " .. Leny.types.BindTable[Type]
		table.insert(Choices, Choice)
		Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
	end

	local Guide = Page:createSection({
		id = Prefix .. "guide", position = #BindTableTypes > 1 and "Left" or "Right",
		text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. BindTableTypes[1],
	})
	Guide:createParagraph({text = "Click a key to rebind it or replay a mode change. Each table shows the same shortcuts."})
	Guide:createButton({
		id = Prefix .. "replay", text = "Replay all", animation = 0,
		callback = function()
			shortcut:setMode(shortcut.mode == "Hold" and "Toggle" or "Hold")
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
