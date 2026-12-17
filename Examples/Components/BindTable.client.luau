-- Register the shortcuts before creating their table.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleBindTable",
	title = "Shortcuts",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
Library:bindKey({id = "demo.bind", text = "Preview", default = "V", group = "Tools"})
Library:bindKey({id = "demo.focus", text = "Focus", default = "B", group = "View"})
local Section = Tab:createSection({text = "Shortcut tables"})

Section:createBindTable({id = "demo.BindTable", text = "Shortcut tables"})

Library:mount()
