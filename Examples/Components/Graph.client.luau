-- Move the middle point, edit X and Y, then undo one gesture.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleGraph",
	title = "Graph editor",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Graph editor"})

local Graph = Section:createGraph({
	id = "demo.graph", text = "Envelope", min = 0, max = 100, step = 1,
	points = {
		{x = 0, y = 10, style = "Sine"},
		{x = 0.45, y = 90, style = "Quad"},
		{x = 1, y = 25},
	},
	callback = function(points)
		print("Middle point", points[2].x, points[2].y)
	end,
})

Section:createButton({text = "Sample midpoint", callback = function()
	print(Graph:sample(0.5))
end})

Library:mount()
