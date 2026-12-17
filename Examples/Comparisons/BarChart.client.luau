-- Bar charts
-- Select a bar, then replay a data update. Profiles store the selected ID.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {BarChart = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyExampleBarChart",
	title = "Bar charts",
	folderName = "LenyExampleBarChart",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Bar charts"})
-- Inherit the family default. Use type and animation only for a local override.
Section:createBarChart({id="demo.BarChart",text="Bar charts",items={{id="A",value=31},{id="B",value=62},{id="C",value=40},{id="D",value=85}}})

-- Design and animation examples. Remove this block when copying Usage.
-- "auto" uses each design's default motion. Zero selects Instant.
for _, Mode in ipairs({"auto", 0, 1, 2, 3, 4, 5, 6}) do
	local Animation = if Mode == "auto" then nil else Mode
	local Page = Tab:createSubTab({
		text = Animation and (Animation .. "   " .. Leny.animations[Animation]) or "All types",
	})
	local BarChartTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}
	local Prefix = "test.BarChart." .. Mode .. "."
	local Split = math.ceil(#BarChartTypes / 2)
	local Section = Page:createSection({id = Prefix .. "Left", text = "Bar charts"})
	local Controls = {}
	local Choices, Snippets = {}, {}

	for Index, Type in ipairs(BarChartTypes) do
		if Index == Split + 1 then
			Section = Page:createSection({id = Prefix .. "Right", text = "More designs", position = "Right"})
		end
		local Id = Prefix .. Type
		local Label = string.format("%02d   %s", Type, Leny.types.BarChart[Type])
		local Control = Section:createBarChart({
			id = Id, text = Label, type = Type, animation = Animation,
			items = {
				{id = "A", value = 31}, {id = "B", value = 62},
				{id = "C", value = 40}, {id = "D", value = 85},
			},
		})
		table.insert(Controls, Control)

		local Choice = Type .. "   " .. Leny.types.BarChart[Type]
		table.insert(Choices, Choice)
		Snippets[Choice] = "type = " .. Type .. (Animation and ", animation = " .. Animation or "")
	end

	local Guide = Page:createSection({
		id = Prefix .. "guide", position = #BarChartTypes > 1 and "Left" or "Right",
		text = Animation and Leny.animations[Animation] or "Default   ·   Type " .. BarChartTypes[1],
	})
	Guide:createParagraph({text = "Select a bar, then replay a data update. Profiles store the selected ID."})
	Guide:createButton({
		id = Prefix .. "replay", text = "Replay all", animation = 0,
		callback = function()
			for _, Control in ipairs(Controls) do
				Control:setValues(Control.items[1].value > 50 and {31, 62, 40, 85} or {83, 28, 65, 32})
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
