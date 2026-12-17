-- Saving and loading profiles
-- In Export, switch between Values only and Include design without changing the save.
-- Save a named profile, move the slider, then load it. Keep the slider ID stable when editing its label.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	saveDesign = true, -- Store the design with each save. Omit for smaller profiles.
	name = "LenyExampleProfiles",
	title = "Saving and loading profiles",
	showKeybinds = false,
})

local Tab = Library:createTab({text = "Components", icon = "grid"})
local Page = Tab:createSubTab({text = "General"})
local Section = Page:createSection({text = "Saving and loading profiles"})
Section:createSlider({text = "Slider", id = "slider", default = 60})
Library:createProfiles({text = "Profiles"})
Library:mount()
