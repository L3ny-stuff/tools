-- Group items by color and include plain text choices.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleItemGrid",
	title = "Item grid",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Item grids"})

Section:createItemGrid({
	id = "demo.ItemGrid",
	text = "Item grids",
	items = {
		{id = "Mint", group = "Cool", color = Color3.fromHex("69D8B8")},
		{id = "Ice", group = "Cool", color = Color3.fromHex("80AFFF")},
		{id = "Rose", group = "Warm", color = Color3.fromHex("F18FA3")},
		{id = "Honey", group = "Warm", color = Color3.fromHex("F6C887")},
		"Slate", "Pearl", "Ocean",
	},
})

Library:mount()
