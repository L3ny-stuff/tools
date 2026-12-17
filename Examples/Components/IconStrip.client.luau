-- Choose one icon from a horizontal list.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleIconStrip",
	title = "Icon strip",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Icon strips"})

Section:createIconStrip({
	id = "demo.IconStrip",
	text = "Icon strips",
	items = {"grid", "eye", "sun", "camera"},
})

Library:mount()
