local Effects = require(script.Parent.Parent.Modules.Effects)
local Variants = require(script.Parent.Parent.Modules.Variants)
local Skins = require(script.Parent.Parent.Views.Skins)
local Notification = require(script.Parent.Notification)
local Confirmation = require(script.Parent.Confirmation)
local Buttons = require(script.Parent.Buttons)
local Validate = require(script.Parent.Parent.Modules.Validate)
local Appearance=require(script.Parent.Parent.Modules.Appearance)
local Spacing=require(script.Parent.Parent.Modules.Spacing)
local PageFilter=require(script.Parent.Parent.Modules.PageFilter)
local Section = {}
Section.__index = Section
local rowPadding = 6

function Section.create(window, parent, options)
	local UI = window.UI
	local saved=window.designElements["section/"..(options.id or options.flag or options.text)]
	local n = saved and saved.family=="Section" and saved.type or Variants.get(window,options,"Section")
	local animation=saved and saved.family=="Section" and saved.animation or options.animation
	local width = options.width or 238
	local padding = window.design.SectionPadding
	if n==15 then padding=math.max(12,padding) end
	local tabs = options.tabs
	if tabs then
		Validate.expect(type(tabs) == "table" and #tabs >= 2 and #tabs <= 4, options.text, "provide two to four section tabs")
		local seen = {}
		local sectionId = options.id or options.flag
		Validate.expect(type(sectionId) == "string" and #sectionId <= 512 and not window.viewState.live.sectionTabs[sectionId], options.text, "invalid or duplicate tabbed section ID")
		for _, name in ipairs(tabs) do
			Validate.text(name, options.text)
			Validate.expect(#name <= 512, options.text, "section tab name exceeds 512 bytes")
			Validate.expect(not seen[name], options.text, "duplicate section tab " .. name)
			seen[name] = true
		end
	end
	local Root = UI:box(parent, options.text, 0, 0, width, 40, "Section", 12)
	local Title = UI:caption(Root, "Title", options.text, padding, 7, UI:span(2 * padding), 20, "PrimaryTextColor", nil, nil, "Section titles")
	local section = setmetatable({
		type = n, animation = animation,
		window = window, root = Root, title = Title, width = width - 2 * padding, padding = padding,
		text = options.text, rows = {}, id = options.id or options.flag, depth = 1,
	}, Section)
	-- Retain the title, rows and their event handlers when restyling. Only
	-- the edge treatment and header decorations belong to the selected mode.
	local spacing=Spacing.read(options.spacing,true,true)
	local decorations={}
	local ordinal=options.ordinal or 1
	local first=true
	function section:paintStyle()
		local number=options.type or Appearance.section(window) or n
		local localStyle=table.clone(spacing)
		for k,v in pairs(window.sectionSpacing[self.id] or {}) do localStyle[k]=v end
		self.localStyle=localStyle
		local prev=padding
		padding=localStyle.SectionPadding or window.design.SectionPadding
		if number==15 then padding=math.max(padding,12) end
		self.padding=padding
		self.layoutHeight=nil
		local radius=window.design.SectionRadius or window.design.CornerRadius or 12
		Skins.radius(Root,radius)
		local placement=window.headingPlacement
		local onyx=(placement=="Above" or (placement=="Auto" and Appearance.externalTitles[window.styleMode]==true)) and (not number or number==1) and not tabs
		local frost=(placement=="Auto" and window.styleMode=="Frost") or onyx
		if not first and prev==padding and self.displayType==number and frost==self.frost and onyx==self.onyx and self.paintRadius==radius then
			if number==11 then Skins.radius(Root,1) end
			if frost and Root:FindFirstChild("Card") then Skins.radius(Root.Card,window.design.SectionRadius or 10) end
			return
		end
		first=false
		self.displayType,self.frost,self.paintRadius,self.onyx=number,frost,radius,onyx
		Title.Text=frost and string.upper(options.text) or options.text
		-- Deferred Destroying callbacks can run after another style change in
		-- this frame. Release the old card's effect target synchronously.
		for _,object in ipairs(decorations) do
			window.Theme:unbind(object)
			object:Destroy()
		end
		table.clear(decorations)
		local clip=Title.Parent
		clip.Position,clip.Size=UDim2.fromOffset(padding,7),UDim2.new(1,-2*padding-(self.grip and 22 or 0),0,20)
		Title.TextXAlignment=Enum.TextXAlignment.Left
		window.Theme:bind(Title,{TextColor3="PrimaryTextColor"})
		window.Theme:bind(Root,{BackgroundColor3="Section",BackgroundTransparency="SectionTransparency"})
		local old={}
		for _,object in ipairs(Root:GetChildren()) do old[object]=true end
		if frost and not tabs then
			window.Theme:bind(Title,{TextColor3="Muted"})
			window.Theme:unbind(Root,"BackgroundTransparency")
			Root.BackgroundTransparency=1
			local start=onyx and 25 or 31
			if onyx then clip.Position=UDim2.fromOffset(padding,3) end
			local surface=UI:box(Root,"Card",0,start,UI:span(),0,"Section",radius)
			surface.Size=UDim2.new(1,0,1,-start)
			if onyx then UI:outline(surface,"Line") end
			surface.ZIndex=0
			window.Theme:bind(surface,{BackgroundTransparency="SectionTransparency"})
		elseif number~=9 and number~=11 and number~=16 then
			UI:outline(Root)

		end
		if number and number>=31 and tabs then
			-- The persistent strip owns the top edge, including while docked.
		elseif number and number>20 then
			require(script.Parent.Parent.Views.Finishes).apply(UI,Root,"Section",number)
		else
			Skins.section(UI,Root,Title,padding,number,ordinal,tabs)
		end
		for _,object in ipairs(Root:GetChildren()) do if not old[object] then table.insert(decorations,object) end end
		local card=frost and not tabs and Root:FindFirstChild("Card")
		local blur=number~=9 and number~=11 and number~=16 and 3 or nil
		UI.surfaces:attach(Root,"sections",blur,not card)
		if card then UI.surfaces:attach(card,"sections") end
	end
	section:paintStyle()
	window.designSections[section]=true
	if not tabs then return section end
	Title.Parent.Visible = false
	if n and n>=31 then
		section.tabStrip=window:createTabStrip(Root,{tabs=tabs,type=n-30,x=5,y=5,width=UI:span(10),
			animation=animation,callback=function(name) section:selectTab(name) end})
		section.tabViews=section.tabStrip.views
	else
	section.tabViews = {}
	for i, name in ipairs(tabs) do
		local button = UI:box(Root, name, 0, 0, 0, 30, "Control", 7, "TextButton",false)
		button.Position = UDim2.new((i-1)/#tabs, 4, 0, 5)
		button.Size = UDim2.new(1/#tabs, -8, 0, 28)
		local label = UI:text(button, "Name", name, 4, -1, UI:span(8), 30, "Muted", true, nil, nil, "Tabs", true)
		local line = UI:box(button, "Marker", 0, 25, 18, 2, "PrimaryColor", 1)
		line.Position = UDim2.new(0.5, -9, 0, 25)
		section.tabViews[name] = {button = button, label = label, line = line}
		button.Activated:Connect(function() section:selectTab(name) end)
	end
	end
	local initial = tabs[1]
	section:selectTab(initial, true)
	if options.save ~= false then
		require(script.Parent.Parent.Modules.ViewState).bind(window, "sectionTabs", section.id, Root,
			function() return section.selectedTab end,
			function(value)
				section:selectTab(section.tabViews[value] and value or initial, true)
			end)
	end
	return section
end

function Section:selectTab(name, quiet)
	assert(self.tabViews and self.tabViews[name], "Unknown section tab " .. tostring(name))
	if not quiet and self.selectedTab ~= name then self.window.SaveManager:changed() end
	self.selectedTab, self.layoutHeight = name, nil
	if self.tabStrip then self.tabStrip:select(name,true) else
	for key, view in pairs(self.tabViews) do
		local selected = key == name
		view.line.Visible = selected
		self.window.UI.surfaces:attach(view.button,"subtabs",nil,selected)
		self.window.Theme:bind(view.label, {TextColor3 = selected and "PrimaryTextColor" or "Muted"}, 0.12)
		self.window.Theme:bind(view.button, {BackgroundColor3 = selected and "TabOnColor" or "Control"}, 0.12)
	end
	end
	if not quiet and self.window.active and not self.window.pageBuild then
		require(script.Parent.Popup).close(self.window)
		self.window:layout()
	end
end

-- A scoped section shares registration and layout with the parent. A row
-- keeps its handle, flag and value while its tab or parent is hidden.
function Section:tab(name)
	assert(self.tabViews and self.tabViews[name], "Unknown section tab " .. tostring(name))
	return setmetatable({host = self, tabName = name, id = self.id .. "/" .. name}, {__index = self})
end

function Section:branch(toggle)
	assert(type(toggle) == "table" and toggle.kind == "Toggle" and toggle.owner == (self.host or self) and toggle.tab == self.tabName, "Expected a toggle from this section and tab")
	assert(self.title and self.depth == 1, "Branches require a page section")
	if toggle.branchScope then return toggle.branchScope end
	toggle.hasBranch = true
	toggle.view:branch()
	toggle.branchScope = setmetatable({host = self.host or self, parentToggle = toggle, id = toggle.id .. "/branch"}, {__index = self})
	return toggle.branchScope
end

function Section:row(options, height, kind)
	local window = self.window
	Validate.options(options,kind,true)
	local id = options.id or options.flag or self.id .. "/" .. options.text
	Validate.expect(#id<=512,kind,"ID exceeds 512 bytes. Set a shorter flag.")
	Validate.expect(not window.Flags[id],kind .. " in " .. self.id,"duplicate id '"..id.."'. Supply a unique id or flag.")
	local pad = self.padding or 12
	local defaultPadding=options.padding and Spacing.padding(options.padding,true) or nil
	local Row = window.UI:box(self.root, options.text, pad, 0, window.UI:span(2 * pad), height)
	local handle = {defaultPadding=defaultPadding,setPadding=Spacing.setRow,animation=Effects.resolve(window, options, options.type), root = Row, id = id, kind = kind, text = options.text, height = height}
	if kind == "Toggle" or kind == "Action" then
		function handle:setImportant(enabled)
			self.important = enabled == true
		end
		handle:setImportant(options.important)
		function handle:request(target, callback)
			return Confirmation.request(window, self, options, target, callback)
		end
	end
	handle.owner, handle.tab, handle.parentToggle = self.host or self, self.tabName, self.parentToggle
	if handle.parentToggle then
		handle.indent = (handle.parentToggle.indent or 0) + 18
		handle.guide = window.UI:box(Row, "Branch", -13, -1, 1, height+2, "Divider")
		window.UI:box(Row, "Joint", -13, 10, 8, 1, "Divider")
	end
	handle.notification = options.notify or options.notification
	function handle:setNotification(setting) self.notification = setting end
	handle.save = options.save ~= false and kind ~= "Action"
	handle.themeKey, handle.themeSetting = options.key, options.themeSetting
	function handle:commit(value, silent)
		if self.initial == nil then self.initial = value end
		self.value = value
		if self.addon then window.popupValues[self.id] = value end
		if not silent and options.callback then
			local payload=kind=="Curve" and table.clone(value) or value
			Validate.call(kind .. " ["..id.."]",options.callback,payload,self)
		end
		if not silent then Notification.control(window, self) end
		if self.save and window.SaveManager.autoSave then window.SaveManager:changed() end
	end
	-- Only titled page sections own dividers. Button rows contain a second
	-- section for horizontal layout and must never draw a rule per button.
	if self.title ~= nil then
		handle.rule = window.UI:box(self.root, "Separator", pad, 0, window.UI:span(2 * pad), 1, "Divider")
		handle.rule.BackgroundTransparency = 0.26
		handle.rule.Visible = false
		if options.tip then require(script.Parent.Hint).attach(window, handle, options.tip) end
	end
	window.Flags[id] = handle
	table.insert(self.rows, handle)
	if window.pageBuild then
		-- Button children and add-ons also register here. Only undo our own ID.
		local popup, alpha = window.popupValues[id], window.colorTransparency[id]
		local page, mode = window.dropdownPages[id], window.dropdownModes[id]
		table.insert(window.pageBuild.undo, function()
			if window.Flags[id] == handle then window.Flags[id] = nil end
			window.popupValues[id], window.colorTransparency[id] = popup, alpha
			window.dropdownPages[id], window.dropdownModes[id] = page, mode
			table.remove(self.rows)
			handle.owner.layoutHeight = nil
			if handle.rule then handle.rule:Destroy() end
			Row:Destroy()
		end)
	end
	handle.owner.layoutHeight = nil
	return handle
end

-- A track below its label already has five pixels of handle clearance.
-- Match the gap to a page divider in both kinds of popup.
function Section:placePopupRow(row, y)
	local left,right,top,bottom=Spacing.edges(self.window,row,self.width)
	local width=self.width-left-right
	if row.fit then row:fit(width) end
	y += (row.topPadding or 0)+top
	row.root.Position = UDim2.fromOffset(12+left, y)
	row.root.Size = UDim2.new(1,-24-left-right,0,row.height)
	local lowerTrack = row.style == "Stacked" or row.style == "Classic"
	return y + row.height + bottom + (lowerTrack and rowPadding or 2 * rowPadding)
end

-- Add-on menus keep their rows while normal popups recreate them. Both
-- position groups from the measured row heights, including after a text edit.
function Section.layoutPopup(groups)
	local y = 0
	for _, group in ipairs(groups) do
		if group.divider then
			group.divider.Position = UDim2.fromOffset(12, y)
			y += 2
		end
		group.heading.Position = UDim2.fromOffset(12, y + 9)
		y += 38
		for _, row in ipairs(group.section.rows) do
			y = group.section:placePopupRow(row, y)
		end
	end
	return y
end

function Section:layout(query, width)
	local style, pad = self.window.design, self.padding
	local overrides=self.localStyle or {}
	if width then self.width = width - 2 * pad end
	-- Revisiting a page only moves its section container. Recompute rows when
	-- the filter, column width, text metrics or section contents change.
	local face, scale = self.window.UI.faces.Controls, self.window.scale.Scale
	local filter=self.window.pageFilter
	if self.layoutHeight and self.layoutQuery == query and self.layoutFilter==filter and self.layoutWidth == self.width
		and self.layoutFace == face and self.layoutScale == scale and self.layoutLines==self.window.header.rowLines then
		return self.layoutHeight
	end
	self.layoutHeight = nil
	self.layoutLines=self.window.header.rowLines
	local all = self.text:lower():find(query, 1, true)
	local header = self.onyx and 25 or self.tabViews and 37 or (self.displayType and self.displayType~=1) and 36 or 29
	local y, previous = header, nil
	for _, control in ipairs(self.rows) do
		local source = control.searchText or control.text
		if control.indexedText~=source then
			control.indexedText,control.normalizedText=source,source:lower()
		end
		local matches = all or control.normalizedText:find(query,1,true)
		local visible = matches ~= nil and (not control.tab or self.selectedTab == control.tab)
		if filter or (self.layoutFilter and control.buttons) then
			visible=PageFilter.row(filter,control) and visible
		end
		-- Search can hide a parent's label while its matching child stays
		-- visible. Only the ancestor values determine whether a branch opens.
		local ancestor = control.parentToggle
		while visible and ancestor do
			visible = ancestor.value == true
			ancestor = ancestor.parentToggle
		end
		control.root.Visible = visible
		local actions = control.kind == "Buttons" or control.isButton
		local grouped = previous and actions and (previous.kind == "Buttons" or previous.isButton)
		control.rule.Visible = self.layoutLines and self.displayType ~= 2 and self.displayType ~= 9 and self.displayType ~= 14 and visible and previous ~= nil and not grouped
			and previous.kind ~= "Divider" and control.kind ~= "Divider"
		if visible then
			-- Wrapped paragraphs can change height when the section gets narrower.
			local inset = math.min(control.indent or 0, math.max(0, self.width - 154))
			local left,right,top,lower=Spacing.edges(self.window,control,self.width-inset)
			if control.fit then control:fit(self.width - inset - left - right) end
			if control.guide then control.guide.Size = UDim2.fromOffset(1,control.height+2) end
			control.root.Size = UDim2.new(1, -2 * pad - inset - left - right, 0, control.height)
			control.rule.Size = UDim2.new(1,-2*pad,0,1)
			if previous then y += overrides.ComponentSpacing or style.ComponentSpacing end
			local step = control.kind == "Divider" and 13 or math.max(overrides.RowHeight or style.RowHeight, control.height + 2 * (overrides.RowPadding or style.RowPadding or rowPadding))
			if grouped then
				-- Match vertical action spacing to the horizontal button gap.
				local gap=control.gap or style.ButtonGap or 6
				y+=gap-(step-control.height)
			end
			control.rule.Position = UDim2.fromOffset(pad, y)
			y += (control.topPadding or 0) + top
			control.root.Position = UDim2.fromOffset(pad + inset + left, y + math.floor((step - control.height) / 2))
			y += step + lower
			previous = control
		end
	end
	self.root.Visible = y > header or (self.tabViews ~= nil and query == "" and not filter)
	self.layoutFilter=filter
	-- Stacked and classic tracks already include the extra space in their row.
	local bottom = previous and previous.kind == "RangeSlider" and previous.style == "Inline" and 7 or 2
	local height = y + (self.displayType==15 and math.max(bottom,8) or bottom)
	self.root.Size = UDim2.fromOffset(self.width + 2 * pad, height)
	self.layoutWidth, self.layoutQuery = self.width, query
	self.layoutFace, self.layoutScale = face, scale
	self.layoutHeight = self.root.Visible and height or 0
	return self.layoutHeight
end

-- An arrow row opens persistent add-ons without a parent toggle.
function Section:createDisclosure(options)
	Validate.options(options, "Disclosure", true)
	Validate.expect(self.depth == 1, "Disclosure", "place the disclosure in a page section")
	Validate.expect(type(options.rows) == "table" and #options.rows > 0, "Disclosure [" .. options.text .. "]", "supply at least one row")
	local window, UI = self.window, self.window.UI
	local row = self:row(options, 26, "Action")
	local hit = UI:hit(row.root, UI:span(), 26)
	UI:caption(hit, "Caption", options.text, 0, 0, UI:span(23), 26, nil, false, hit)
	local arrow = require(script.Parent.Parent.Modules.Icons)(UI, hit, "next", "SecondaryTextColor")
	arrow.Position = UDim2.new(1, -9, 0.5, 0)
	local menu = require(script.Parent.Addons).new(window, row)
	for _, item in ipairs(options.rows) do menu:add(options, 1, item) end
	function row:getAddon(id) return menu.groups[1].controls[id] end
	function row:press()
		self:request(nil, function()
			menu:open(hit)
			if options.callback then Validate.call("Disclosure [" .. row.id .. "]", options.callback, row) end
			Notification.control(window, row)
		end)
	end
	hit.Activated:Connect(function() row:press() end)
	hit.MouseEnter:Connect(function() UI.Motion:play(arrow, 0.15, {Position = UDim2.new(1, -6, 0.5, 0)}) end)
	hit.MouseLeave:Connect(function() UI.Motion:play(arrow, 0.15, {Position = UDim2.new(1, -9, 0.5, 0)}) end)
	return row
end

function Section:createSegments(options)
	return require(script.Parent.Segments).create(self.window,self,options)
end

function Section:createIconStrip(options)
	return require(script.Parent.IconStrip).create(self.window,self,options)
end

function Section:createLineChart(options)
	return require(script.Parent.LineChart).create(self.window,self,options)
end

function Section:createGraph(options)
	return require(script.Parent.Graph).create(self.window,self,options)
end

function Section:createCurve(options)
	if options and options.advanced then return self:createGraph(options) end
	return require(script.Parent.Curve).create(self.window,self,options)
end


function Section:createItemGrid(options)
	return require(script.Parent.ItemGrid).create(self.window,self,options)
end

function Section:createBarChart(options)
	return require(script.Parent.BarChart).create(self.window,self,options)
end

function Section:createBindTable(options)
	return require(script.Parent.BindTable).create(self.window,self,options)
end

function Section:createProgress(options)
	return require(script.Parent.Progress).create(self.window, self, options)
end

function Section:createInput(options)
	return require(script.Parent.Input).create(self.window, self, options)
end

function Section:createListBox(options)
	return require(script.Parent.ListBox).create(self.window, self, options)
end

function Section:createDataTable(options)
	return require(script.Parent.ListBox).create(self.window, self, options, "DataTable")
end

function Section:createTextArea(options)
	return require(script.Parent.TextArea).create(self.window,self,options)
end

function Section:createLabel(options)
	Validate.options(options,"Label",true)
	return require(script.Parent.Label).create(self.window,self,options,false)
end

function Section:createParagraph(options)
	Validate.options(options,"Paragraph",true)
	return require(script.Parent.Label).create(self.window,self,options,true)
end

function Section:createDivider(options)
	return require(script.Parent.Divider).create(self.window,self,options)
end

-- Settings pickers apply the built-in change first, then report it to the caller.
local function pickerCallback(options, apply)
	return function(value, control)
		apply(value)
		if options and options.callback then options.callback(value, control) end
	end
end

local function watch(window, key, control)
	local list = window.pickers[key] or {}
	window.pickers[key] = list
	table.insert(list, control)
	-- A picker in a temporary popup must leave the sync list when it closes.
	local function unwatch()
		local index = table.find(list, control)
		if index then table.remove(list, index) end
	end
	control.root.Destroying:Connect(unwatch)
	if window.pageBuild then table.insert(window.pageBuild.undo, unwatch) end
	return control
end

-- The scale belongs to the window layout. The menu and entry are views of
-- that number, so neither writes a second profile value or commits a draft.
local function scaleMenu(section,options)
	local window=section.window
	local id=options.id or options.flag
	local function current() return tostring(window.uiScale).."%" end
	local function apply(percent,control)
		window:setScale(percent)
		if options.callback then options.callback(percent,control) end
	end
	local menu=require(script.Parent.Dropdown).create(window,section,{
		id=id,text=options.text or "UI scale",type=options.type,animation=options.animation,
		list={"65%","75%","80%","90%","100%","110%","120%","125%","135%","150%"},
		default=current(),save=false,notify=options.notify,
		callback=function(value,control)
			if value=="" then control:set(current(),true) return end
			apply(tonumber(value:sub(1,-2)),control)
		end,
	},current)
	local field=section:createInput({
		id=id and id..".exact" or nil,text=options.exactText or "Exact scale (%)",save=false,
		default=current(),placeholder="65 to 150",animation=options.animation,
	})
	field.input.FocusLost:Connect(function()
		if window.destroyed or not field.root.Parent or window.restoring then return end
		local raw=field.input.Text
		local percent=tonumber(raw:match("^%s*(%d+)%s*%%?%s*$") or "")
		if percent and percent>=65 and percent<=150 then
			if percent~=window.uiScale then apply(percent,menu) end
		else
			window:notify({title="UI scale",text="Enter a whole percentage from 65 to 150."})
		end
		field:set(current(),true)
	end)
	watch(window,"uiScalePercent",menu)
	watch(window,"uiScalePercent",field)
	return menu,field
end

function Section:createScalePicker(options)
	local window = self.window
	-- Preserve the numeric slider contract for existing custom controls.
	if options and options.style=="Dropdown" then return scaleMenu(self,options) end
	local picker = self:createSlider({
		id = options and (options.id or options.flag),
		type=options and options.type, animation=options and options.animation,
		text=options and options.text or "UI scale", min=65, max=150, suffix="%",
		default=window.uiScale, save=false,
		notify = options and options.notify,
		callback = pickerCallback(options, function(v) window:setScale(v) end),
	})
	return watch(window, "uiScale", picker)
end

function Section:createAnimationPicker(options)
	local window = self.window
	options = options or {}
	local picker = self:createDropdown({
		id = options.id or options.flag, text = options.text or "Hide animation",
		list = require(script.Parent.Visibility).styles, default = window.hideAnimation,
		save = false, notify = options.notify,
		callback = pickerCallback(options, function(value) window:setHideAnimation(value) end),
	})
	return watch(window, "hideAnimation", picker)
end

function Section:createPageAnimationPicker(options)
	local window = self.window
	options = options or {}
	local picker = self:createDropdown({
		id = options.id or options.flag, text = options.text or "Page animation",
		list = require(script.Parent.PageMotion).styles, default = window.pageAnimation,
		save = false, notify = options.notify,
		callback = pickerCallback(options, function(value) window:setPageAnimation(value) end),
	})
	return watch(window, "pageAnimation", picker)
end

function Section:createNotificationPicker(options)
	local window = self.window
	local picker = self:createDropdown({
		id = options and (options.id or options.flag),
		text=options and options.text or "Position",list={"Window","Screen"},default=window.notificationPosition,
		save=false, notify = options and options.notify,
		callback = pickerCallback(options, function(value) window:setNotificationPosition(value) end),
	})
	return watch(window, "notificationPosition", picker)
end

function Section:createCheckbox(options)
	return require(script.Parent.Checkbox).create(self.window, self, options)
end

function Section:createSwitch(options)
	return require(script.Parent.Switch).create(self.window, self, options)
end

function Section:createToggle(options)
	return require(script.Parent.Toggle).create(self.window, self, options)
end

function Section:createRangeSlider(options)
	return require(script.Parent.RangeSlider).create(self.window, self, options)
end

function Section:createSlider(options)
	Validate.options(options,"createSlider",true)
	if options.range then return self:createRangeSlider(options) end
	return require(script.Parent.Slider).create(self.window, self, options)
end

function Section:createDropdown(options)
	return require(script.Parent.Dropdown).create(self.window, self, options)
end

function Section:createKeybind(options)
	return require(script.Parent.Keybind).create(self.window, self, options)
end

function Section:createKeybindList(options)
	options = options or {}
	Validate.options(options,"createKeybindList")
	local window = self.window
	local control = self:createToggle({
		text = options.text or "Show keybinds", id = options.id or options.flag, state = window.showKeybinds, save = false,
		callback = function(visible) window:showKeys(visible) end,
	})
	-- The visibility toggle and the header's minimize button have separate callbacks.
	watch(window, "showKeybinds", control)
	if window.pageBuild then
		local previous, visibility, minimized = window.keysToggle, window.onKeysVisibility, window.onKeybindsMinimized
		table.insert(window.pageBuild.undo, function()
			window.keysToggle, window.onKeysVisibility, window.onKeybindsMinimized = previous, visibility, minimized
		end)
	end
	if not options.builtIn or not window.keysToggle then
		window.keysToggle = control
		window.onKeysVisibility = options.callback
	end
	if options.onMinimize then window.onKeybindsMinimized = options.onMinimize end
	function control:set(state, silent)
		if silent and state ~= window.showKeybinds then
			window:showKeys(state, true)
		else
			self:updateState({state = state}, silent)
		end
	end
	function control:setMinimized(state, silent) window:setKeysMinimized(state, silent) end
	function control:isMinimized() return window.keysMinimized end
	return control
end

function Section:createDockPicker(options)
	local window = self.window
	local picker = self:createDropdown({
		id = options and (options.id or options.flag),
		text = options and options.text or "Tab holder", list = require(script.Parent.Dock).positions,
		default = window.dock, save = false,
		notify = options and options.notify,
		callback = pickerCallback(options, function(value) window:setDock(value) end),
	})
	picker.dockPicker = true
	picker:setDockReadOnly(window.dockLocked)
	return watch(window, "dock", picker)
end

-- Optional user-facing switch. Leave this out for an author-only lock.
function Section:createDockLock(options)
	local window = self.window
	local toggle = self:createToggle({
		id = options and (options.id or options.flag),
		text = options and options.text or "Lock dock", state = window.dockLocked, save = false,
		callback = pickerCallback(options, function(value) window:chooseDockLock(value) end),
	})
	return watch(window, "dockLocked", toggle)
end

function Section:createFontPicker(options)
	options = options or {}
	local fonts = require(script.Parent.Parent.Modules.Fonts)
	local window = self.window
	local key = options.property or (options.style and "fontStyle" or "font")
	local lists = {role = fonts.roles, font = fonts.families, fontStyle = fonts.styles}
	local labels = {role = "Label type", font = "Font", fontStyle = "Style", size = "Size"}
	local config = {
		type = options.type, animation=options.animation,
		text = options.text or labels[key], id = options.id or options.flag,
		default = fonts.value(window, key), save = false,
		notify = options and options.notify,
		callback = pickerCallback(options, function(value) fonts.choose(window, key, value) end),
	}
	local picker
	if key == "size" then
		config.min, config.max, config.suffix = 10, 17, " px"
		config.type=config.type or Variants.primary(window,"Slider")
		picker = self:createSlider(config)
	else
		config.list = assert(lists[key], "Unknown font property")
		picker = self:createDropdown(config)
	end
	picker.fontKey = key
	return watch(window, "typography", picker)
end

function Section:createThemePicker(options)
	local window = self.window
	local presets = require(script.Parent.Parent.Themes.Presets)
	-- A style may use a color base outside a focused project's ten choices.
	local function selection(name)
		return table.find(presets.names, name) and name or ""
	end
	local picker = self:createDropdown({
		type = options and options.type, animation = options and options.animation,
		text = options and options.text or "Theme Preset", id = options and (options.id or options.flag),
		notify = options and options.notify,
		pages = presets.pages, paged = not options or options.paged ~= false,
		default = selection(window.Theme.Preset), placeholder = "Custom", save = false, rememberPage = true, searchAll = true,
		callback = pickerCallback(options, function(value) window:setPreset(value) end),
	})
	window.Theme:onChanged(function(key, value)
		if key == "Preset" then
			picker:set(selection(value), true)
			picker.page = picker:defaultPage() or 1
			window.dropdownPages[picker.id] = picker.page
			if picker.refreshList and picker.panel.Parent then picker.refreshList() end
		end
	end, picker.root)
	return picker
end

function Section:createColorPicker(options)
	return self:createPicker(options)
end

function Section:createControl(options)
	return require(script.Parent.Parent.Modules.Renderer).control(self,options)
end

function Section:createPicker(options)
	return require(script.Parent.ColorPicker).create(self.window, self, options)
end

function Section:createButtons(options)
	return Buttons.create(self, options)
end

function Section:createButtonColumn(options)
	return Buttons.create(self, options, true)
end

function Section:createButtonColumns(options)
	return Buttons.columns(self, options)
end

-- Each row owns its layout, so two or three actions can sit above a different count.
function Section:createButtonRows(rows)
	Validate.expect(type(rows)=="table" and #rows>0,"createButtonRows","supply at least one row")
	local handles = {}
	for i, spec in ipairs(rows) do handles[i] = self:createButtons(spec) end
	return handles
end

function Section:createButton(options)
	return require(script.Parent.Button).create(self, options)
end

return Section
