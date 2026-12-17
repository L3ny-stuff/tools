-- Select items from more than one page.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExamplePagedDropdown",
	title = "Paged dropdown",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Paged multi-select"})

Section:createDropdown({
	id = "demo.multi",
	text = "Multi-select",
	multi = true, paged = true, default = {"First"},
	pages = {
		{text = "Page 1", values = {"First", "Second"}},
		{text = "Page 2", values = {"Third", "Fourth", "Fifth", "Sixth"}},
	},
	callback = function(values)
		print("Multi-select", table.concat(values, ", "))
	end,
})

Library:mount()
