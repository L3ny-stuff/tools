local Keybind = require(script.Components.Keybind)
local Notification = require(script.Components.Notification)
local Components = script.Components
local Theme = require(script.Modules.Theme)
local Utility = require(script.Modules.Utility)
local ProfileStore = require(script.Modules.ProfileStore)
local SaveManager = require(script.Modules.SaveManager)
local Fonts = require(script.Modules.Fonts)
local Builder = require(script.Modules.Builder)
local Window = require(Components.Window)
local Settings = require(Components.Settings)
local Navigation = require(Components.Navigation)
local Popup = require(Components.Popup)
local Presets = require(script.Themes.Presets)
local Default = require(script.Themes.Default)

local Validate = require(script.Modules.Validate)

local Design = require(script.Modules.Design)
local Variants = require(script.Modules.Variants)
local DesignProfile = require(script.Modules.DesignProfile)
local Effects = require(script.Modules.Effects)
local Appearance = require(script.Modules.Appearance)
-- types lists the available numeric IDs. defaultTypes records the first ID selected
-- for each family in a focused build. Existing full-library callers keep their defaults.
local Library = {version = "1.10.0", types = Variants.catalog, defaultTypes = Variants.projectDefaults, animations = Effects.names}
local SectionDock=require(script.Modules.SectionDock)
Library.setSectionsLocked=SectionDock.setLocked
Library.resetSectionLayout=SectionDock.reset
local SurfaceEffects=require(script.Modules.SurfaceEffects)
Library.setSurfaceEffects,Library.getSurfaceEffects=SurfaceEffects.set,SurfaceEffects.get
local Header=require(script.Modules.Header)
local PickerLayout=require(script.Modules.PickerLayout)
Library.setPickerOrder,Library.pickerOrders=PickerLayout.set,PickerLayout.names
function Library:createTabStrip(parent,options)
	return require(script.Views.PanelTabs).new(self,parent,options)
end

Library.setPickerPopupType,Library.pickerPopupTypes=PickerLayout.setPopup,PickerLayout.popup.names
Library.subtabStyles=Header.styles
Library.drawSubtabMark=require(script.Modules.PageTabs).drawMark
Library.setHeader,Library.setPageTitle,Library.headerOrders=Header.set,Header.setPage,Header.orders
Library.styles,Library.layouts=Appearance.names,Appearance.layouts
Library.appearanceChoices=Appearance.choices
Library.createBackgroundPage=Settings.backgrounds
Library.setSpacing=require(script.Modules.Spacing).update
Library.setControlPadding=require(script.Modules.Spacing).set
Library.getControlPadding=require(script.Modules.Spacing).get
Library.createSpacingPage=require(script.Modules.Spacing).page
Library.setAppearanceOptions=Appearance.configure
Library.layoutPresets,Library.setLayoutPreset=Appearance.presets,Appearance.preset
Library.setLayoutMode=Appearance.layout
Library.setStyleMode=Appearance.style
Library.createAppearancePage=Appearance.page
Library.hasLayout = require(script.Modules.LayoutPolicy).has
Library.registerLayout = require(script.Modules.LayoutPolicy).register
Library.__index = Library
Library.exportDesign = DesignProfile.export

