-- Single-line labels
-- Replace the text through the handle. Recompute status labels from application state after loading.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleLabel",
	title = "Single-line labels",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Single-line labels"})

local Status = Section:createLabel({text = "Status"})
Status:set("Notebook ready")

Library:mount()
