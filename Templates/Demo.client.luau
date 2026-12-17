-- This is a usage example. The reusable library lives in src/Library.luau.
local UI = require(script:FindFirstChild("__NAME__") or game:GetService("ReplicatedStorage"):WaitForChild("__NAME__"))

-- Leave type unset to inherit the selected designs. UI.defaultTypes gives the project choices.
-- Keep IDs stable across label changes. Create profiles once before mounting the window.
local Window = UI.new({
	name = "__NAME__",
	title = "__NAME__",
	folderName = "__NAME__",
})

local Tab = Window:createTab({text = "Components", icon = "grid"})
-- Direct declarations work on every page. See Examples/Navigation.client.luau
-- for a window that also defers one page with the optional build callback.
local Page = Tab:createSubTab({text = "General"})
local Controls = Page:createSection({text = "Controls"})
local Actions = Page:createSection({text = "Actions", position = "Right"})

local Toggle = Controls:createToggle({
	id = "demo.toggle", text = "Toggle", state = true,
	callback = function(enabled) print("Toggle", enabled) end,
})
local Slider = Controls:createSlider({
	id = "demo.slider", text = "Slider", default = 60, min = 0, max = 100, suffix = "%",
	callback = function(value) print("Slider", value) end,
})

-- Handles let one control update another through its public API.
Actions:createButton({text = "Reset", callback = function()
	Toggle:set(true)
	Slider:set(60)
end})

Window:createProfiles()
Window:mount()
