-- Choose one distance.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleSegments",
	title = "Segments",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Segment selectors"})

Section:createSegments({
	id = "demo.Segments",
	text = "Segment selectors",
	items = {"Near", "Mid", "Far"},
})

Library:mount()
