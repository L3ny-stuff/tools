-- Main example for the full library. All callbacks affect this UI or print to Output.
-- Place this LocalScript in StarterPlayerScripts and Leny.rbxmx in ReplicatedStorage.
-- The bundled Studio model already includes the module. Run one example at a time.
local module = script:FindFirstChild("Leny") or game:GetService("ReplicatedStorage"):WaitForChild("Leny")
local UI = require(module)

-- Start with the classic window and the first design in each family.
-- Settings > Appearance > Layout & style contains the layout presets.
-- Under Header, choose Title position, Divider lines or the Dropdown page style.
-- Effects controls glow and shadows. Color picker > Popup design changes the menu.
-- Browse variants compares 356 numbered designs. Test motion uses independent control IDs.
-- Filter > All types accepts several choices at once. Choose Done to keep them.
-- A focused library sets its own defaults. Use its generated main example when copying rows.
local Window = UI.new({
	sectionDocking = true, -- Enable six-dot handles in this example. New libraries opt in.
	types = {
		Checkbox = 1, Switch = 1, Slider = 1, RangeSlider = 1, Dropdown = 1,
		Button = 1, Input = 1, Progress = 1, Section = 1, Divider = 1, ColorPicker = 1,
		Curve = 1, BarChart = 1, Segments = 1, IconStrip = 1, ItemGrid = 1, BindTable = 1, Keybind = 1,
	},
	settingsTab = true, appearanceSettings = true, -- Add the grouped appearance pages to Settings.
	quickProfiles = true, searchShortcut = true, saveDesign = false, -- Profiles can include the design on export.
	name = "LenyMainExample",
	title = "User Interface",
	folderName = "LenyMainExample",
	-- Inherit Classic size and shadow from Leny. Set sizeX or sizeY to override either axis.
	tabSizeX = 141,
	-- Smooth dragging defaults to 110 ms. Set smoothDragging = false for direct movement.
	-- Turn the floating panel on in Settings when you have room for it.
	showKeybinds = false,
	keysMinimized = false,
	-- Studio selects the color code for copying. A host can supply copyText(code).
	themeKey = "P", -- Cycle presets while the window is visible.
	pageAnimation = "Vertical",
	livePreview = true,
	monogram = "UI", railSubtitle = "Component library",
})