function Library.new(options)
	if options==nil then options={} end
	Validate.window(options)
	local renderers=require(script.Modules.Renderer).prepare(options.renderers)
	local elements
	-- Resolve design data before creating any rows. Load profile values after mounting.
	options,elements=DesignProfile.read(options)
	Validate.expect(options.saveDesign==nil or type(options.saveDesign)=="boolean","saveDesign","expected a boolean")
	for field,choices in pairs({
		dock=require(Components.Dock).positions,
		pageAnimation=require(Components.PageMotion).styles,
		hideAnimation=require(Components.Visibility).styles,
		notificationPosition={"Screen","Window"},
		floatSide={"Left","Right","Top","Bottom"},
	}) do
		if options[field]~=nil then
			Validate.expect(table.find(choices,options[field])~=nil,"Library.new."..field,"choose "..table.concat(choices,", "))
		end
	end
	local self = setmetatable({Flags = {}, dropdownPages = {}, dropdownModes = {}, colorTransparency = {}, notices = {}, overlays = {}, popupValues = {}}, Library)
	self.renderers=renderers
	self.design, self.layoutPolicy = Design.resolve(options)
	self.designElements=elements
	self.designSections=setmetatable({},{__mode="k"})
	self.saveDesign,self.inlineLayout=options.saveDesign==true,type(options.layout)=="table"
	self.animation = Effects.check(options.animation)
	self.tokens, self.types = self.design, Variants.defaults(options.types)
	self.copyText = options.copyText or (type(setclipboard) == "function" and setclipboard or nil)
	self.themeKey = options.themeKey
	self.livePreview = options.livePreview == true
	self.colorPlayback=options.colorPlayback~=false
	self.settingsTab = options.settingsTab ~= false
	self.appearanceSettings = options.appearanceSettings == true
	self.defaultPickerPopup=PickerLayout.popup.read(options.pickerPopupType,true) or PickerLayout.popup.default
	self.pickerPopupType=self.defaultPickerPopup
	self.savePicker=self.appearanceSettings or options.pickerOrder~=nil
	self.pickerOrder=PickerLayout.read(options.pickerOrder or 1,true)
	self.pickers = {}
	self.definition = {pages = {}}
	self.defaults = table.clone(Default)
	for name, value in pairs(options.theme or {}) do self.defaults[name] = value end
	if options.theme and options.theme.Selected and not options.theme.TabOnColor then
		self.defaults.TabOnColor = options.theme.Selected
	end
	self.Theme = Theme.new(self.defaults)
	self.UI = Utility.new(self.Theme)
	self.UI.surfaces=SurfaceEffects.new(self.Theme,options.surfaceEffects)
	self.UI.design = self.design
	self.sectionDocking=options.sectionDocking==true
	self.showSectionLock=options.showSectionLock==true
	self.sectionsLocked=options.sectionsLocked==true
	self.viewState = require(script.Modules.ViewState).new()
	Fonts.apply(self, options.font or "Builder Sans", options.fontStyle or "Regular", options.labelFonts)
	self.defaultFont, self.defaultStyle = self.font, self.fontStyle
	Appearance.init(self,options)
	self.SaveManager = SaveManager.new(self, ProfileStore.open(options))
	self.Theme:onChanged(function()
		local manager = self.SaveManager
		if manager.autoSave and manager.includeTheme and not self.colorDraft then manager:changed() end
	end)
	require(Components.PageMotion).attach(self, options)
	Window.create(self, options)
	Keybind.attach(self,options)
	return self
end

-- A developer can expose the same preference in their own page and in Settings.
function Library:syncPickers(key, value)
	for _, control in ipairs(self.pickers[key] or {}) do
		if control.value ~= value then control:set(value, true) end
	end
end

function Library:setColorPlayback(enabled)
	assert(type(enabled)=="boolean","Expected true or false")
	if self.colorPlayback~=enabled then
		self.colorPlayback=enabled
		if self.playbackPicker then self.playbackPicker:set(enabled,true) end
		self.SaveManager:changed()
	end
end

function Library:setLivePreview(enabled)
	if self.livePreview ~= (enabled == true) then self.SaveManager:changed() end
	self.livePreview = enabled == true
	if self.previewPicker then self.previewPicker:set(self.livePreview, true) end
end

function Library:notify(settings)
	return Notification.show(self, settings)
end

function Library:bindKey(options)
	return Keybind.register(self, options)
end

function Library:setFont(family, style)
	Fonts.apply(self, family, style)
end

function Library:setLabelFont(role, changes)
	Fonts.update(self, role, changes)
end

function Library:setPreset(name)
	Presets.apply(self, name)
end

