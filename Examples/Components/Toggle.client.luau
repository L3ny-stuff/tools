-- Use the color swatch beside the toggle to change its tint.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleToggle",
	title = "Toggle",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Toggle switches"})

local Toggle = Section:createToggle({
	id = "demo.toggle",
	text = "Highlight",
	tip = "Use the swatch to customize the tint.",
	state = true,
	callback = function(enabled, control)
		print(control.id, enabled)
	end,
})

Toggle:createPicker({
	id = "demo.tint",
	text = "Tint",
	inline = true,
	default = Color3.fromRGB(134, 172, 255),
})

Library:mount()
