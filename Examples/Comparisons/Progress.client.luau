-- Progress bar
-- Move Amount and restore a profile. The slider callback drives the meter on both paths.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {Progress = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyMainExampleProgress",
	title = "Progress bar",
	folderName = "LenyMainExampleProgress",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Progress bar"})
-- This readout follows the saved slider, so only the slider stores a value.
local bar = Section:createProgress({text = "Progress", default = 60})
Section:createSlider({
	id = "demo.progress", text = "Amount", default = 60, suffix = "%",
	callback = function(value)
		bar:set(value)
	end,
})

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	local ProgressTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18}
	local Prefix = "test.Progress." .. Mode .. "."
	local Split = math.ceil(#ProgressTypes / 2)
	local Section = Page:createSection({id = Prefix .. "Left", text = "Progress"})
	local Controls = {}
	local Choices, Snippets = {}, {}

	for Index, Type in ipairs(ProgressTypes) do
		if Index == Split + 1 then
			Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
		end
		local Id = Prefix .. Type
		local Label = string.format("%02d   %s", Type, Leny.types.Progress[Type])
		Section:createLabel({id = Id .. ".label", text = Label})
		local Control = Section:createProgress({
			id = Id, text = Label, type = Type, animation = Animation,
			default = (Index * 6 + 24) % 101,
		})
		table.insert(Controls, Control)

		local Choice = Type .. "   " .. Leny.types.Progress[Type]
		table.insert(Choices, Choice)
		Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
	end

	local Guide = Page:createSection({
		id = Prefix .. "guide", position = #ProgressTypes > 1 and "Left" or "Right",
		text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. ProgressTypes[1],
	})
	Guide:createParagraph({text = "Replay all moves every meter between two values."})
	Guide:createButton({
		id = Prefix .. "replay", text = "Replay all", animation = 0,
		callback = function()
			for _, Control in ipairs(Controls) do
				Control:set(Control.value > 50 and 12 or 90)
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