-- Pick a different visible palette without moving saved preset IDs.
function Library:randomPreset()
	local names = Presets.names
	local current = table.find(names, self.Theme.Preset)
	local index = math.random(1, #names - (current and #names > 1 and 1 or 0))
	if current and index >= current and #names > 1 then index += 1 end
	local name = names[index]
	self:setPreset(name)
	return name
end

-- Use the same ordered list as the paged preset picker. Wrap at either end.
function Library:cyclePreset(step)
	local names = Presets.names
	local index = table.find(names, self.Theme.Preset) or 1
	local name = names[(index - 1 + (step or 1)) % #names + 1]
	self:setPreset(name)
	self:notify({title = "Theme Preset", text = name, id = "theme"})
	return name
end

function Library:createTab(options)
	return Builder.createTab(self, options)
end

function Library:createProfiles(options)
	options = options or {}
	Validate.options(options,"createProfiles")
	if options.text~=nil then Validate.text(options.text,"createProfiles.text") end
	for _,page in ipairs(self.definition.pages) do
		Validate.expect(not page.profiles,"createProfiles","reuse the existing Profiles tab")
	end
	table.insert(self.definition.pages, {name = options.text or "Profiles", icon = "database", profiles = true})
	return self.SaveManager
end

function Library:mount(data)
	Validate.expect(not self.mounted,"Window:mount","this window is already mounted")
	data = data or self.definition
	for _,page in ipairs(data.pages) do
		if page.subpages then Validate.expect(next(page.subpages)~=nil,page.name,"call createSection or createSubTab before mount") end
	end
	data = Settings.attach(self, data)
	assert(#data.pages > 0, "Create a tab before mounting the window")
	self.mounted = true
	Navigation.create(self, data)
	self.SaveManager:loadAutoloadConfig()
	return self
end

-- Navigate by name even if application tabs have been reordered.
function Library:openSettings(page)
	assert(self.settingsIndex,"Enable appearanceSettings and mount first")
	self:selectTab(self.settingsIndex)
	for _,entry in ipairs(self.tabRows) do
		if entry.name==(page or "General") and entry.select then entry.select() return true end
	end
	return false
end

function Library:openProfiles(anchor)
	return require(Components.QuickProfiles).open(self,anchor or (self.profileButton.Visible and self.profileButton) or self.title)
end

function Library:createStatusPanel(options)
	return require(Components.StatusPanel).create(self,options)
end

function Library:layout()
	Navigation.layout(self)
end

function Library:openMenu(anchor, groups, id)
	if not anchor or type(groups) ~= "table" or #groups == 0 then return end
	return Popup.menu(self, groups, anchor, id)
end

function Library:addControl(section, options)
	local kind = options.kind
	if kind=="Custom" then return section:createControl(options) end
	if kind=="Segments" then return section:createSegments(options) end
	if kind=="IconStrip" then return section:createIconStrip(options) end
	if kind=="Graph" then return section:createGraph(options) end
	if kind=="LineChart" then return section:createLineChart(options) end
	if kind=="Curve" then return section:createCurve(options) end
	if kind=="ItemGrid" then return section:createItemGrid(options) end
	if kind=="BarChart" then return section:createBarChart(options) end
	if kind=="BindTable" then return section:createBindTable(options) end
	if kind == "Progress" then return section:createProgress(options) end
	if kind == "Input" then return section:createInput(options) end
	if kind == "DataTable" then return section:createDataTable(options) end
	if kind == "ListBox" then return section:createListBox(options) end
	if kind == "TextArea" then return section:createTextArea(options) end
	if kind == "Label" then return section:createLabel(options) end
	if kind == "Paragraph" then return section:createParagraph(options) end
	if kind == "Divider" then return section:createDivider(options) end
	if kind == "ButtonColumn" then return section:createButtonColumn(options) end
	if kind == "ButtonColumns" then return section:createButtonColumns(options) end
	if kind == "Buttons" then return section:createButtons(options) end
	if kind == "PageAnimationPicker" then return section:createPageAnimationPicker(options) end
	if kind == "AnimationPicker" then return section:createAnimationPicker(options) end
	if kind == "ScalePicker" then return section:createScalePicker(options) end
	if kind == "NotificationPicker" then return section:createNotificationPicker(options) end
	if kind == "Checkbox" then return section:createCheckbox(options) end
	if kind == "Switch" then return section:createSwitch(options) end
	if kind == "Toggle" then return section:createToggle(options) end
	if kind == "RangeSlider" then return section:createRangeSlider(options) end
	if kind == "Slider" then return section:createSlider(options) end
	if kind == "Keybind" then return section:createKeybind(options) end
	if kind == "KeybindList" then return section:createKeybindList(options) end
	if kind == "DockLock" then return section:createDockLock(options) end
	if kind == "DockPicker" then return section:createDockPicker(options) end
	if kind == "FontPicker" then return section:createFontPicker(options) end
	if kind == "ThemePicker" then return section:createThemePicker(options) end
	if kind == "Disclosure" then return section:createDisclosure(options) end
	if kind == "Dropdown" then return section:createDropdown(options) end
	if kind == "ColorPicker" then return section:createPicker(options) end
	if kind == "Action" then return section:createButton(options) end
	error("[Leny] "..tostring(options.flag or options.id or options.text).." — unknown component kind "..tostring(kind),2)
end

function Library:destroy()
	if self._dispose() then self.screenGui:Destroy() end
end

return Library
