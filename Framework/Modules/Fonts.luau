-- Store readable names in profiles. Resolve the Roblox Font only when the choice changes.
local Fonts = {}
local Pixel=require(script.Parent.Pixel)
Fonts.families = {"Montserrat", "Builder Sans", "Source Sans", "Roboto", "Roboto Mono", "Pixel", "Jura"}
Fonts.styles = {"Light", "Regular", "Medium", "Bold", "Italic", "Bold italic"}

local families = {
	Pixel = Font.fromEnum(Enum.Font.Jura).Family,
	Jura = Font.fromEnum(Enum.Font.Jura).Family,
	Montserrat = "rbxassetid://11702779517",
	["Builder Sans"] = Font.fromEnum(Enum.Font.BuilderSans).Family,
	["Source Sans"] = Font.fromEnum(Enum.Font.SourceSans).Family,
	Roboto = Font.fromEnum(Enum.Font.Roboto).Family,
	["Roboto Mono"] = Font.fromEnum(Enum.Font.RobotoMono).Family,
}

Fonts.roles = {"All labels", "Window title", "Breadcrumb", "Tab groups", "Tabs", "Section titles",
	"Controls", "Values", "Buttons", "Menu items", "Profiles"}
-- Design defaults are separate from profile overrides. Changing "All labels"
-- should resize every role the developer or player hasn't customized.
local defaultSizes = {
	["All labels"] = 16, ["Window title"] = 17, Breadcrumb = 15, ["Tab groups"] = 15,
	Tabs = 16, ["Section titles"] = 16, Controls = 16, Values = 14,
	Buttons = 15, ["Menu items"] = 15, Profiles = 15,
}
local weights = {["Window title"] = "Medium", Tabs = "Medium", ["Section titles"] = "Medium"}
local faces = {}

local function face(family, style)
	local cache = faces[family]
	if not cache then cache = {} faces[family] = cache end
	if family=="Pixel" and style=="Regular" then style="Medium" end
	if cache[style] then return cache[style] end
	local italic = style == "Italic" or style == "Bold italic"
	local weight = style == "Bold italic" and "Bold" or style == "Italic" and "Regular" or style
	cache[style] = Font.new(families[family], Enum.FontWeight[weight], italic and Enum.FontStyle.Italic or Enum.FontStyle.Normal)
	return cache[style]
end

-- Store only explicit overrides. Old profiles inherit the global font.
function Fonts.copy(raw)
	local result = {}
	if type(raw) ~= "table" then return result end
	for _, role in ipairs(Fonts.roles) do
		local input = raw[role]
		if type(input) == "table" then
			local row = {}
			if role ~= "All labels" then
				if table.find(Fonts.families, input.font) then row.font = input.font end
				if table.find(Fonts.styles, input.fontStyle) then row.fontStyle = input.fontStyle end
			end
			if type(input.size) == "number" and input.size >= 10 and input.size <= 17 then
				row.size = math.round(input.size)
			end
			if next(row) then result[role] = row end
		end
	end
	return result
end

local sizes = {["Window title"]="TitleSize", ["Section titles"]="HeadingSize", Controls="LabelSize",
	Values="ValueSize", Buttons="ButtonSize", ["Menu items"]="MenuSize"}
local function resolve(window, role)
	local row = window.labelFonts[role] or {}
	local all = window.labelFonts["All labels"] or {}
	local style = window.fontStyle == "Regular" and weights[role] or window.fontStyle
	-- A title follows the size of its rows until explicitly sized on its own.
	local controls = window.labelFonts.Controls
	local inherited = role == "Section titles" and controls and controls.size
	local family = row.font or window.font
	return family, row.fontStyle or style, row.size or inherited or all.size or (family=="Pixel" and 12) or window.design[sizes[role]] or window.design.FontSize or defaultSizes[role]
end

-- TextScaled constraints are in rendered pixels. Only remeasure constrained
-- labels under the window root. Separate overlays keep their own scale.
local function cap(UI,label,entry,size)
	if not entry.limit then return end
	local factor=UI.scale and (label:IsDescendantOf(UI.scaleRoot) or (UI.pageCache and label:IsDescendantOf(UI.pageCache))) and UI.scale.Scale or 1
	entry.limit.MaxTextSize=math.max(9,math.round(size*factor))
end
function Fonts.rescale(UI)
	for label,entry in pairs(UI.scaledLabels) do
		if label.Parent then cap(UI,label,entry,UI.faces[entry.role].size or entry.size) end
	end