-- 1. Set up the navigation. General has no group. The other pages share headings.
local Tab = Window:createTab({text = "Components", icon = "grid", category = "Library"})
local Page = Tab:createSubTab({text = "General"})
-- Reusable motion and view examples. A window definition needs no new layout.
Tab:createSubTab({text = "Custom views", searchTerms = "renderers keyframes motion playback", build = function(page)
	local Section = page:createSection({text = "Renderers", id = "custom.views"})
	local colors = page:createSection({text = "Color animation", position = "Right", id = "custom.motion"})
	Section:createControl({
		id = "badge.active", text = "Status", default = false, height = 28,
		render = function(context)
			local badge = context.ui:box(context.root, "Badge", 0, 0, context.ui:span(), 28, "Control", 8, "TextButton")
			local label = context.ui:text(badge, "Status", "", 0, 0, context.ui:span(), 28, "Muted", true)
			context:connect(badge.Activated, function()
				context:set(not context.control:getValue())
			end)
			return {
				paint = function(_, active, silent)
					label.Text = active and "Active" or "Paused"
					context.theme:bind(label, {TextColor3 = active and "PrimaryColor" or "Muted"}, silent and 0 or 0.15)
				end,
			}
		end,
	})

	-- Replace one view while keeping the standard button's press and callback logic.
	Section:createButton({
		text = "Send message",
		renderer = {
			button = function(ui, row, options)
				local button = ui:box(row.root, "Send", 0, 0, ui:span(), row.height, "TabOnColor", 6, "TextButton")
				ui:text(button, "Text", options.text, 0, 0, ui:span(), row.height, "PrimaryColor", true)
				return button
			end,
		},
		callback = function() Window:notify({text = "Message received"}) end,
	})
	local tint = colors:createPicker({
		text = "Pulse", id = "demo.pulse", motion = {
			enabled = false, mode = "Oscillation", speed = 0.5,
			keyframes = {Color3.fromHex("87ABFF"), Color3.fromHex("DC9DFF"), Color3.fromHex("72E1C1")},
		},
	})
	colors:createParagraph({text = "Choose Motion to enable playback. Select a keyframe to edit it. Use + or − to change the sequence."})
	colors:createButton({text = "Reset animation", callback = function() tint:resetMotion() end})
end})
-- Two fixed tool cards keep the layout actions available while the four examples move.
Tab:createSubTab({text = "Section layout", searchTerms = "drag rearrange dock float lock reset", build = function(page)
	local layout = page:createSection({text = "Arrange sections", dockable = false})
	local placement = page:createSection({text = "Move a section", position = "Right", dockable = false})
	local playback = page:createSection({text = "Playback", id = "layout.playback"})
	local mix = page:createSection({text = "Mix", id = "layout.mix"})
	local output = page:createSection({text = "Output", id = "layout.output", position = "Right"})
	local timing = page:createSection({text = "Timing", id = "layout.timing", position = "Right"})
	local cards = {Playback = playback, Mix = mix, Output = output, Timing = timing}

	layout:createParagraph({text = "Drag a six-dot handle to reorder or switch columns. Drop outside the page to float. Right-click the handle to return."})
	layout:createButtons({id = "layout.locks", text = "Section positions", buttons = {
		{text = "Lock", callback = function() Window:setSectionsLocked(true) end},
		{text = "Unlock", callback = function() Window:setSectionsLocked(false) end},
		{text = "Reset all", callback = function() Window:resetSectionLayout() end},
	}})
	local target = placement:createDropdown({
		id = "layout.selection", text = "Section", values = {"Playback", "Mix", "Output", "Timing"},
		default = "Playback", save = false,
	})
	local function move(where)
		if Window.sectionsLocked then
			Window:notify({title = "Sections locked", text = "Choose Unlock to move sections."})
			return
		end
		local card = cards[target.value]
		if not card then return end
		if where == "Float" then card:float(.12, .47)
		elseif where == "Return" then card:resetDock()
		else card:dock(where) end
	end
	placement:createButtons({id = "layout.moves", text = "Move to column", buttons = {
		{text = "Left", callback = function() move("Left") end},
		{text = "Right", callback = function() move("Right") end},
	}})
	placement:createButtons({id = "layout.float", text = "Floating section", buttons = {
		{text = "Float", callback = function() move("Float") end},
		{text = "Return", callback = function() move("Return") end},
	}})

	playback:createToggle({id = "layout.loop", text = "Loop", state = true})
	playback:createSlider({id = "layout.speed", text = "Speed", min = 25, max = 200, default = 100, suffix = "%"})
	mix:createSlider({id = "layout.level", text = "Volume", default = 65, suffix = "%"})
	mix:createCheckbox({id = "layout.mute", text = "Mute", state = false})
	output:createDropdown({id = "layout.device", text = "Device", values = {"Speakers", "Headphones"}, default = "Speakers"})
	output:createToggle({id = "layout.stereo", text = "Stereo", state = true})
	timing:createRangeSlider({id = "layout.range", text = "Loop range", min = 0, max = 100, default = {20, 80}, suffix = "%"})
	timing:createCheckbox({id = "layout.snap", text = "Snap to beat", state = true})
end})

local Notes = Tab:createSubTab({text = "Notes", group = "Workspace"})

-- 2. Direct creation. All pages can use these calls without a build callback.
-- Declare controls in display order. The shared window mounts once at the end.
local Section = Page:createSection({text = "Controls", position = "Left"})
local Options = Page:createSection({text = "Actions", position = "Right"})
local Selection = Page:createSection({text = "Selection", position = "Left"})
local Styles = Page:createSection({text = "Slider styles", position = "Right"})

-- The full example exposes the catalog in a separate tab. The first page
-- retains the standard controls and their original profile IDs.
local Variants = Window:createTab({text = "Variants", icon = "apps", indent = true})
local function showVariants()
	Window:selectTab(2)
end
Options:createButton({
	id = "variants.browse", text = "Browse variants", callback = showVariants,
})

Options:createButtons({id = "demo.editors", text = "Interactive examples", buttons = {
	{text = "Section layout", id = "demo.arrange", callback = function() Window:visitSearchResult(1, "Section layout") end},
	{text = "Curve editor", id = "demo.curves", callback = function() Window:visitSearchResult(2, "Curve editor") end},
}})

-- Inset checkbox and switch with add-ons
local Toggle = Section:createCheckbox({
	id = "demo.toggle",
	text = "Checkbox",
	state = true,
	notify = true,
	callback = function(enabled, control)
		print(control.id, enabled)
	end,
})

