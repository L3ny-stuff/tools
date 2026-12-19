-- Keybind modes and list visibility
-- Click the key to capture input. Open its menu to change activation mode.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {Keybind = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyMainExampleKeybind",
	title = "Shortcut styles",
	folderName = "LenyMainExampleKeybind",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Shortcut styles"})
Section:createKeybind({id = "demo.key", text = "Preview", default = "K", mode = "Toggle"})

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	local KeybindTypes = {1, 2, 3, 4}
	local Prefix = "test.Keybind." .. Mode .. "."
	local Split = math.ceil(#KeybindTypes / 2)
	local Section = Page:createSection({id = Prefix .. "Left", text = "Keybinds"})
	local Choices, Snippets = {}, {}

	for Index, Type in ipairs(KeybindTypes) do
		if Index == Split + 1 then
			Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
		end
		local Id = Prefix .. Type
		local Label = string.format("%02d   %s", Type, Leny.types.Keybind[Type])
		Section:createKeybind({
			id = Id, text = Label, type = Type, animation = Animation,
			mode = "Toggle",
		})

		local Choice = Type .. "   " .. Leny.types.Keybind[Type]
		table.insert(Choices, Choice)
		Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
	end

	local Guide = Page:createSection({
		id = Prefix .. "guide", position = #KeybindTypes > 1 and "Left" or "Right",
		text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. KeybindTypes[1],
	})
	Guide:createParagraph({text = "Bind a key, then switch its activation mode or hide the entry from the shortcut list."})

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
