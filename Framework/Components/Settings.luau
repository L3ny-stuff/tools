-- The built-in tab uses the same section constructors as a developer's own pages.
-- Keep IDs independent of page captions so existing profiles still apply.
local Section = require(script.Parent.Section)
local Settings = {}
local Variants=require(script.Parent.Parent.Modules.Variants)

local function section(window, page, column, title)
	local group = Section.create(window, page.root, {text = title, id = "Settings/" .. title})
	table.insert(page.columns[column], group)
	return group
end

local function themeSlider(group, text, key, invert, id)
	local theme = group.window.Theme
	local function percent(value)
		return math.round((invert and 1 - value or value) * 100)
	end
	local slider = group:createSlider({
		text = text, id = id, step = 1, min = 0, max = 100, suffix = "%", save = false, type = Variants.primary(group.window,"Slider"),
		default = percent(theme[key]),
		callback = function(value)
			theme:setTheme(key, invert and 1 - value / 100 or value / 100)
		end,
	})
	theme:onChanged(function(name, value)
		if name == key and slider.value ~= percent(value) then slider:set(percent(value), true) end
	end,slider.root)
end

-- Independent surface transparency. Save once in profile.theme, never as
-- additional flags, so any number of settings pages can share these sliders.
local surfaces={
	{"Window","Window base"},{"Rail","Icon rail"},{"Sidebar","Tab holder"},{"Page","Page background"},
	{"Section","Sections"},{"Control","Controls"},{"TabOn","Selected tab"},{"TabOff","Inactive tabs"},{"Shadow","Shadow"},
}
local function backgrounds(group,first,last,prefix)
	for i=first,last do
		local field=surfaces[i]
		themeSlider(group,field[2],field[1].."Transparency",false,prefix..field[1])
	end
