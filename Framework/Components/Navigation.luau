local PageMotion = require(script.Parent.PageMotion)
local Dock = require(script.Parent.Dock)
local TabGroup = require(script.Parent.TabGroup)
local Policy = require(script.Parent.Parent.Modules.LayoutPolicy)
local Navigation = {}
local SectionDock=require(script.Parent.Parent.Modules.SectionDock)
local icon = require(script.Parent.Parent.Modules.Icons)
local Popup = require(script.Parent.Popup)
local Profiles = require(script.Parent.Profiles)
local Section = require(script.Parent.Section)
local offset = UDim2.fromOffset

-- The full motion comparison can contain thousands of GUI objects in a single
-- scrolling page. Keep offscreen controls live for search, replay and profiles,
-- but outside the animated tree. Section frames and hit testing stay in place.
local input = game:GetService("UserInputService")
local function previewRows(window, view, scroll, force)
	if not view or not view.rebuildPreview or view ~= window.active then return end
	local y = scroll.CanvasPosition.Y / window.scale.Scale
	local last = view.lastScroll
	if not last then last = {} view.lastScroll = last end
	if not force and last[scroll] and math.abs(last[scroll]-y) < 80 then return end
	last[scroll] = y
	local bottom = y + scroll.Size.Y.Offset + 180
	local focus = input:GetFocusedTextBox()
	local capture = window.drag and window.drag.object
	for _,column in ipairs(view.columns) do
		for _,section in ipairs(column) do
			local root = section.root
			if (root.Parent == view.root and scroll == window.content) or root.Parent == scroll or (section.floating and force) then
				local cache = section.offscreen
				if not cache then
					cache = window.UI:box(window.UI.pageCache, "PreviewRows", 0, 0, 0, 0)
					section.offscreen = cache
				end
				cache.Size = root.Size
				local origin = root.Position.Y.Offset
				for _,row in ipairs(section.rows) do
					local item = row.root
					local top = origin + item.Position.Y.Offset
					local nearby = top <= bottom and top + item.Size.Y.Offset >= y-180
					local live = section.floating or (root.Visible and item.Visible and nearby)
						or (focus and focus:IsDescendantOf(item)) or (capture and capture:IsDescendantOf(item))
					local target = live and root or cache
					if item.Parent ~= target then item.Parent = target end
				end
			end
		end
	end
end

function Navigation.layout(window)
	if not window.active then return end
	SectionDock.begin(window)
	window:updatePageFilter()
	local query, bottom = window.searchExpanded and "" or window.query.Text:lower(), 0
	if window.active.layout then window.active:layout(query) return end
	-- Use the same controls in one or two columns, preserving values and callbacks.
	local policy = window.layoutPolicy
	local left,right=Policy.sectionInsets(window)
	local margin=left-Policy.contentInset
	local available=math.max(1,window.content.Size.X.Offset-margin-right)
	local gap = window.design.SectionGap or policy.gap
	local first, second = Policy.measure(policy, available, gap)
	local heights = {1, 1}
	local view=window.active
	local hasFloat=false
	local columns=SectionDock.columns(view)
	if view.dockSections then view.dockGeometry={margin=margin,first=first,second=second,gap=gap} end
	local split=policy.splitScroll==true and second~=nil and #columns[2]>0 and #columns[1]>0
	if split and not view.panes then
		view.panes={}
		for i=1,2 do
			local pane=window.UI:box(view.root,"Column"..i,0,0,0,0,nil,nil,"ScrollingFrame")
			pane.ScrollBarThickness=3
			pane.ClipsDescendants=true
			window.Theme:bind(pane,{ScrollBarImageColor3="Muted"})
			view.panes[i]=pane
			if view.rebuildPreview then
				pane:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
					previewRows(window,view,pane)
				end)
			end
			require(script.Parent.Parent.Modules.ViewState).bind(window,"paneScroll",view.root.Name.."/"..i,pane,
				function()
					local saved=window.active==view and window.pageFilterScroll
					return pane:GetAttribute("Pending") or (saved and saved[i] and saved[i].Y) or pane.CanvasPosition.Y
				end,
				function(y) pane:SetAttribute("Pending",y or 0) end)
		end
	end
	if view.panes then
		for i,pane in ipairs(view.panes) do
			pane.Visible=split
			if split then
				pane.Position=offset(i==1 and margin-3 or margin+first+gap-3,0)
				pane.Size=offset((i==1 and first or second)+9,math.max(1,window.content.Size.Y.Offset))
			end
		end
	end
	for col, sections in ipairs(columns) do
		for index, section in ipairs(sections) do
			if section.floating then SectionDock.layoutFloat(section,query,first) hasFloat=hasFloat or section.floatPane.Visible continue end
			local side = 1
			if second then
				side = col
				if section.dockPage then side=col
				elseif policy.place then
					side = policy.place(section.id, col, index, heights[1], heights[2])
					assert(side == 1 or side == 2, "layout.place must return 1 or 2")
				elseif policy.balance then
					side = heights[1] <= heights[2] and 1 or 2
				end
			end
			if view.panes then section.root.Parent=split and view.panes[side] or view.root end
			local height = section:layout(query, if side == 1 then first else second)
			if height > 0 then
				section.root.Position = offset(if split then 3 elseif side==1 then margin else margin+first+gap, heights[side])
				heights[side] += height+gap
				bottom = math.max(bottom, heights[side])
			end
		end
	end
	window.empty.Visible = bottom == 0 and not hasFloat
	if split then
		for i,pane in ipairs(view.panes) do
			pane.CanvasSize=offset(0,heights[i])
			local y=pane:GetAttribute("Pending")
			if y~=nil then pane.CanvasPosition=Vector2.new(0,y) pane:SetAttribute("Pending",nil) end
		end
		bottom=0
	end
	window.content.CanvasSize = offset(0, bottom)
	window.active.root.Size = offset(window.content.Size.X.Offset, math.max(window.content.Size.Y.Offset, bottom))
	if view.rebuildPreview then
		if split then
			for _,pane in ipairs(view.panes) do previewRows(window,view,pane,true) end
		else
			previewRows(window,view,window.content,true)
		end
	end
