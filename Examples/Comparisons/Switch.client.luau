-- Switches
-- Hover the label, then change pages. The outline should follow the control and clear on exit.
-- Toggle playback and compare the available switch shapes. The value stays boolean across designs.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {Switch = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyExampleSwitch", title = "Switches", settingsTab = false,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Audio"})
-- Omit type here to inherit the window or project choice. Keep the ID when renaming the label.
local Switch = Section:createSwitch({
	id = "audio.play", text = "Play audio", state = true,
	callback = function(enabled) print("Playback", enabled) end,
})
-- Use Switch:set(false, true) for a silent reset or Switch:press() to simulate a click.

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	local SwitchTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22}
	local Prefix = "test.Switch." .. Mode .. "."
	local Split = math.ceil(#SwitchTypes / 2)
	local Section = Page:createSection({id = Prefix .. "Left", text = "Switches"})
	local Controls = {}
	local Choices, Snippets = {}, {}

	for Index, Type in ipairs(SwitchTypes) do
		if Index == Split + 1 then
			Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
		end
		local Id = Prefix .. Type
		local Label = string.format("%02d   %s", Type, Leny.types.Switch[Type])
		local Control = Section:createSwitch({
			id = Id, text = Label, type = Type, animation = Animation,
			state = Index % 2 == 1,
		})
		table.insert(Controls, Control)

		local Choice = Type .. "   " .. Leny.types.Switch[Type]
		table.insert(Choices, Choice)
		Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
	end

	local Guide = Page:createSection({
		id = Prefix .. "guide", position = #SwitchTypes > 1 and "Left" or "Right",
		text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. SwitchTypes[1],
	})
	Guide:createParagraph({text = "Click a switch or use Replay all to compare the travel of each thumb."})
	Guide:createButton({
		id = Prefix .. "replay", text = "Replay all", animation = 0,
		callback = function()
			for _, Control in ipairs(Controls) do
				Control:set(not Control.value)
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
