-- Filter the destinations and select a row.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleListBox",
	title = "Searchable list",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Searchable list"})

Section:createListBox({
	id = "demo.place", text = "Destination", default = "Harbor", rows = 3,
	values = {"Harbor", "Hilltop", "Bridge", "Fountain", "Sand dunes"},
	placeholder = "Find a destination", callback = function(key) print(key) end,
})

Library:mount()