-- Add-on popups
local Effects = Section:createToggle({
	id = "demo.addons", text = "Toggle with add-ons", state = false,
	tip = "Click the color swatch to edit the tint, or the three dots to adjust intensity.",
})
Effects:createPicker({
	flag = "demo.tint", text = "Tint", inline = true,
	default = Color3.fromRGB(134, 172, 255),
	callback = function(color) print("Tint", color:ToHex()) end,
})
Effects:createSlider({
	id = "intensity", text = "Intensity", style = "Stacked", default = 45, suffix = "%",
	callback = function(value) print("Effect intensity", value) end,
})
Effects:createDropdown({
	id = "choice", text = "Dropdown", values = {"Option 1", "Option 2", "Option 3"},
	default = "Option 1", callback = function(value) print("Dropdown", value) end,
})

-- The same value is accessible before, during and after opening the popup.
local Intensity = Effects:getAddon("intensity")
Effects:createButtons({
	id = "levels", text = "Intensity presets",
	buttons = {
		{text = "Low", callback = function() Intensity:set(20) end},
		{text = "Medium", callback = function() Intensity:set(50) end},
		{text = "High", callback = function() Intensity:set(85) end},
	},
})

-- Editable sliders
local Slider = Section:createSlider({
	id = "demo.slider", text = "Stacked", -- Type 1 uses a circular handle and an editable value chip.
	min = 0, max = 100, default = 57, suffix = "%",
	callback = function(value, control)
		print(control.text, value)
	end,
})

-- Two-handle ranges
local Range = Section:createRangeSlider({
	id = "demo.range", text = "Range slider",
	min = 0, max = 100, default = {15, 85}, suffix = "%",
	callback = function(pair)
		print("Minimum", pair[1], "Maximum", pair[2])
	end,
})

-- Single-selection dropdowns
local Choice = Selection:createDropdown({
	id = "demo.dropdown", text = "Dropdown",
	values = {"Option 1", "Option 2", "Option 3"}, default = "Option 1",
	callback = function(value) print("Dropdown", value) end,
})

-- Paged multi-select
local Selections = Selection:createDropdown({
	id = "demo.multi", text = "Multi-select",
	multi = true, paged = true, default = {"First"},
	pages = {
		{text = "Page 1", values = {"First", "Second"}},
		{text = "Page 2", values = {"Third", "Fourth", "Fifth", "Sixth"}},
	},
	callback = function(values)
		print("Multi-select", table.concat(values, ", "))
	end,
})

-- Grouped choices stay open while you select multiple chips.
local Layers = Selection:createDropdown({
	id = "demo.layers", text = "Layers", chips = true, multi = true,
	default = {"Sky", "Props"},
	pages = {
		{text = "Scene", values = {"Sky", "Ground", "Props", "Water", "Foliage", "Terrain"}},
		{text = "Details", values = {"People", "Lighting", "Effects", "Atmosphere", "Shadows", "Reflections"}},
	},
	callback = function(values) print("Layers", table.concat(values, ", ")) end,
})
Selection:createDisclosure({
	id = "demo.view", text = "View options",
	rows = {
		{kind = "Dropdown", flag = "demo.angle", text = "Angle", values = {"Front", "Side", "Top"}, default = "Front"},
		{kind = "Slider", flag = "demo.tilt", text = "Tilt", style = "Classic", min = -45, max = 45, default = 10, suffix = "°"},
	},
})

-- Click Motion beside Highlight to edit playback, speed and keyframes.
Selection:createPicker({
	id = "demo.highlight", text = "Highlight", motion = true, default = Color3.fromRGB(131, 215, 201),
	callback = function(color) print("Highlight", color:ToHex()) end,
})

-- Buttons
local Test = Selection:createButton({
	text = "Test button",
	notify = "Button pressed.",
	callback = function()
		print("Test button pressed")
	end,
})

-- Confirm important actions
local Lock = Options:createToggle({
	id = "preferences.locked", text = "Confirm changes", state = false,
	important = true, confirmTitle = "Change lock?",
	confirmText = "Change the lock setting for this profile?",
	confirmLabel = "Change",
	callback = function(enabled) print("Locked", enabled) end,
})

