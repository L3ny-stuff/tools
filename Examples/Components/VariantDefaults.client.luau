-- Project defaults and per-row overrides
-- Inspect the active catalog and compare the inherited selection with every retained override.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({name = "LenyExampleDefaults", title = "Design choices", settingsTab = false})
local Page = Library:createTab({text = "Design", icon = "grid"}):createSubTab({text = "Defaults"})
local Summary = Page:createSection({text = "Enabled types"})

-- A selection such as Checkbox=12,1 keeps both IDs. Sorting is only for display.
-- The default comes from the selection order, even if the smaller number is also available.
local families = {"Checkbox", "Switch", "Dropdown", "ColorPicker", "Slider", "RangeSlider",
	"Input", "Button", "Section", "Divider", "Progress"}
for _, family in ipairs(families) do
	local names = Leny.types[family]
	local ids = {}
	for id in pairs(names) do table.insert(ids, id) end
	table.sort(ids)
	if #ids > 0 then
		local inherited = Leny.defaultTypes[family]
		local suffix = inherited and ("   Default " .. inherited) or "   Default 1"
		Summary:createLabel({text = family .. suffix})
		-- Families often share the same ID list. Give repeated text a unique row identity.
		Summary:createParagraph({id = "ids." .. family, text = table.concat(ids, ", ")})
	end
end

local primary = Leny.defaultTypes.Checkbox or 1
local enabled = Leny.types.Checkbox
if enabled[primary] then
	local Preview = Page:createSection({text = "Checkbox preview", position = "Right"})
	-- Let the library choose the first row. Explicit types are only for deliberate exceptions.
	Preview:createCheckbox({
		text = primary .. "   " .. enabled[primary],
		id = "preview.primary",
		state = true,
	})
	local overrides = {}
	for id in pairs(enabled) do
		if id ~= primary then table.insert(overrides, id) end
	end
	table.sort(overrides)
	for _, id in ipairs(overrides) do
		Preview:createCheckbox({
			text = id .. "   " .. enabled[id],
			id = "preview.alternate." .. id,
			type = id,
			state = true,
		})
	end
end

Library:createProfiles()
Library:mount()
