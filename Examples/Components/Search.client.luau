-- Page filter and global search
-- Click Filter beside General or press Ctrl+Shift+F. Choose Checkbox and Slider together, then Done.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleSearch",
	title = "Find a control",
	searchShortcut = true,
	showKeybinds = false,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})
local Page = Tab:createSubTab({text = "General"})
local Section = Page:createSection({text = "Built-in search"})
Section:createToggle({id = "search.labels", text = "Show labels", state = true})
Section:createToggle({id = "search.captions", text = "Captions", state = false})
Section:createSlider({id = "search.opacity", text = "Caption opacity", default = 80, suffix = "%"})
Section:createRangeSlider({id = "search.bounds", text = "Caption width", default = {25, 75}, suffix = "%"})
Section:createCheckbox({id = "search.shadow", text = "Caption shadow", state = true})

local Display = Tab:createSubTab({text = "Display"})
local Text = Display:createSection({text = "Subtitles"})
Text:createLabel({text = "Subtitle position"})
Text:createSlider({id = "search.size", text = "Subtitle size", default = 45})
Text:createToggle({id = "search.outline", text = "Caption outline", state = true})
local Audio = Library:createTab({text = "Audio", icon = "settings"})
Audio:createSubTab({text = "Accessibility", searchTerms = "transcript language", build = function(page)
	local AudioOptions = page:createSection({text = "Language"})
	AudioOptions:createLabel({text = "Transcript language"})
end})
Library:createProfiles()
Library:mount()
