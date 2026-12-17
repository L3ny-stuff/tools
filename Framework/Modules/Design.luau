-- Each window owns a frozen copy. Theme and profile changes stay independent
-- of the geometry chosen by the author. Unset radii and fonts keep role defaults.
local Validate = require(script.Parent.Validate)
local Policy = require(script.Parent.LayoutPolicy)
local defaults = {
	RowHeight = 40, SectionPadding = 12, ComponentSpacing = 0, BorderThickness = 1,
	ToggleStyle = "Switch", SliderStyle = "Stacked", RangeSliderStyle = "Stacked",
	DropdownStyle = "Inline", NavigationStyle = "Sidebar",
}
local bounds = {
	WindowRadius = {0,22},
	SectionRadius = {0,20},
	ControlRadius = {0,16},
	ButtonRadius = {0,18},
	ButtonHeight = {22,40},
	ButtonGap = {2,14},
	FieldHeight = {22,36},
	CheckboxSize = {12,20},
	CheckboxRadius = {0,10},
	LabelGap = {4,14},
	TrackHeight = {2,12},
	ThumbSize = {8,16},
	SectionGap = {0,36},
	PagePadding = {4,30},
	TitleSize = {10,22},
	HeadingSize = {10,18},
	LabelSize = {10,18},
	ValueSize = {10,18},
	ButtonSize = {10,18},
	MenuSize = {10,18},
	RowPadding = {2,12},
	CornerRadius = {0, 16}, RowHeight = {24, 64}, SectionPadding = {6, 20},
	ComponentSpacing = {0, 20}, BorderThickness = {0, 3}, FontSize = {10, 16},
}
local tracks = {"Inline", "Stacked", "Classic", "Meter"}
local styles = {
	ToggleStyle = {"Switch", "Checkbox"}, SliderStyle = tracks, RangeSliderStyle = tracks,
	DropdownStyle = {"Inline", "Stacked"},
}

local Design = {}
function Design.resolve(options)
	local config = table.clone(defaults)
	local overrides = {}
	for _, field in ipairs({"design","tokens"}) do
		local source = options[field]
		if source ~= nil then
			Validate.expect(type(source)=="table", "Library.new." .. field, "expected a table")
			for key, value in pairs(source) do
				if field=="tokens" then Validate.expect(bounds[key]~=nil,"tokens."..tostring(key),"unknown design token") end
				overrides[key] = value
			end
		end
	end
	for key, value in pairs(overrides) do
		local range, names = bounds[key], styles[key]
		local where = "design." .. tostring(key)
		if range then
			local n = Validate.number(value, where)
			Validate.expect(n%1 == 0 and n >= range[1] and n <= range[2], where, "use an integer from " .. range[1] .. " to " .. range[2])
		elseif key == "NavigationStyle" then
			Validate.text(value,where)
			Policy.resolve(value)
		elseif names then
			Validate.expect(table.find(names, value) ~= nil, where, "choose " .. table.concat(names, ", "))
		else
			Validate.expect(false, where, "unknown design option")
		end
		config[key] = value
	end
	local choice = if options.layout == nil then config.NavigationStyle else options.layout
	local policy,name = Policy.resolve(choice)
	config.NavigationStyle = name
	return table.freeze(config), policy
end

return table.freeze(Design)
