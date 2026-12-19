-- Use a theme key for the accent or an ID for a separate color.
-- Close without applying, then reopen to check that the last saved color returns.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleColorPicker",
	title = "Color picker",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Color pickers"})

Section:createPicker({
	text = "Accent", key = "PrimaryColor",
	callback = function(color)
		print("Accent", color:ToHex())
	end,
})

Section:createPicker({
	-- Add popupType = 12 or 13 and motion = true for a tabbed animation editor.
	text = "Reordered", id = "preferences.marker",
	pickerOrder = {"Code", "Editor", "Transparency", "Actions", "Preview"},
	default = Color3.fromRGB(246, 175, 89),
	callback = function(color)
		print("Marker", color:ToHex())
	end,
})

-- Motion opens the keyframe editor. The base color is saved separately.
Section:createColorPicker({
	id = "preferences.pulse", text = "Pulse",
	default = Color3.fromHex("87ABFF"),
	motion = {
		enabled = true, mode = "Oscillation", speed = 0.5,
		keyframes = {Color3.fromHex("87ABFF"), Color3.fromHex("DC9DFF"), Color3.fromHex("72E1C1")},
	},
})

Library:mount()