-- Register the binding once. Settings owns the editable shortcut row.
Window:bindKey({
	id = "shortcuts.sidebar", text = "Sidebar", default = "K", mode = "Press",
	callback = function(active, binding)
		if active == nil then active = not Window.collapsed end
		Window:setSidebarCollapsed(active)
		print(binding.key, binding.mode, active)
	end,
})
-- Shortcuts navigate to the actual settings pages. They own no copies of the values.
Options:createButtonColumn({id="demo.shortcuts",buttons={
	{text="Layout & style",id="demo.appearance",callback=function() Window:openSettings("Layout & style") end},
	{text="Glow & shadow",id="demo.effects",callback=function() Window:openSettings("Effects") end},
	{text="Edit header",id="demo.header",callback=function() Window:openSettings("Header") end},
	{text="Keyboard shortcuts",id="demo.keys",callback=function() Window:openSettings("General") end},
}})

-- Both arrangements use the same value API. Classic preserves the square handle.
Styles:createSlider({id = "demo.inline", text = "Inline", style = "Inline", default = 70, suffix = "%"})
Styles:createSlider({id = "demo.classic", text = "Classic", style = "Classic", default = 35, suffix = "%"})

-- Button rows also work as toggle add-ons. Each action is a regular button.
local Quick = Styles:createButtons({
	id = "demo.actions", text = "Slider presets",
	buttons = {
		{id = "demo.low", text = "20%", callback = function() Slider:set(20) end},
		{id = "demo.mid", text = "60%", callback = function() Slider:set(60) end},
		{id = "demo.high", text = "90%", callback = function() Slider:set(90) end},
	},
})

-- Repeating createButtons starts a new row, with its own button count and IDs.
local ToggleActions = Styles:createButtons({
	id = "demo.toggles", text = "Toggle actions",
	buttons = {
		{id = "demo.enable", text = "Enable all", callback = function() Toggle:set(true) Effects:set(true) end},
		{id = "demo.disable", text = "Disable all", callback = function() Toggle:set(false) Effects:set(false) end},
	},
})

-- 3. Keep read-only descriptions and editable notes together.
local Writing = Notes:createSection({text = "Notebook"})
-- Single-line labels
local Status = Writing:createLabel({text = "Status"})
Status:set("Notebook ready")

-- Paragraphs
local Help = Writing:createParagraph({
	text = "Write a project note below. Save a profile to reopen it later with the same settings.",
})

-- Dividers
Writing:createDivider()

-- Multiline text areas
local Note = Writing:createTextArea({
	id = "notes.draft", text = "Project notes", height = 125,
	maxLength = 1000, placeholder = "Write a note…",
	callback = function(value)
		print("Note characters", utf8.len(value))
	end,
})
Writing:createButton({
	text = "Clear notes", important = true, confirmText = "Clear this draft?",
	callback = function() Note:set("") end,
})

local Find = Notes:createSection({text = "Search examples", position = "Right"})
-- Built-in search
Find:createToggle({id = "search.labels", text = "Show labels", state = true})
Find:createToggle({id = "search.captions", text = "Captions", state = false})

