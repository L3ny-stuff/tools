-- Click the button to run its callback.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleButton",
	title = "Button",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Buttons"})

Section:createButton({
	text = "Apply",
	callback = function()
		print("Applied")
	end,
})

Library:mount()
