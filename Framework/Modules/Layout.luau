local Keybind = require(script.Parent.Parent.Components.Keybind)
-- Optional Leny/1 section. Only copy known preferences from imported configs.
local Fonts = require(script.Parent.Fonts)
local Layout = {}
local Options = require(script.Parent.OverlayOptions)
local Spacing=require(script.Parent.Spacing)

local function number(value, low, high)
	if type(value) ~= "number" or not (math.abs(value) < math.huge) then return nil end
	return math.clamp(value, low, high)
end

local function title(value)
	if type(value) == "string" and #value <= 256 then return value end
end

function Layout.read(raw)
	if type(raw) ~= "table" then return nil end
	local preferences = require(script.Parent.ViewState).read(raw)
	local result = {
		surfaceEffects=require(script.Parent.SurfaceEffects).read(raw.surfaceEffects),
		pickerPopupType=require(script.Parent.PickerLayout).popup.read(raw.pickerPopupType),
		pickerOrder=require(script.Parent.PickerLayout).read(raw.pickerOrder),
		header=type(raw.header)=="table" and require(script.Parent.Header).read(raw.header) or nil,
		controlPadding=type(raw.controlPadding)=="table" and Spacing.controls(raw.controlPadding) or nil,
		spacing=Spacing.read(raw.spacing),sectionSpacing=Spacing.sections(raw.sectionSpacing),
		layoutMode=title(raw.layoutMode), styleMode=title(raw.styleMode),
		colorMotion=preferences.colorMotion, sectionDock = preferences.sectionDock, paneScroll = preferences.paneScroll, sectionTabs = preferences.sectionTabs, tableSort = preferences.tableSort,
		uiScale = number(raw.uiScale, 65, 150),
		dragSmoothing = number(raw.dragSmoothing, 30, 240),
		width = number(raw.width, 460, 16384),
		height = number(raw.height, 388, 16384),
		compactWidth = number(raw.compactWidth, 344, 460),
		compactHeight = number(raw.compactHeight, 286, 388),
		tabWidth = number(raw.tabWidth, 100, 280),
		tabHeight = number(raw.tabHeight, 46, 120),
		panelX=number(raw.panelX,0,1), panelY=number(raw.panelY,0,1),
		tagX = number(raw.tagX,0,1), tagY = number(raw.tagY,0,1),
		keysX = number(raw.keysX,0,1), keysY = number(raw.keysY,0,1),
		floatX = number(raw.floatX, 0, 1), floatY = number(raw.floatY, 0, 1),
		x = number(raw.x, 0, 1),
		y = number(raw.y, 0, 1),
	}
	if table.find({"Left","Right","Top","Bottom"}, raw.floatSide) then result.floatSide = raw.floatSide end
	if table.find({"Window","Screen"},raw.notificationPosition) then result.notificationPosition = raw.notificationPosition end
	if type(raw.colorTransparency)=="table" then
		result.colorTransparency = {}
		for id,alpha in pairs(raw.colorTransparency) do
			if type(id)=="string" and #id<=512 then result.colorTransparency[id] = number(alpha,0,1) end
		end
	end
	-- A missing mode in an older profile means the configured default.
	if type(raw.dropdownModes) == "table" or type(raw.dropdownPages) == "table" then
		result.dropdownModes = {}
		if type(raw.dropdownModes) == "table" then
			for id, enabled in pairs(raw.dropdownModes) do
				if type(id) == "string" and #id <= 512 and type(enabled) == "boolean" then
					result.dropdownModes[id] = enabled
				end
			end
		end
	end
	if type(raw.dropdownPages)=="table" then
		result.dropdownPages={}
		for id,p in pairs(raw.dropdownPages) do
			if type(id)=="string" and #id<=512 and number(p,1,1000) then result.dropdownPages[id]=math.floor(number(p,1,1000)) end
		end
	end
	if table.find({"Left","Right","Top","Bottom","Outside"} , raw.dock) then result.dock = raw.dock end
	if type(raw.keybinds) == "table" then result.keybinds = Keybind.copy(raw.keybinds) end
	if type(raw.keysMinimized) == "boolean" then result.keysMinimized = raw.keysMinimized end
	if type(raw.sectionsLocked)=="boolean" then result.sectionsLocked=raw.sectionsLocked end
	if type(raw.dockLocked) == "boolean" then result.dockLocked = raw.dockLocked end
	result.feedback,result.popupMotion=title(raw.feedback),title(raw.popupMotion)
	result.presetScope=title(raw.presetScope)
	result.presetButtons,result.headingPlacement=title(raw.presetButtons),title(raw.headingPlacement)
	result.density,result.corners,result.motionSpeed=title(raw.density),title(raw.corners),title(raw.motionSpeed)
	if type(raw.plainSections)=="boolean" then result.plainSections=raw.plainSections end
	if type(raw.keepFont)=="boolean" then result.keepFont=raw.keepFont end
	if type(raw.panelVisible)=="boolean" then result.panelVisible=raw.panelVisible end
	if table.find(Options.effects, raw.titleEffect) then result.titleEffect=raw.titleEffect end
	if type(raw.watermarkStyle)=="number" and Options.styles[raw.watermarkStyle] then result.watermarkStyle=raw.watermarkStyle end
	result.watermarkFields=Options.readFields(raw.watermarkFields)
	if type(raw.watermark) == "boolean" then result.watermark = raw.watermark end
	if type(raw.showKeybinds) == "boolean" then result.showKeybinds = raw.showKeybinds end
	if type(raw.colorPlayback)=="boolean" then result.colorPlayback=raw.colorPlayback end
	if type(raw.livePreview) == "boolean" then result.livePreview = raw.livePreview end
	if type(raw.smoothDragging) == "boolean" then result.smoothDragging = raw.smoothDragging end
	if type(raw.collapsed) == "boolean" then result.collapsed = raw.collapsed end
	if table.find(Fonts.roles, raw.fontRole) then result.fontRole = raw.fontRole end
	if table.find(require(script.Parent.Parent.Components.PageMotion).styles, raw.pageAnimation) then result.pageAnimation = raw.pageAnimation end
	if table.find(require(script.Parent.Parent.Components.Visibility).styles, raw.hideAnimation) then result.hideAnimation = raw.hideAnimation end
	if table.find(Fonts.families, raw.font) then result.font = raw.font end
	if table.find(Fonts.styles, raw.fontStyle) then result.fontStyle = raw.fontStyle end
	if type(raw.labelFonts) == "table" then result.labelFonts = Fonts.copy(raw.labelFonts) end
	local nav = raw.navigation
	if type(nav) == "table" and title(nav.page) then
		local items = {}
		if type(nav.items) == "table" then
			for key, value in pairs(nav.items) do
				if title(key) and title(value) then items[key] = value end
			end
		end
		local folded = {}
		if type(nav.folded) == "table" then
			for key,value in pairs(nav.folded) do
				if type(key)=="string" and #key<=512 and value==true then folded[key]=true end
			end
		end
		result.navigation = {
			folded = folded,
			page = nav.page, items = items,
			scroll = number(nav.scroll, 0, 1000000) or 0,
			sidebarScroll = number(nav.sidebarScroll, 0, 1000000) or 0,
		}
	end
	return result
end

return Layout
