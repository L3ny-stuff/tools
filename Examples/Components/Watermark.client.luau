-- Change the caption and drag the watermark to a new position.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleWatermark",
	title = "Watermark",
	watermarkStyle = 2,
	watermarkFields = {"FPS", "Time"},
	titleEffect = "Glimmer",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Watermark"})

Library:setWatermark(true, "Preview")
Section:createInput({
	id = "demo.caption", text = "Caption", default = "Preview",
	callback = function(text)
		Library:setWatermark(Library.watermark, text:find("%S") and text or "Preview")
	end,
})
Section:createParagraph({text = "Drag the watermark and save a profile to remember its position."})

Library:mount()