end
function Settings.backgrounds(window,tab,options)
	options=options or {}
	assert(not window.backgroundPage,"One background page per window")
	window.backgroundPage=true
	return tab:createSubTab({text=options.text or "Backgrounds",group=options.group,build=function(page)
		local left=page:createSection({text="Window transparency",id="backgrounds.window"})
		local right=page:createSection({text="Element transparency",id="backgrounds.elements",position="Right"})
		backgrounds(left,1,4,"background.")
		backgrounds(right,5,#surfaces,"background.")
		left:createParagraph({text="0% is opaque. At 100% the layer underneath is visible. Increase window transparency too if you want to see through to the world."})
		left:createButton({text="Reset transparency",id="background.reset",callback=function()
			for _,field in ipairs(surfaces) do
				local k=field[1].."Transparency"
				window.Theme:setTheme(k,window.defaults[k])
			end
		end})
	end})
end

local function typographyPage(window,page)
	local typography = section(window, page, 1, "Typography")
	typography:createFontPicker({property = "role"})
	typography:createFontPicker({property = "font"})
	typography:createFontPicker({property = "fontStyle"})
	typography:createFontPicker({property = "size"})
	typography:createButton({text = "Reset label type", callback = function()
		window:setLabelFont(window.fontRole, nil)
	end})
end
local function general(window, page)
	local keys = section(window, page, 1, "Keybinds")
	keys:createKeybindList({text = "Show keybinds", builtIn = true})
	window.minimizePicker = keys:createToggle({
		text = "Minimize list", state = window.keysMinimized, save = false,
		callback = function(value) window:setKeysMinimized(value) end,
	})
	-- Reuse the original binding, including its callback and profile ID.
	function window:addSettingsBinding(binding)
		keys:createKeybind({binding = binding, rowId = "Settings/Keybinds/Binding/" .. binding.id})
		if self.active == page then self:layout() end
	end
	for _, binding in ipairs(window.bindings) do window:addSettingsBinding(binding) end

	keys:createButton({text = "Hide UI", id = "Settings/Keybinds/Hide UI  ·  Right Shift", tip = "Right Shift restores the window. On touch, tap Show UI.", callback = function()
		window:setVisible(false)
		window:notify("Press Right Shift to show the UI.")
	end})
	keys:createButton({
		id = "Settings/Keybinds/Destroy UI", text = "Destroy UI", important = true,
		tip = "Remove this window and its shortcuts. Use Hide UI for a temporary close.",
		confirmTitle = "Destroy UI?", confirmLabel = "Destroy UI",
		confirmText = "Unsaved changes will be lost. Run the UI again to reopen it.",
		callback = function() window:destroy() end,
	})

	local display = section(window, page, 2, "Window")
	display:createScalePicker({style="Dropdown"})
	display:createDockPicker()
	if window.showSectionLock or window.sectionDocking or window.dockCards then
		window.sectionLockControl=display:createToggle({text="Lock section positions",id="Settings/Sections/Locked",state=window.sectionsLocked,save=false,callback=function(v) window:setSectionsLocked(v) end})
		display:createButton({text="Reset section positions",id="Settings/Sections/Reset",callback=function() window:resetSectionLayout() end})
	end
	if window.showDockLock then
		display:createDockLock({id="Settings/Window/Lock dock",text="Lock tabs and subtabs"})
	end
	if not window.appearanceSettings then
		display:createAnimationPicker()
		display:createPageAnimationPicker()
	end
	if not window.backgroundPage then
		themeSlider(display, "Transparency", "WindowTransparency")
		themeSlider(display, "Shadow opacity", "ShadowTransparency", true)
	end
	local shadows = display:createToggle({
		text = "Shadows", state = window.Theme.Shadows, save = false, important = true,
		confirmText = "This changes shadows across the entire window.",
		callback = function(value) window.Theme:setTheme("Shadows", value) end,
	})
	window.Theme:onChanged(function(key, value)
		if key == "Shadows" then shadows:set(value, true) end
	end)
	display:createButton({
		text = "Reset layout", important = true, confirmLabel = "Reset layout",
		confirmText = "Restore the original window size, position and tab placement?",
		callback = function() window:resetLayout() end,
	})

	local drag = section(window, page, 2, "Window dragging")
	window.smoothToggle = drag:createToggle({
		text = "Smooth dragging", state = window.smoothDragging, save = false,
		callback = function(enabled) window:setSmoothDragging(enabled) end,
	})
	window.smoothSlider = drag:createSlider({
		text = "Smoothing", type=Variants.primary(window,"Slider"), min = 30, max = 240, default = window.dragSmoothing,
		suffix = " ms", save = false, tip = "Higher values make the window follow more gradually.",
		callback = function(ms) window:setDragSmoothing(ms) end,
	})
	local options = require(script.Parent.Parent.Modules.OverlayOptions)
	local overlays = section(window, page, 2, "Title and watermark")
	window.titleChoice = overlays:createDropdown({text="Title effect",list=options.effects,default=window.titleEffect,save=false,
		callback=function(value) window:setTitleEffect(value) end})
	window.tagToggle = overlays:createToggle({text="Show watermark",state=window.watermark,save=false,
		callback=function(value) window:setWatermark(value) end})
	window.tagStyle = overlays:createDropdown({text="Watermark style",list=options.styles,default=options.styles[window.watermarkStyle],save=false,
		callback=function(value) window:setWatermarkStyle(table.find(options.styles,value)) end})
	window.tagFields = overlays:createDropdown({text="Watermark fields",list=options.fields,multi=true,default=table.clone(window.watermarkFields),save=false,
		callback=function(values) window:setWatermarkFields(values) end})
	local notices = section(window, page, 2, "Notifications")
	notices:createNotificationPicker({text = "Position"})
	notices:createButton({text = "Test notifications", callback = function()
		window:notify({title = "Layout", text = "Tab holder · " .. window.dock, duration = 4})
		window:notify({title = "Theme Preset", text = window.Theme.Preset, duration = 6})
		window:notify({title = "Notifications", text = "Click a message to dismiss it.", duration = 8})
	end})

	if not window.appearanceSettings then typographyPage(window,page) end
end

local function palette(window, page)
	-- Preserve the previous picker ID so older profiles remember their dropdown page.
	local presets = section(window, page, 1, "Theme")
	presets:createThemePicker({text = "Theme Preset", id = "Settings/Color Settings/Theme", notify = true})
	presets:createButtons({
		id = "theme.actions", text = "Browse themes",
		buttons = {
			{text = "Previous", callback = function() window:cyclePreset(-1) end},
			{text = "Next", callback = function() window:cyclePreset(1) end},
			{text = "Default", callback = function() window:setPreset("Default") end},
		},
	})
	presets:createButton({
		id = "theme.random", text = "Random theme",
		callback = function() window:randomPreset() end,
	})
	local surfaces = section(window, page, 1, "Surfaces")
	local details = section(window, page, 2, "Details")
	local seen = {}
	local original = {PrimaryColor = "Accent", TabOnColor = "Tab On", Section = "Section", Control = "Controls", SecondaryTextColor = "Text"}

	local function color(group, text, key)
		local id = original[key] and "Settings/Color Settings/" .. original[key]
		if key == "Sidebar" then id = "Settings/Surfaces/Sidebar" end
		group:createPicker({text = text, key = key, id = id})
		seen[key] = true
	end
	color(surfaces, "Window", "Window")
	color(surfaces, "Icon rail", "Rail")
	color(surfaces, "Tab list", "Sidebar")
	color(surfaces, "Page background", "Page")
	color(surfaces, "Section", "Section")
	color(surfaces, "Controls", "Control")
	color(surfaces, "Selected tab", "TabOnColor")
	color(surfaces, "Add-on button", "Selected")
	color(surfaces, "Shadow", "Shadow")
	if not window.backgroundPage then
		themeSlider(surfaces, "Inactive tab transparency", "TabOffTransparency")
		backgrounds(section(window,page,2,"Background transparency"),2,7,"Settings/transparency/")
	end
	color(details, "Accent", "PrimaryColor")
	color(details, "Titles", "PrimaryTextColor")
	color(details, "Text", "SecondaryTextColor")
	color(details, "Muted text", "Muted")
	color(details, "Inactive", "Inactive")
	color(details, "Handles", "Handle")
	color(details, "Outline", "Line")
	color(details, "Divider", "Divider")
	local custom
	for _, key in ipairs(window.Theme:getKeys()) do
		if not seen[key] and typeof(window.Theme[key]) == "Color3" then
			custom = custom or section(window, page, 2, "Custom colors")
			custom:createPicker({text = key, key = key})
		end
	end
	local options = section(window, page, 2, "Color preferences")
	window.playbackPicker=options:createToggle({
		text="Play animated colors",state=window.colorPlayback,save=false,
		callback=function(on) window:setColorPlayback(on) end,
	})
	window.previewPicker = options:createToggle({
		text = "Live preview", state = window.livePreview, save = false,
		callback = function(enabled) window:setLivePreview(enabled) end,
	})
	options:createButton({
		text = "Reset colors", important = true, confirmLabel = "Reset colors",
		confirmText = "Restore the original colors and transparency for this window?",
		callback = function() window.Theme:apply(window.defaults) end,
	})
end

function Settings.attach(window, data)
	if not window.settingsTab then return data end
	for _, page in ipairs(data.pages) do
		if page.name:lower() == "settings" then return data end
	end
	-- Register before the first click on Settings. Existing shortcuts take priority.
	local key = window.themeKey
	if key == nil then key = "P" end
	for _, binding in ipairs(window.bindings) do
		if binding.id == "ui.preset" then key = false break end
	end
	if key then
		local previous
		window:bindKey({
			id = "ui.preset", text = "Next theme", default = key,
			callback = function(active)
				if active == false then
					if previous then window:setPreset(previous) end
				else
					previous = window.Theme.Preset
					window:cyclePreset()
				end
			end,
		})
	end
	-- Developers can reuse the same table across windows.
	local result = table.clone(data)
	result.pages = table.clone(data.pages)
	if window.appearanceSettings then
		-- Use the same lazy page builder as custom tabs without mutating the
		-- caller's page list. Shortcuts and theme pickers share the original IDs.
		local tab=window:createTab({text="Settings",icon="settings",category="Preferences"})
		table.remove(window.definition.pages)
		table.insert(result.pages,tab)
		window.settingsIndex=#result.pages
		tab:createSubTab({text="General",build=function(page) general(window,page) end})
		if not window.hasAppearancePage then window:createAppearancePage(tab,{group="Appearance"}) end
		tab:createSubTab({text="Colors",group="Appearance",build=function(page) palette(window,page) end})
		if not window.backgroundPage then window:createBackgroundPage(tab,{group="Appearance"}) end
		require(script.Parent.Parent.Modules.SurfaceEffects).page(window,tab)
		if not window.hasSpacingPage then window:createSpacingPage(tab,{group="Appearance"}) end
		tab:createSubTab({text="Typography",group="Appearance",build=function(page)
			typographyPage(window,page)
			local preview=page:createSection({text="Type sample",position="Right"})
			preview:createParagraph({text="Choose a text role, then change the family, weight, style or size. Other roles inherit the window font unless they have their own override."})
			preview:createSlider({text="Value",type=Variants.primary(window,"Slider"),id="type.sample",default=67,save=false})
			preview:createButton({text="Use style typography",id="type.reset",callback=function()
				require(script.Parent.Parent.Modules.Appearance).resetFont(window)
			end})
		end})
		require(script.Parent.Parent.Modules.Appearance).motionPage(window,tab)
		require(script.Parent.Parent.Modules.PickerLayout).editor(window,tab)
		require(script.Parent.Parent.Modules.Header).editor(window,tab,result.pages)
		return result
	end
	table.insert(result.pages, {
		name = "Settings", icon = "settings",
		groups = {{items = {"General", "Colors"}}},
		build = function(page, item)
			if item == "General" then general(window, page) else palette(window, page) end
		end,
	})
	return result
end

return Settings
