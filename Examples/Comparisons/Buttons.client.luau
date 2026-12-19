-- Button rows and columns
-- Use the grouped buttons to set the slider. Save the slider value once for the whole group.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {Button = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyMainExample",
	title = "Button rows and columns",
	folderName = "LenyMainExample",
	tabSizeX = 141,
	showKeybinds = false,
	livePreview = true,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})

-- Usage. Copy the control declarations here into your own section.
local Page = Tab:createSubTab({text = "Usage"})
local Section = Page:createSection({text = "Multiple button rows"})
local Slider = Section:createSlider({
	id = "buttons.slider", text = "Slider", min = 0, max = 100, default = 40,
	callback = function(value) print("Slider", value) end,
})
local Rows = Section:createButtonRows({
	{
		{id = "buttons.low", text = "Low", callback = function() Slider:set(15) end},
		{id = "buttons.mid", text = "Medium", callback = function() Slider:set(50) end},
		{id = "buttons.high", text = "High", callback = function() Slider:set(90) end},
	},
	{
		{text = "Zero", callback = function() Slider:set(0) end},
		{text = "Reset", important = true, callback = function() Slider:set(40) end},
	},
})
-- Rows[1]:press(2) and Library.Flags["buttons.mid"]:press() both choose Medium.

-- A vertical stack uses the full card width. Pressing an action changes the same slider.
local Actions = Page:createSection({text = "Button columns", position = "Right"})
local Column = Actions:createButtonColumn({id = "buttons.stack", buttons = {
	{text = "Lower by ten", callback = function() Slider:set(math.max(0, Slider.value - 10)) end},
	{text = "Raise by ten", callback = function() Slider:set(math.min(100, Slider.value + 10)) end},
}})
-- Each inner array is one column. Columns can have different lengths and animations.
local Columns = Actions:createButtonColumns({id = "buttons.columns", columns = {
	{
		{text = "10%", callback = function() Slider:set(10) end},
		{text = "25%", callback = function() Slider:set(25) end},
		{text = "40%", callback = function() Slider:set(40) end},
	},
	{animation = 3, buttons = {
		{text = "75%", callback = function() Slider:set(75) end},
		{text = "100%", callback = function() Slider:set(100) end},
	}},
}})
-- Column:press(2) raises the value. Columns[2]:press(1) selects 75%.
-- Adjust one action or a whole group. Pass nil to reset that element.
Column.buttons[2]:setPadding({left=4,right=4,top=2})
Library:setControlPadding("buttons.columns",{bottom=4})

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
		Section:createLabel({id = Id .. ".label", text = Label})
		Section:createButtons({
			id = Id, type = Type, animation = Animation,
			buttons = {
				{id = Id .. ".left", text = "Apply", callback = function() Library:notify({text = Label, duration = 1}) end},
				{id = Id .. ".right", text = "Reset", callback = function() Library:notify({text = Label, duration = 1}) end},
			},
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