end
local function styleLabel(UI, label, entry)
	local style = UI.faces[entry.role]
	local size = style.size or entry.size
	label.FontFace, label.TextSize = style.face, size
	cap(UI,label,entry,size)
	entry.pixel=style.pixel
	if entry.render then entry.render() elseif entry.pixel then Pixel.attach(UI,label,entry) end
end

function Fonts.track(UI, label, role, size, fit)
	local entry = {role = role, size = size}
	if fit then
		label.TextTruncate = Enum.TextTruncate.None
		label.TextScaled = true
		UI.scaledLabels[label]=entry
		entry.limit = UI:make("UITextSizeConstraint", label, {MinTextSize = 9, MaxTextSize = size})
	end
	local labels = UI.labels[role]
	labels[label] = entry
	styleLabel(UI, label, entry)
	label.Destroying:Connect(function() labels[label] = nil UI.scaledLabels[label]=nil end)
end

function Fonts.value(window, field)
	local role = window.fontRole
	local family, style, size = resolve(window, role)
	if field == "role" then return role end
	if field == "font" then return family end
	if field == "fontStyle" then return style end
	return size or defaultSizes[role] or 12
end

local function syncPickers(window)
	for _, control in ipairs(window.pickers.typography or {}) do
		local value = Fonts.value(window, control.fontKey)
		if control.value ~= value then control:set(value, true) end
	end
end

function Fonts.apply(window, family, style, overrides)
	family = family or window.font or Fonts.families[1]
	style = style or window.fontStyle or Fonts.styles[1]
	assert(families[family] and table.find(Fonts.styles, style), "Unknown font or style")
	window.font, window.fontStyle = family, style
	window.fontRole = window.fontRole or "All labels"
	if overrides ~= nil then window.labelFonts = Fonts.copy(overrides) end
	window.labelFonts = window.labelFonts or {}
	local UI = window.UI
	UI.labels = UI.labels or {}
	UI.faces, UI.font = UI.faces or {}, face(family, style)
	local changed = false
	for _, role in ipairs(Fonts.roles) do
		local f, s, size = resolve(window, role)
		local previous, nextFace = UI.faces[role], face(f, s)
		local pixel=f=="Pixel" and (s=="Regular" or s=="Medium" or s=="Bold")
		if previous and previous.face == nextFace and previous.size == size and previous.pixel==pixel then continue end
		-- Preserve unchanged role entries so wrapped labels keep their measured bounds.
		UI.faces[role] = {face = nextFace, size = size, pixel=pixel}
		UI.labels[role] = UI.labels[role] or {}
		for label, entry in pairs(UI.labels[role]) do styleLabel(UI, label, entry) end
		changed = true
	end
	syncPickers(window)
	if changed and window.SaveManager then window.SaveManager:changed() end
	if changed and window.reflowMenu then window.reflowMenu() end
	if changed and window.active then
		if window.pageTabs or window.horizontal then
			-- Remeasure icons, captions and dropdown arrows after a live font change.
			require(script.Parent.Parent.Components.Dock).list(window,true)
			window.refreshDock()
		else window:layout() end
	end
end

function Fonts.update(window, role, changes)
	assert(table.find(Fonts.roles, role), "Unknown label type")
	local row = table.clone(window.labelFonts[role] or {})
	if not changes then
		row = {}
		if role == "All labels" then
			window.font, window.fontStyle = window.defaultFont, window.defaultStyle
		end
	else
		if changes.font then assert(families[changes.font], "Unknown font") end
		if changes.fontStyle then assert(table.find(Fonts.styles, changes.fontStyle), "Unknown style") end
		if role == "All labels" then
			window.font = changes.font or window.font
			window.fontStyle = changes.fontStyle or window.fontStyle
		else
			row.font = changes.font or row.font
			row.fontStyle = changes.fontStyle or row.fontStyle
		end
		if changes.size then row.size = tonumber(changes.size) end
	end
	window.labelFonts[role] = row
	Fonts.apply(window, nil, nil, window.labelFonts)
end

function Fonts.choose(window, field, value)
	if field == "role" then
		if not table.find(Fonts.roles, value) then return end
		if window.fontRole ~= value then window.SaveManager:changed() end
		window.fontRole = value
		syncPickers(window)
	else
		Fonts.update(window, window.fontRole, {[field] = value})
	end
end

return Fonts
