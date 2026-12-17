-- Page animation
-- Adaptive uses Lift for vertical navigation and Glide for horizontal subtabs.
-- Compare each transition by switching quickly, then save and load the choice.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExamplePageMotion",
	title = "Page animation",
	pageAnimation = "Adaptive", header = {subtabs = "Page", subtabType = 3},
	showKeybinds = false,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})
local Page = Tab:createSubTab({text = "General"})
local Section = Page:createSection({text = "Page animation"})
Section:createPageAnimationPicker({
	flag = "preferences.transition",
	callback = function(style) print("Page animation", style) end,
})
local Other = Tab:createSubTab({text = "Preview"})
local Note = Other:createSection({text = "Motion"})
Note:createParagraph({text = "Switch back to General to try another transition."})
-- Library:setPageAnimation("Spring") also updates all transition pickers.

Library:createProfiles()
Library:mount()
