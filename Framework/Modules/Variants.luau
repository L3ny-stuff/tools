-- Index is a public, stable ID. Append new entries without renumbering existing ones.
local Validate = require(script.Parent.Validate)
local catalog = {
	Keybind = table.freeze({"Classic", "Bracket", "Keycap", "Split badge"}),
	Segments = table.freeze({"Inset", "Underline", "Pills", "Solid", "Outline", "Top line", "Hairline inset", "Frosted underline", "Halo pills", "Twin edge solid", "Bevel outline", "Soft tint top line", "Inset inset", "Edge fade underline", "Notched pills", "Two-tone solid"}),
	IconStrip = table.freeze({"Tiles", "Indicator", "Round", "Filled", "Outline", "Top line", "Hairline tiles", "Frosted indicator", "Halo round", "Twin edge filled", "Bevel outline", "Soft tint top line", "Inset tiles", "Edge fade indicator", "Notched round", "Two-tone filled"}),
	Curve = table.freeze({"Smooth area", "Linear", "Dotted spline", "Columns", "Outline", "Ribbon", "Hairline smooth area", "Frosted linear", "Halo dotted spline", "Twin edge columns", "Bevel outline", "Soft tint ribbon", "Inset smooth area", "Edge fade linear", "Notched dotted spline", "Two-tone columns"}),
	ItemGrid = table.freeze({"Tiles", "Wide cards", "List", "Color bands", "Swatch list", "Medallions", "Hairline tiles", "Frosted wide cards", "Halo list", "Twin edge color bands", "Bevel swatch list", "Soft tint medallions", "Inset tiles", "Edge fade wide cards", "Notched list", "Two-tone color bands"}),
	BarChart = table.freeze({"Columns", "Horizontal", "Gradient", "Lollipops", "Floating caps", "Centered", "Hairline columns", "Frosted horizontal", "Halo gradient", "Twin edge lollipops", "Bevel floating caps", "Soft tint centered", "Inset columns", "Edge fade horizontal", "Notched gradient", "Two-tone lollipops"}),
	BindTable = table.freeze({"Stacked", "Accent rail", "Compact", "Pills", "Keycaps", "Ruled", "Hairline stacked", "Frosted accent rail", "Halo compact", "Twin edge pills", "Bevel keycaps", "Soft tint ruled", "Inset stacked", "Edge fade accent rail", "Notched compact", "Two-tone pills"}),
	Checkbox = table.freeze({"Inset tick", "Outline tick", "Round tick", "Radio dot", "Solid square", "Diamond", "Cross", "Plus", "Dash", "Double ring", "Flag", "Pixel tick", "Hairline inset tick", "Frosted outline tick", "Halo round tick", "Twin edge radio dot", "Bevel solid square", "Soft tint diamond", "Inset cross", "Edge fade plus", "Notched dash", "Two-tone double ring", "Recessed light", "Double box"}),
	Switch = table.freeze({"Pill", "Slim", "Square", "Outline", "Power", "Split", "Material", "Rocker", "Ring", "Diamond", "Hairline pill", "Frosted slim", "Halo square", "Twin edge outline", "Bevel power", "Soft tint split", "Inset material", "Edge fade rocker", "Notched ring", "Two-tone diamond", "Console slider", "Power rail"}),
	Slider = table.freeze({"Stacked circle", "Thin line", "Stepped", "Pin", "Gradient", "Diamond", "Meter", "Inline", "Halo", "Grip", "Rounded fill", "Notched", "Hairline stacked circle", "Frosted thin line", "Halo stepped", "Twin edge pin", "Bevel gradient", "Soft tint diamond", "Inset meter", "Edge fade inline", "Notched halo", "Two-tone grip", "Bevel needle", "Survey track"}),
	Dropdown = table.freeze({"Chevron", "Outline", "Pill", "Underline", "Accent rail", "Split arrow", "Compact", "Tag", "Double rail", "Focus dot", "Grid", "Pinned", "Hairline chevron", "Frosted outline", "Halo pill", "Twin edge underline", "Bevel accent rail", "Soft tint split arrow", "Inset compact", "Edge fade tag", "Notched double rail", "Two-tone focus dot", "Flush list", "Accent list"}),
	Button = table.freeze({"Quiet", "Solid", "Outline", "Ghost", "Pill", "Gradient", "Raised", "Link", "Tinted", "Rail", "End caps", "Inset line", "Hairline quiet", "Frosted solid", "Halo outline", "Twin edge ghost", "Bevel pill", "Soft tint gradient", "Inset raised", "Edge fade link", "Notched tinted", "Two-tone rail", "Command bevel", "Corner trim"}),
	Input = table.freeze({"Soft", "Outline", "Pill", "Underline", "Left rail", "Terminal", "Search", "Inset", "Double rail", "Focus dot", "Bracket", "Pinned", "Hairline soft", "Frosted outline", "Halo pill", "Twin edge underline", "Bevel left rail", "Soft tint terminal", "Inset search", "Edge fade inset", "Notched double rail", "Two-tone focus dot", "Terminal well", "Ticket"}),
	Progress = table.freeze({"Capsule", "Segments", "Gradient", "Hairline", "Ticks", "Blocks", "Runner", "Stripes", "Hairline capsule", "Frosted segments", "Halo gradient", "Twin edge hairline", "Bevel ticks", "Soft tint blocks", "Inset runner", "Edge fade stripes", "Notched capsule", "Two-tone segments"}),
	Section = table.freeze({"Classic", "Diamond rule", "Left rail", "Underline", "Tinted header", "Numbered", "Pill", "Bracket", "Minimal", "Solid banner", "Corner frame", "Spine", "Dashed", "Aurora", "Inset border", "Status dot", "Index stripe", "Twin rules", "Dot grid", "Folded corner", "Fine frame", "Frosted panel", "Accent halo", "Twin border", "Beveled edge", "Tinted surface", "Inner frame", "Fading border", "Corner ticks", "Two-tone frame", "Joined tabs", "Inset tabs", "Capped tabs", "Bracket tabs"}),
	Divider = table.freeze({"Accent", "Faded", "Double", "Dashed", "Diamond", "Dots", "Bookends", "Triple dot", "Fine dash", "Center gap", "Pulse", "Crosshair", "Inset rule", "Fading ends", "Linked circles", "Gradient pair"}),
	ColorPicker = table.freeze({"Compact HSV", "Vertical hue", "Swatch palette", "RGB channels", "Before and after", "Hue spectrum", "HSV channels", "Tonal ramp", "Palette matrix", "Left hue", "Hairline compact hsv", "Frosted vertical hue", "Halo swatch palette", "Twin edge rgb channels", "Bevel before and after", "Soft tint hue spectrum", "Inset hsv channels", "Edge fade tonal ramp", "Notched palette matrix", "Two-tone left hue", "Beveled sample", "Split chip"}),
}
catalog.RangeSlider = catalog.Slider
catalog.Toggle = catalog.Checkbox
-- Focused builds populate this table once. IDs retain their original numbers.
local projectDefaults = table.freeze({})
local Variants = {catalog = table.freeze(catalog), projectDefaults = projectDefaults}

