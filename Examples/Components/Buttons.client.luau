-- Use rows and columns to group actions for the same slider.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleButtons",
	title = "Button groups",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Multiple button rows"})

local Slider = Section:createSlider({
	id = "buttons.slider",
	text = "Slider",
	min = 0,
	max = 100,
	default = 40,
	callback = function(value)
		print("Slider", value)
	end,
})

Section:createButtonRows({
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

local Actions = Tab:createSection({text = "Button columns", position = "Right"})
local Column = Actions:createButtonColumn({id = "buttons.stack", buttons = {
	{text = "Lower by ten", callback = function() Slider:set(math.max(0, Slider.value - 10)) end},
	{text = "Raise by ten", callback = function() Slider:set(math.min(100, Slider.value + 10)) end},
}})
Actions:createButtonColumns({id = "buttons.columns", columns = {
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
Column.buttons[2]:setPadding({left = 4, right = 4, top = 2})
Library:setControlPadding("buttons.columns", {bottom = 4})

Library:mount()