-- 4. Compare the numbered controls. Each sample has its own profile key.
-- The browser is part of this full example. Ordinary interfaces only need their chosen controls.
do
	local window, tab = Window, Variants
	local function page(name,group) return tab:createSubTab({text=name,group=group}) end
	local function card(p,text,side,kind)
		return p:createSection({text=text,position=side,type=kind or 1})
	end
	local function caption(f,n) return string.format("%02d    %s",n,UI.types[f][n]) end
	local choices={"Studio","Daylight","Twilight","Night"}
	local palette={"AFE0FF","B7A1FF","FFA579","85DEB4","FF8FAB","FBD371"}
	local function notice(text) window:notify({title="Button pressed", text=text,duration=1.5}) end

	local first=page("Overview","Explore")
	local preview=card(first,"Type 1 controls")
	preview:createCheckbox({text="Checkbox",id="variants.check",state=true})
	preview:createSwitch({text="Switch",id="variants.switch",state=true})
	preview:createSlider({text="Level",id="variants.level",default=64,suffix="%"})
	preview:createRangeSlider({text="Range",id="variants.range",default={20,75}})
	preview:createDropdown({text="Dropdown",id="variants.menu",list=choices,default="Studio"})
	preview:createPicker({text="Color picker",id="variants.color",default=Color3.fromHex(palette[1])})
	preview:createInput({text="Input",id="variants.text",placeholder="Type here"})
	preview:createDivider({id="variants.divider"})
	local meter=preview:createProgress({text="Progress",id="variants.meter",default=64})
	preview:createButton({text="Replay progress",id="variants.run",callback=function()
		meter:set(0,true)
		meter:set(100)
	end})
	local compare=card(first,"Find a design","Right")
	compare:createParagraph({text="Choose a family in the page list. Each number is the type to use in your code."})
	local function openPage(name)
		for _,entry in ipairs(window.tabRows) do
			if entry.name==name and entry.select then entry.select() return end
		end
	end
	for _,name in ipairs({"Checkboxes","Dropdowns","Color pickers","Picker popups","Tab indicators","Sections","Animations"}) do
		compare:createButton({text=name,callback=function() openPage(name) end})
	end
	compare:createButton({text="Back to components",callback=function() window:selectTab(1) end})

	-- Draw the samples with the same renderer used by the active page.
	local marks=page("Tab indicators","Explore")
	local lines=card(marks,"Line styles")
	local dots=card(marks,"Dots and shapes","Right")
	local function applyIndicator(id)
		local placement=window.header.subtabs=="Dock" and "Page header" or window.header.subtabs
		window:setHeader({subtabs=placement,subtabType=id})
	end
	for id=14,24 do
		local section=(id==15 or id==16 or id==18 or id==21 or id==24) and dots or lines
		local example=section:createButton({id="gallery.mark."..id,text=UI.subtabStyles[id],
			callback=function() applyIndicator(id) end})
		window:drawSubtabMark(example.root,id,"Center")
	end
	for id=25,26 do
		lines:createButton({text=UI.subtabStyles[id],callback=function() applyIndicator(id) end})
	end
	lines:createButton({text="Full underline",callback=function() applyIndicator(3) end})
	dots:createButton({id="gallery.leadingDot",text="Leading dot",callback=function() applyIndicator(9) end})
	dots:createButtons({text="Indicator alignment",buttons={
		{text="Left",callback=function() window:setHeader({markAlign="Left"}) end},
		{text="Center",callback=function() window:setHeader({markAlign="Center"}) end},
		{text="Right",callback=function() window:setHeader({markAlign="Right"}) end},
	}})
	if window.settingsTab and window.appearanceSettings then
		dots:createButton({text="Subtab settings",id="gallery.subtabSettings",callback=function() window:openSettings("Header") end})
	end
	dots:createParagraph({text="Alignment moves compact marks under the text. The leading dot has its own gap before the label or icon."})

	-- Full catalogs have consecutive IDs. For selected builds use pairs(UI.types[family])
	-- and read UI.defaultTypes[family] before offering an override.
	local motionFamilies = {}
	local function split(f,title,group,build)
		-- Reuse the real controls on each motion page. Decorative rows have no activation effect.
		if f ~= "Divider" then
			table.insert(motionFamilies, {key = f, title = title, create = build})
		end
		local p=page(title,group)
		local count=#UI.types[f]
		for side=1,2 do
			local start=1+(side-1)*count/2
			local last=start+count/2-1
			local c=card(p,string.format("Types %02d – %02d",start,last),side==2 and "Right" or "Left")
			for i=start,last do
				build(c,{text=caption(f,i),type=i,id="gallery."..f.."."..i},i)
			end
		end
	end
	split("Checkbox","Checkboxes","Controls",function(c,o,i) o.state=true c:createCheckbox(o) end)
	split("Switch","Switches","Controls",function(c,o,i) o.state=i%2==1 c:createSwitch(o) end)
	split("Slider","Sliders","Controls",function(c,o,i) o.default=20+(i*7)%70 o.suffix="%" c:createSlider(o) end)
	split("RangeSlider","Ranges","Controls",function(c,o,i) o.default={i*2,70+i} c:createRangeSlider(o) end)
	split("Keybind","Keybinds","Controls",function(c,o)
		-- Recycled motion pages only rebuild the row. The shortcut stays registered.
		o.binding=window.Flags[o.id]
		c:createKeybind(o)
	end)
	local panels=page("Panel tabs","Explore")
	for id=31,34 do
		local panel=panels:createSection({text=UI.types.Section[id],type=id,position=id%2==0 and "Right" or "Left",tabs={"Color","Motion"}})
		panel:tab("Color"):createPicker({text="Accent",id="gallery.strip.color."..id,popupType=id%2==1 and 12 or 13,motion=true})
		panel:tab("Motion"):createSlider({text="Speed",id="gallery.strip.speed."..id,default=40})
	end
	split("Dropdown","Dropdowns","Controls",function(c,o,i)
		o.list=choices
		o.search=i%2==0
		o.multi=i==2 or i==5 or i==8
		o.default=o.multi and {"Studio","Twilight"} or "Studio"
		c:createDropdown(o)
	end)
	split("ColorPicker","Color pickers","Controls",function(c,o,i)
		o.default=Color3.fromHex(palette[(i-1)%#palette+1])
		c:createPicker(o)
	end)
	local popups=page("Picker popups","Controls")
	local left=card(popups,"Popup menus")
	local right=card(popups,"More menus","Right")
	for id,name in ipairs(UI.pickerPopupTypes) do
		local group=id<=6 and left or right
		group:createPicker({text=string.format("%02d   %s",id,name),id="gallery.popup."..id,
			popupType=id,motion=id>=12,type=1,default=Color3.fromHex("8BADFF")})
	end
	right:createParagraph({text="Every swatch here opens a different menu. Apply saves the color. Click outside to discard the draft."})
	split("Button","Buttons","Controls",function(c,o)
		o.callback=function() notice(o.text) end
		c:createButton(o)
	end)
	split("Input","Inputs","Controls",function(c,o) o.placeholder="Type here" c:createInput(o) end)
	split("Progress","Progress","Details",function(c,o,i)
		c:createLabel({text=o.text})
		o.default=20+(5*i)%75
		-- Only the editable slider stores a value. Restoring it also updates the meter.
		local progress=c:createProgress(o)
		c:createSlider({text="Value",id=o.id..".edit",type=1,animation=o.animation,default=o.default,callback=function(value) progress:set(value) end})
	end)
	split("Divider","Dividers","Details",function(c,o) c:createLabel({text=o.text}) c:createDivider(o) end)
	local headers=page("Sections","Details")
	for i=1,#UI.types.Section do
		local c=card(headers,i==6 and UI.types.Section[i] or caption("Section",i),i>#UI.types.Section/2 and "Right" or "Left",i)
		c:createSwitch({text="Enabled",type=1,state=i%2==0})
	end
	-- Zero disables this control's effect. Positive numbers override the design's motion.
	local effects=page("Animations","Details")
	for i=0,6 do
		local c=card(effects,string.format("%02d    %s",i,UI.animations[i]),i>3 and "Right" or "Left",3)
		local check=c:createCheckbox({text="Motion test",type=1,animation=i,state=true})
		local level=c:createProgress({text="Level",type=1,animation=i,default=75})
		c:createButton({text="Replay",type=9,animation=i,callback=function()
			check:set(false,true) check:set(true)
			level:set(10,true) level:set(75)
		end})
	end
	-- Build the larger comparisons on the first visit to their page.
	local function addComparison(family,title,make)
		table.insert(motionFamilies,{key=family,title=title,create=make})
		tab:createSubTab({text=title,group="Interactive designs",build=function(target)
			for i,design in ipairs(UI.types[family]) do
				local group=target:createSection({text=i.."   "..design,position=i<=math.ceil(#UI.types[family]/2) and "Left" or "Right"})
				make(group,{id="gallery."..family.."."..i,text=title,type=i})
			end
		end})
	end
	addComparison("Segments","Segment selectors",function(card,spec)
		spec.items={"Near","Mid","Far"}
		return card:createSegments(spec)
	end)
	addComparison("IconStrip","Icon strips",function(card,spec)
		spec.items={"grid","eye","sun","camera"}
		return card:createIconStrip(spec)
	end)
	addComparison("Curve","Curve editors",function(card,spec)
		return card:createCurve(spec)
	end)
	addComparison("ItemGrid","Item grids",function(card,spec)
		spec.items={{id="Mint",group="Cool",color=Color3.fromHex("69D8B8")},{id="Ice",group="Cool",color=Color3.fromHex("80AFFF")},{id="Rose",group="Warm",color=Color3.fromHex("F18FA3")},{id="Honey",group="Warm",color=Color3.fromHex("F6C887")},"Slate","Pearl","Ocean"}
		return card:createItemGrid(spec)
	end)
	addComparison("BarChart","Bar charts",function(card,spec)
		spec.items={{id="A",value=31},{id="B",value=62},{id="C",value=40},{id="D",value=85}}
		return card:createBarChart(spec)
	end)
	addComparison("BindTable","Shortcut tables",function(card,spec)
		return card:createBindTable(spec)
	end)

	-- The two most recent motion pages stay mounted. Stable IDs restore earlier edits on demand.
	for number = 0, 6 do
		local name = number .. "   " .. UI.animations[number]
		tab:createSubTab({text = name, group = "Test motion", recycleMotion = true, build = function(target)
			for ordinal, family in ipairs(motionFamilies) do
				local side = ordinal % 2 == 1 and "Left" or "Right"
				local prefix = "motion." .. number .. "." .. family.key .. "."
				local group = target:createSection({id = prefix .. "card", text = family.title, position = side})
				for id in ipairs(UI.types[family.key]) do
					local options = {text = caption(family.key, id), id = prefix .. id, type = id, animation = number}
					family.create(group, options, id)
				end
				-- Sliders track direct drags immediately. Replay uses their animated setters.
				local key = family.key
				if key == "Checkbox" or key == "Switch" or key == "Slider" or key == "RangeSlider" or key == "Progress" or table.find({"Segments","IconStrip","ItemGrid","Curve","BarChart"},key) then
					group:createButton({text = "Replay all", id = prefix .. "replay", animation = 0, callback = function()
						for id in ipairs(UI.types[key]) do
							local row = window.Flags[prefix .. id]
							if key == "Checkbox" then
								row:set(false, true)
								row:set(true)
							elseif key == "Switch" then
								row:set(not row.value)
							elseif key == "RangeSlider" then
								row:set(row.value[1] < 25 and {30, 70} or {5, 95})
							elseif key=="Curve" then
								row:set(row.value[1] > .5 and {.1,.18,.24,.47,.67,1} or {1,.7,.48,.15,.02,.08})
							elseif key=="Segments" or key=="IconStrip" or key=="ItemGrid" then
								row:set(row.items[1].id == row.value and row.items[2].id or row.items[1].id)
							elseif key=="BarChart" then
								row:setValues(row.items[1].value > 50 and {31,62,40,85} or {83,28,65,32})
							elseif key == "Progress" then
								local slider = window.Flags[prefix .. id .. ".edit"]
								slider:set(slider.value > 50 and 15 or 85)
							else
								row:set(row.value > 50 and 15 or 85)
							end
						end
					end})
				end
			end
		end})
	end

end

-- Optional deferred creation. These pages use build = function(page) and create
-- their controls on the first visit. General above uses direct declarations.
-- Keep startup shortcuts and profile operations outside these callbacks.
local Tools = Variants
local function createCard(page,title,right)
	return page:createSection({text=title,position=right and "Right" or "Left"})
end

Tools:createSubTab({text="Curve editor",group="Interactive",icon="camera",build=function(page)
	local editor=page:createSection({text="Response",dockable=true})
	local details=page:createSection({text="Sampling",position="Right",dockable=true})
	local graph=details:createGraph({text="Point editor",id="lab.points",points={{x=0,y=.12,style="Sine"},{x=.42,y=.85,style="Quad"},{x=1,y=.35}}})
	local focus=details:createIconStrip({text="View",id="lab.view",items={
		{id="grid",text="All"},{id="camera",text="Camera"},{id="video",text="Video"},
		{id="eye",text="Display"},{id="cube",text="Model"},{id="sun",text="Lighting"},
	}})
	-- Plot the edited graph or extend the rolling history one sample at a time.
	local function series()
		local input,output={},{}
		for i=0,8 do
			input[i+1]=i/8
			output[i+1]=graph:sample(i/8)
		end
		return {{name="Input",values=input},{name="Output",values=output}}
	end
	local history=editor:createLineChart({text="Signal history",id="lab.history",limit=24,series=series()})
	local sampleIndex=0
	editor:createButtons({text="History controls",id="lab.chartActions",buttons={
		{text="Plot curve",callback=function()
			history:setSeries(series())
			sampleIndex=0
		end},
		{text="Add sample",callback=function()
			local x=sampleIndex/8
			history:append({x,graph:sample(x)})
			sampleIndex=(sampleIndex+1)%9
		end},
	}})
	local curve=editor:createCurve({text="Response curve",id="lab.curve",min=-2,max=20,step=.1,suffix="°",
		labels={"0","500 ms","1 s","1.5 s"},default={20,14,10,2,-1,1.6}})
	editor:createSegments({text="Preset",id="lab.preset",items={"Smooth","Linear","Fast"},save=false,
		callback=function(v)
			local values={Smooth={20,14,10,2,-1,1.6},Linear={20,16,12,8,4,0},Fast={20,8,3,1,0,0}}
			curve:set(values[v])
		end})
	details:createButton({text="Sample midpoint",callback=function()
		Window:notify({title=focus.value,text=string.format("Midpoint   %.2f°",curve:sample(.5))})
	end})
	details:createParagraph({text="Drag a point or edit X and Y. Choose Plot curve to refresh the chart, then drag its cursor to inspect both lines."})
end})

Tools:createSubTab({text="Inventory",group="Interactive",icon="brush",build=function(page)
	local shelf=createCard(page,"Materials")
	local display=createCard(page,"Preview",true)
	local swatch=display:createPicker({text="Swatch",id="lab.swatch",save=false})
	local label=display:createLabel({text="Glacier"})
	local finishes,tones={},{}
	for i,entry in ipairs({{"Glacier","98E9FF"},{"Amethyst","B49AFF"},{"Mint","51D7AC"},{"Ocean","468EF3"},
		{"Iris","796EE0"},{"Slate","8698AF"},{"Copper","E68E5D"},{"Rose","FF78AF"},{"Gold","F9D789"},
		{"Clay","D98971"},{"Coral","FF705C"},{"Honey","F9C562"}}) do
		local tint=Color3.fromHex(entry[2])
		tones[entry[1]]=tint
		table.insert(finishes,{id=entry[1],color=tint,group=i<=6 and "Cool" or "Warm"})
	end
	local function show(id)
		swatch:set(tones[id],0,true)
		label:set(id.."   #"..tones[id]:ToHex())
	end
	local grid=shelf:createItemGrid({text="Finish",id="lab.finish",items=finishes,callback=show})
	show(grid.value)
	display:createButton({text="Reset selection",callback=function() grid:set("Glacier") grid:filter("") end})
end})

Tools:createSubTab({text="Leaderboard",group="Interactive",icon="cup",build=function(page)
	local bars={}
	for i=1,12 do bars[i]={id="Round "..i,value=15+(i*23)%100} end
	local chart=createCard(page,"Performance",true):createBarChart({text="Score",id="lab.round",items=bars})
	local function display(id)
		if id=="" then return end
		local values={}
		for i=1,12 do values[i]=15+(i*string.byte(id))%100 end
		chart:setValues(values)
	end
	local scores=createCard(page,"Players"):createDataTable({text="Scores",id="lab.player",default="Nova",
		columns={"Player","Score","Ping"},values={{"Nova","1750","34"},{"Rin","1700","28"},{"Ivy","1610","26"},
		{"Ash","1530","49"},{"Kit","1450","31"},{"Kai","1320","41"}},rows=6,callback=display})
	display(scores.value)
end})

Tools:createSubTab({text="Shortcuts",group="Interactive",icon="keys",build=function(page)
	local bindings=createCard(page,"Bindings")
	bindings:createBindTable({text="Find a shortcut",id="lab.binds"})
	local quick=createCard(page,"Quick access",true)
	quick:createButton({text="Configurations",callback=function() Window:openProfiles() end})
	quick:createParagraph({text="Select a key to rebind it. Escape cancels. Press Delete to clear the key. Use the search field to filter the list."})
	quick:createButton({text="Show or hide status",callback=function() if Window.statusPanel then Window.statusPanel:setVisible(not Window.panelVisible) else Window:createStatusPanel({text="Activity",items={"Preview ready","Profiles available"}}) end end})
	quick:createButton({text="Show or hide watermark",callback=function() Window:setWatermark(not Window.watermark) end})
end})

-- 5. Add profile management and mount once, after all controls exist.
local Profiles = Window:createProfiles({text = "Profiles"})
Window:mount()

-- Use these in your own button callbacks after mounting.
-- Profiles:save("Evening")              -- create once
-- Profiles:save("Evening", true)        -- overwrite an existing profile
-- Profiles:load("Evening")
-- Profiles:setAutoload("Evening")
-- Profiles:clearAutoload()
-- local json = Profiles:export("Evening")
-- Profiles:import(json)                 -- requires an unused profile name