end

function Navigation.create(window, data)
	local UI = window.UI
	local nav, pages, current, folded = {}, {}, {}, {}
	if window.previewPages then
		window.content:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			previewRows(window,window.active,window.content)
		end)
	end
	window.searchData, window.builtViews = data.pages, pages
	local selected, direction = nil, 1
	local lastPage, scroll, sidebarScroll, pending = nil, 0, 0, nil
	local function rememberPage()
		if not selected or data.pages[selected].profiles then return end
		lastPage = data.pages[selected].name
		scroll = window.pageFilterScroll and window.pageFilterScroll.root.Y or
			(window.searchExpanded or window.query.Text == "") and window.content.CanvasPosition.Y or 0
		sidebarScroll = window.sidebar.ScrollingDirection==Enum.ScrollingDirection.X and window.sidebar.CanvasPosition.X or window.sidebar.CanvasPosition.Y
	end
	function window:getNavigation()
		rememberPage()
		local items = {}
		for i, name in pairs(current) do
			local page = data.pages[i]
			if page.groups then items[page.name] = name end
		end
		return {page = lastPage, items = items, folded = table.clone(folded), scroll = scroll, sidebarScroll = sidebarScroll}
	end
	local Indicator = UI:box(window.rail, "TabIndicator", 0, 15, 3, 24, "PrimaryColor", 2)
	Indicator.ZIndex = 2
	window.nav, window.indicator = nav, Indicator
	local function show(index, category, item)
		window:clearPageFilter()
		window:stopCapture()
		Popup.close(window)
		local page = data.pages[index]
		local id = page.name .. (item and "/" .. item or "")

		if page.direct then
			pages[id]=page.direct
		elseif page.subpages then
			pages[id] = page.subpages[item]
		elseif page.profiles and not pages[id] then
			pages[id] = Profiles.create(window, window.content)
		elseif page.build and not pages[id] then
			local view = {root = UI:box(window.content, id, 0, 0, 0, 0), columns = {{}, {}}}
			window.Theme:registerPage(view.root)
			page.build(view, item)
			pages[id] = view
		elseif not pages[id] then
			local Root = UI:box(window.content, id, 0, 0, 0, 0)
			window.Theme:registerPage(Root)
			local state = {root = Root, columns = {}}
			pages[id] = state
			local columns = page.contents and page.contents[item] or page.columns
			for i, column in ipairs(columns) do
				local sections = {}
				table.insert(state.columns, sections)
				for _, spec in ipairs(column) do
					local section = Section.create(window, Root, {text = spec.text, type = spec.type, tabs = spec.tabs, save = spec.save, spacing=spec.spacing, id = spec.id or id .. "/" .. spec.text})
					for _, options in ipairs(spec.rows) do
						local control = window:addControl(section, options)
						window.SaveManager:restore(control)
					end
					table.insert(sections, section)
					SectionDock.attach(window,state,section,spec,i)
				end
			end
			if state.dockSections and not state.columns[2] then state.columns[2]={} end
		end
		local changed = window.active ~= pages[id]
		if changed and window.active then
			window.active.root.Visible = false
			window.active.root.Parent = UI.pageCache
		end
		window.active = pages[id]
		if changed then
			window.Theme:activatePage(window.active.root)
			window.active.root.Parent = window.content
		end
		if window.active.rememberPreview then window.active.rememberPreview(window, window.active) end
		window.active.root.Visible = true
		if page.profiles then window.active.refresh = true end
		if changed then
			local x, y = page.profiles and 11 or 0, page.profiles and 1 or 0
			PageMotion.show(window, window.active.root, offset(x, y), direction)
		end
		window.headerPage={tab=page.name,group=category,item=item,id=id}
		require(script.Parent.Parent.Modules.Header).caption(window)
		window.content.CanvasPosition = Vector2.zero
		window.closeSearch()
		window:layout()
	end
	local function setTabBackground(button, active)
		UI.surfaces:attach(button,button.Parent==window.rail and "tabs" or "subtabs",window.pageTabs and window.header.subtabType==8 and button.Parent~=window.rail and 7 or nil,active)
		-- Keep selection and deselection on the same per-property tween binding.
		window.Theme:bind(button, {
			BackgroundColor3 = "TabOnColor",
			BackgroundTransparency = active and "TabOnTransparency" or "TabOffTransparency",
		}, UI.Motion:duration(0.15))
	end
	local PageTabs=require(script.Parent.Parent.Modules.PageTabs)
	local function highlight(button, label, enabled)
		setTabBackground(button, enabled)
		window.Theme:bind(label, {TextColor3 = enabled and "PrimaryTextColor" or "Muted"}, UI.Motion:duration(0.15))
		PageTabs.row(window,button,label,enabled,false)
	end
	-- Buttons keep their input connections when the next tab uses the same slots.
	-- Read the current entry on activation so a reused row never opens its old page.
	local slots = {}
	local function slot(ordinal, name)
		local entry = slots[ordinal]
		if not entry then
			local button = UI:box(window.sidebar, name, 10, 0, UI:span(21), 34, "TabOnColor", 8, "TextButton")
			button.BackgroundTransparency = 1
			local label = UI:text(button, "Title", name, 8, 0, UI:span(14), 34, "Muted", nil, nil, nil, "Tabs", true)
			entry = {button = button, label = label, ordinal = ordinal}
			slots[ordinal] = entry
			button.Activated:Connect(function() entry.select() end)
			button.MouseEnter:Connect(function()
				entry.hovered = true
				if not entry.active then window.Theme:bind(label, {TextColor3 = "SecondaryTextColor"}) end
			end)
			button.MouseLeave:Connect(function()
				entry.hovered = false
				highlight(button, label, entry.active)
			end)
		end
		entry.button.Name, entry.label.Text = name, name
		entry.name, entry.button.Visible = name, true
		if entry.active ~= false or entry.hovered then
			highlight(entry.button, entry.label, false)
		end
		entry.active, entry.hovered = false, false
		return entry
	end
	local function paintIcon(i, active)
		local entry = nav[i]
		setTabBackground(entry.button, active)
		entry.selected=active
		local icons=not (window.railPitch or window.wideRail) or window.header.tabDisplay~="Text"
		entry.active.Visible,entry.inactive.Visible=icons and active,icons and not active
		if entry.label then
			window.Theme:bind(entry.label,{TextColor3=active and "PrimaryTextColor" or "SecondaryTextColor"},.12)
		end
	end
	local function restoreScroll(frame, y)
		-- Saved scroll offsets are pixels. A limit in UI units cuts off the end above 100%.
		local horizontal = frame == window.sidebar and frame.ScrollingDirection==Enum.ScrollingDirection.X
		local axis = horizontal and "X" or "Y"
		local remaining = frame.CanvasSize[axis].Offset - frame.Size[axis].Offset
		local position = math.clamp(y or 0, 0, math.max(0, remaining * window.scale.Scale))
		frame.CanvasPosition = horizontal and Vector2.new(position, 0) or Vector2.new(0, position)
	end
	-- Finish construction before changing selection, hiding the previous page
	-- or recycling sidebar buttons. A failed destination remains clickable.
	local function prepare(page, name)
		local target = page.subpages and page.subpages[name]
		if target and target.buildOnce then target:buildOnce() end
	end
	local function choose(index, restoring)
		if (selected == index and not restoring) or window.pageBuild then return end
		local page = data.pages[index]
		if page.subpages and page.groups and page.groups[1] then
			prepare(page, current[index] or page.groups[1].items[1])
		end
		direction = selected and index < selected and -1 or 1
		window.activeIndex = index
		local target = Dock.indicator(window, index)
		if selected then
			UI.Motion:play(Indicator, 0.28, {Position = target}, Enum.EasingStyle.Quint)
		else
			Indicator.Position = target
		end
		if not restoring then rememberPage() end
		if selected then
			paintIcon(selected, false)
		else
			for i in ipairs(nav) do
				if i ~= index then paintIcon(i, false) end
			end
		end
		selected = index
		paintIcon(index, true)
		for _, row in ipairs(window.tabRows or {}) do
			if row.heading then row.button:Destroy() end
		end
		window.tabRows = {}
		window.sidebar.CanvasPosition = Vector2.zero
		local flat=not page.groups or #page.groups==0
		local switched=window.directTab~=flat
		window.directTab=flat
		local groups = page.groups or {}
		local count, initial, active = 0, nil, nil
		local function selectItem(entry)
			if window.pageBuild then return end
			prepare(page, entry.name)
			if active and active ~= entry then
				direction = entry.ordinal < active.ordinal and -1 or 1
				active.active = false
				highlight(active.button, active.label, false)
				if active.header and active.header ~= entry.header then
					active.header.selected = nil
					if active.header.refresh then active.header:refresh() end
				end
			end
			if active ~= entry then
				active, entry.active = entry, true
				if entry.header and entry.header.refresh then
					entry.header.selected = entry.name
					entry.header:refresh()
				end
				highlight(entry.button, entry.label, true)
			end
			current[index] = entry.name
			window.selectedRow = entry
			PageTabs.caption(window)
			Dock.reveal(window, window.sidebar, entry.button.Visible and entry.button or entry.header and entry.header.button)
			show(index, entry.group, page.groups and entry.name or nil)
			if not page.profiles then window.SaveManager:changed() end
		end
		for _, group in ipairs(groups) do
			local header
			if group.name then
				local key = page.groups and page.name .. "/" .. group.name
				header = TabGroup.create(window, group.name, key, folded)
				table.insert(window.tabRows, header)
			end
			for _, name in ipairs(group.items) do
				count += 1
				local entry = slot(count, name)
				local view=page.subpages and page.subpages[name]
				if entry.icon then entry.icon:Destroy() entry.icon=nil end
				local has=view and view.icon
				if has then
					entry.icon=icon(UI,entry.button,view.icon,"PrimaryColor")
					entry.icon.Position=offset(16,17)
				end
				entry.group, entry.header = group.name, header
				function entry.select() selectItem(entry) end
				if name == current[index] then initial = entry end
				table.insert(window.tabRows, entry)
				if header then table.insert(header.items, entry) end
			end
		end
		for i = #slots, count + 1, -1 do
			slots[i].button:Destroy()
			slots[i] = nil
		end
		window.selectedRow = nil
		if switched or window.layoutPolicy.compact then
			window.singlePage = count == 1
			window.refreshDock()
		end
		Dock.list(window, true)
		Dock.reveal(window, window.rail, nav[index].button)
		if flat then show(index,nil,nil) elseif slots[1] then selectItem(initial or slots[1]) end
		if pending and pending.page == page.name then
			restoreScroll(window.content, pending.scroll)
			restoreScroll(window.sidebar, pending.sidebarScroll)
			pending = nil
		end
	end
	-- Open exactly the selected page. A remembered sibling may still be deferred.
	function window:visitSearchResult(index, item)
		if self.pageBuild then return false end
		local page=data.pages[index]
		if item and page.groups then
			prepare(page,item)
			if index==selected then
				for _,entry in ipairs(self.tabRows) do
					if entry.select and entry.name==item then entry.select() return true end
				end
				return false
			end
			current[index]=item
		end
		choose(index)
		return true
	end
	function window:restoreNavigation(saved)
		folded = table.clone(saved.folded or {})
		local target
		for i, page in ipairs(data.pages) do
			if page.profiles then continue end
			if page.name == saved.page then target = i end
			local item = saved.items and saved.items[page.name]
			if not item then continue end
			for _, group in ipairs(page.groups or {}) do
				if table.find(group.items, item) then current[i] = item break end
			end
		end
		if not target then return end
		lastPage, scroll, sidebarScroll, pending = saved.page, saved.scroll, saved.sidebarScroll, saved
		-- Leave the list open on a manual load. A startup load goes to the saved page.
		if selected and data.pages[selected].profiles then return end
		choose(target, true)
	end
	for i, page in ipairs(data.pages) do
		local Button = UI:box(window.rail, page.name, 10, 10 + (i-1)*44, 38, 34, "TabOnColor", 8, "TextButton")
		Button.BackgroundTransparency = 1
		nav[i] = {
			name=page.name,category=page.category,indent=page.indent,button = Button, active = icon(UI, Button, page.icon, "PrimaryColor"),
			inactive = icon(UI, Button, page.icon, "Muted"),
		}
		Button.Activated:Connect(function() choose(i) end)
	end
	Dock.list(window)
	window.selectTab = function(_, index) choose(index) end
	choose(1)
end

return Navigation
