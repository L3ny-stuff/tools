-- Dividers
-- Compare the rules. Dividers separate content and have no editable value to save.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Source = script.Parent:FindFirstChild("Leny") or game:GetService("ReplicatedStorage"):WaitForChild("Leny")
local Leny = require(Source)

local Library = Leny.new({
	types = {Divider = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyMainExample",
	title = "Dividers",
	folderName = "LenyMainExample",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Dividers"})
Section:createLabel({text = "Controls"})
Section:createDivider({id = "rule.display"})
Section:createLabel({text = "Display"})

-- Design and animation examples. Remove this block when copying Usage.
-- Effects belongs to the library and animates the static artwork on replay.
local Effects = require(Source.Modules.Effects)
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	local DividerTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}
	local Prefix = "test.Divider." .. Mode .. "."
	local Split = math.ceil(#DividerTypes / 2)
	local Section = Page:createSection({id = Prefix .. "Left", text = "Dividers"})
	local Replays = {}
	local Choices, Snippets = {}, {}

	for Index, Type in ipairs(DividerTypes) do
		if Index == Split + 1 then
			Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
		end
		local Id = Prefix .. Type
		local Label = string.format("%02d   %s", Type, Leny.types.Divider[Type])
		Section:createLabel({id = Id .. ".label", text = Label})
		local Rule = Section:createDivider({id = Id, type = Type})
		if Animation ~= nil then
			-- The divider is static. Replay moves only its artwork.
			local Art = Library.UI:box(Rule.root, "Artwork", 0, 0, Library.UI:span(), 9)
			for _, Child in ipairs(Rule.root:GetChildren()) do
				if Child ~= Art and Child:IsA("GuiObject") then Child.Parent = Art end
			end
			table.insert(Replays, Effects.attach(Library.UI, Art, Animation))
		end

		local Choice = Type .. "   " .. Leny.types.Divider[Type]
		table.insert(Choices, Choice)
		Snippets[Choice] = "type = " .. Type
	end

	local Guide = Page:createSection({
		id = Prefix .. "guide", position = #DividerTypes > 1 and "Left" or "Right",
		text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. DividerTypes[1],
	})
	Guide:createParagraph({text = "Use Replay to compare the rule artwork."})
	if #Replays > 0 then
		Guide:createButton({
			id = Prefix .. "replay", text = "Replay all", animation = 0,
			callback = function()
				for _, Play in ipairs(Replays) do
					Play(false)
				end
			end,
		})
	end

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
