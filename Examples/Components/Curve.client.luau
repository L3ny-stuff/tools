-- Drag the points to edit the curve.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleCurve",
	title = "Curve",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Curve editors"})

Section:createCurve({id = "demo.Curve", text = "Curve editors"})

Section:createCurve({
	id = "demo.free", text = "Move both axes", advanced = true,
	default = {0, 0.85, 0.4, 1},
})

Library:mount()
