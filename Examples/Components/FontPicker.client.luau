-- Choose a label role before changing its font.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleFontPicker",
	title = "Fonts",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Typography by label type"})

Section:createFontPicker({property = "role"})
-- Choose Pixel to test bitmap labels, then Jura for the native fallback.
Section:createFontPicker({property = "font"})
Section:createFontPicker({property = "fontStyle"})
Section:createFontPicker({
	property = "size",
	callback = function(size)
		print("Text size", size)
	end,
})

Section:createButton({
	text = "Reset current typography",
	callback = function() Library:setLabelFont(Library.fontRole, nil) end,
})

Library:mount()