function Variants.check(family, index)
	local names = catalog[family]
	Validate.expect(names ~= nil, "types." .. tostring(family), "unknown element family")
	if index ~= nil then
		Validate.expect(type(index) == "number" and index % 1 == 0 and index >= 1 and index <= #names,
			family .. ".type", "use an integer from 1 to " .. #names)
	end
	return index
end

-- A window may override one family without losing the project's other defaults.
-- Never infer a primary choice from the smallest ID. Focused catalogs can have gaps.
function Variants.defaults(overrides)
	if overrides == nil then return projectDefaults end
	Validate.expect(type(overrides) == "table", "Library.new.types", "expected a table")
	local result = table.clone(projectDefaults)
	for family, n in pairs(overrides) do
		result[family] = Variants.check(family, n)
	end
	return table.freeze(result)
end

-- Match the control identity and family so a renamed label can inherit its saved design.
function Variants.restore(section,options,family)
	local window = section.window
	if not next(window.designElements) then return options end
	local id=options.id or options.flag or section.id.."/"..options.text
	local saved=window.designElements[id]
	if not saved or not (saved.family==family or family=="Toggle" and (saved.family=="Checkbox" or saved.family=="Switch")) then return options end
	local copy=table.clone(options)
	copy.type,copy.animation=saved.type,saved.animation
	if family=="ColorPicker" and saved.popupType then copy.popupType=saved.popupType end
	if family=="Toggle" then copy.style=saved.family end
	return copy
end

function Variants.primary(window,family)
	return window.types[family] or (catalog[family][1] and 1)
end

function Variants.get(window, options, family)
	if options.type ~= nil then return Variants.check(family, options.type) end
	-- Legacy style strings are still explicit per-row choices.
	if options.style ~= nil then return nil end
	return window.types[family]
end

return table.freeze(Variants)
