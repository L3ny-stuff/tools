-- Buttons
-- Press the button twice and check Output. Loading a profile never replays this action.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {Button = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyMainExample",
	title = "Buttons",
	folderName = "LenyMainExample",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Buttons"})
local Test = Section:createButton({
	text = "Test button",
	notify = "Button pressed.",
	callback = function()
		print("Test button pressed")
	end,
})

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	local ButtonTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24}
	local Prefix = "test.Button." .. Mode .. "."
	local Split = math.ceil(#ButtonTypes / 2)
	local Section = Page:createSection({id = Prefix .. "Left", text = "Buttons"})
	local Choices, Snippets = {}, {}

	for Index, Type in ipairs(ButtonTypes) do
		if Index == Split + 1 then
			Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
		end
		local Id = Prefix .. Type
		local Label = string.format("%02d   %s", Type, Leny.types.Button[Type])
		Section:createButton({
			id = Id, text = Label, type = Type, animation = Animation,
			callback = function()
				Library:notify({text = Label .. " pressed", duration = 1})
			end,
		})

		local Choice = Type .. "   " .. Leny.types.Button[Type]
		table.insert(Choices, Choice)
		Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
	end

	local Guide = Page:createSection({
		id = Prefix .. "guide", position = #ButtonTypes > 1 and "Left" or "Right",
		text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. ButtonTypes[1],
	})
	Guide:createParagraph({text = "Press any button to compare its feedback. The number identifies its design."})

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
