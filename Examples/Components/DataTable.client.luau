-- Sortable table
-- Sort the Stops column and select a route. Keep row keys stable when the display order changes.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleDataTable",
	title = "Sortable table",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Sortable table"})

local routes = Section:createDataTable({
	id = "demo.routes", text = "Routes", columns = {"Route", "Stops", "Zone"},
	values = {{"Amber", "10", "East"}, {"Lake", "2", "West"}, {"Park", "5", "East"}},
	default = "Lake", rows = 3, callback = function(key) print("Selected", key) end,
})
routes:sortBy(2) -- Use numeric order as the initial presentation.

Library:mount()
