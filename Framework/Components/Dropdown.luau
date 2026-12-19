local Effects = require(script.Parent.Parent.Modules.Effects)
local Variants = require(script.Parent.Parent.Modules.Variants)
local Validate = require(script.Parent.Parent.Modules.Validate)
local Dropdown = {}
local Popup = require(script.Parent.Popup)
local icon = require(script.Parent.Parent.Modules.Icons)

function Dropdown.create(window, section, options, currentChoice)
	Validate.options(options,"Dropdown",true)
	local UI, Theme = window.UI, window.Theme:scope(options.theme)
	local where = "Dropdown ["..(options.id or options.flag or options.text).."]"
	Validate.expect(options.pages==nil or type(options.pages)=="table",where,"pages must be an array")
	local chips = options.chips == true
	local multi = options.multi == true or options.multiple == true
	local pages = options.pages or {}
	local values, membership, normalized = {}, {}, {}
	local function add(list, page)
		Validate.expect(type(list)=="table",where,"expected an array of values on page "..page)
		for _, item in ipairs(list) do
			Validate.text(item,where.." page "..page)
			Validate.expect(not membership[item],where,"duplicate item '"..item.."' on page "..page)
			normalized[item]=item:lower()
			membership[item] = page
			table.insert(values, item)
		end
	end
	if #pages > 0 then
		for i,page in ipairs(pages) do
			Validate.options(page,where.." page "..i)
			add(page.values or page.list,i)
		end
	else
		add(options.values or options.list or {}, 1)
	end
	-- Validate a profile before mutating any controls, even for closed add-ons.
	local function validateSelection(value)
		if multi then
			Validate.expect(type(value)=="table",where,"multi selection needs an array of strings")
			local count=0
			for index,item in pairs(value) do
				count+=1
				Validate.expect(type(index)=="number" and index%1==0 and index>=1 and index<=#value and membership[item]~=nil,where,"unknown selection "..tostring(item))
			end
			Validate.expect(count==#value,where,"multi selection cannot contain empty slots")
		else
			if currentChoice and value==currentChoice() then return end
			Validate.expect(value=="" or (type(value)=="string" and membership[value]~=nil),where,"unknown selection "..tostring(value))
		end
	end
	local initial = options.default
	if initial==nil then initial=multi and {} or "" end
	if not multi and type(initial)=="table" then initial=initial[1] or "" end
	validateSelection(initial)
	Validate.expect(options.style == nil or options.style == "Inline" or options.style == "Stacked", where, "choose Inline or Stacked")
	options=Variants.restore(section,options,"Dropdown")
	local id = Variants.get(window,options,"Dropdown")
	local n=require(script.Parent.Parent.Views.Finishes).base("Dropdown",id)
	local style = n and (n==7 and "Inline" or "Stacked") or options.style or window.design.DropdownStyle
	local h = window.design.FieldHeight or 24
	local renderer=require(script.Parent.Parent.Modules.Renderer).resolve(window,options,"Dropdown",require(script.Parent.Parent.Views.Dropdown))
	local Control = section:row(options,style == "Stacked" and h+21 or h,"Dropdown")
	Control.type,Control.animation = id, Effects.resolve(window,options,id)
	local seconds = Effects.time(UI,Control.animation)
	Control.style = style
	Control.validateSelection = validateSelection
	Control.pageCount = math.max(1,#pages)
	Control.rememberPage = Control.save or options.rememberPage == true
	function Control:defaultPage()
		return options.searchAll and membership[self.value] or 1
	end
	local function rememberedPage()
		local saved = Control.rememberPage and window.dropdownPages[Control.id]
		return saved and math.clamp(saved, 1, Control.pageCount)
	end
	-- Store explicit mode changes only. Untouched menus follow the developer's default.
	function Control:restorePaging(resetPage)
		local mode = window.dropdownModes[self.id]
		if not self.rememberPage or mode == nil then mode = options.paged ~= false end
		self.paged = not chips and mode and #pages > 1
		if resetPage then self.page = rememberedPage() or 1 end
	end
	Control:restorePaging()
	Control.page = rememberedPage() or membership[initial] or 1
	function Control:setPaged(enabled)
		if chips then return end -- page definitions are always groups in chip mode
		self.paged = enabled == true and #pages > 1
		if self.rememberPage and #pages > 1 and window.dropdownModes[self.id] ~= self.paged then
			window.dropdownModes[self.id] = self.paged
			window.SaveManager:changed()
		end
		if self.panel and self.panel.Parent then self:open() end
	end

	local Box, TextButton, Arrow = renderer.mount(UI, Control, section, options)

	function Control:set(value, silent)
		if self.readOnly then return false end
		if not multi and type(value)=="table" then value=value[1] or "" end
		validateSelection(value)
		if multi then
			local result,wanted = {},{}
			for _,item in ipairs(value) do wanted[item]=true end
			for _,item in ipairs(values) do
				if wanted[item] then table.insert(result,item) end
			end
			value = result
			TextButton.Text = #value > 0 and table.concat(value, ", ") or "Select"
		else
			if options.searchAll and membership[value] then
				-- Browsing another page does not change the selection. Restore both
				-- independently, even if the dropdown was created after the load.
				if window.restoring or silent then
					self.page = rememberedPage() or membership[value]
				else
					self.page = membership[value]
					if self.rememberPage then window.dropdownPages[self.id] = self.page end
				end
			end
			TextButton.Text = value ~= "" and value or options.placeholder or "Select"
		end
		if not silent and seconds>0 then UI.Motion:pulse(TextButton.Parent, 0.96) end
		self:commit(value,silent)
		if self.refreshList and self.panel and self.panel.Parent then self.refreshList() end
	end
	function Control:getValue()
		return multi and table.clone(self.value) or self.value
	end
	Control:set(initial, true)

	-- A scale entered by hand remains selectable alongside the fixed presets.
	-- Replace the transient row before opening a new menu, never while clicking it.
	local extra
	function Control:open()
		if self.readOnly then return false end
		if currentChoice then
			local current=currentChoice()
			if extra then
				table.remove(values)
				membership[extra],normalized[extra],extra=nil,nil,nil
			end
			if not membership[current] then
				add({current},1)
				extra=current
			end
		end
		local depth = section.depth
		if renderer.open then
			return renderer.open({window=window,control=self,anchor=Box,arrow=Arrow,depth=depth,
				options=options,values=table.clone(values),multi=multi,popup=Popup})
		end
		local paging = self.paged
		local searchable = options.search == true or (not chips and (paging or #values > 7))
		if (id==23 or id==24) and not searchable and not chips and #values>0 then
			local view=require(script.Parent.Parent.Views.Menu)
			local panel,refresh=view.menu(window,Box,Arrow,depth,values,function() return self.value end,function(item)
				if not multi then self:set(item) return end
				local selected=self:getValue()
				local i=table.find(selected,item)
				if i then table.remove(selected,i) else table.insert(selected,item) end
				self:set(selected)
			end,nil,multi,self.animation,Theme,nil,id==24)
			self.panel,self.refreshList=panel,refresh
			panel.Destroying:Connect(function()
				if self.panel==panel then self.panel,self.refreshList=nil,nil end
			end)
			return panel
		end
		local inset = paging and 32 or 0
		local header = searchable and 46 or 7
		local top = header + inset
		local width = chips and 254 or (searchable and 230 or 174)
		if n and not chips and not paging then
			width = math.clamp(math.round(Box.AbsoluteSize.X/window.scale.Scale),176,290)
		end
		local usable = width-16
		local Panel = Popup.open(window, Box, width, top+36, depth, "Window",nil,self.animation)
		self.panel = Panel
		UI.Motion:play(Arrow,seconds,{Rotation=180},Effects.curve(self.animation))
		Panel.Destroying:Connect(function()
			if self.panel~=Panel then return end
			self.panel,self.refreshList = nil,nil
			if Arrow.Parent then UI.Motion:play(Arrow,seconds,{Rotation=0},Effects.curve(self.animation)) end
		end)
		local Search, clear
		if searchable then
			local bar = UI:box(Panel, "SearchBar", 8, 8, usable, 31, "Control", 8)
			local focus = UI:outline(bar, "PrimaryColor")
			focus.Transparency = 1
			icon(UI, bar, "search", "Muted").Position = UDim2.fromOffset(16, 15)
			Search = UI:text(bar, "Search", "", 31, 0, usable-62, 31, "PrimaryTextColor", false, nil, "TextBox", "Menu items")
			Search.PlaceholderText = options.searchAll and "Search all pages" or "Search options"
			Search.TextTruncate = Enum.TextTruncate.None
			Theme:bind(Search, {PlaceholderColor3 = "Muted"})
			clear = UI:box(bar, "Clear", usable-31, 0, 31, 31, nil, nil, "TextButton")
			icon(UI, clear, "close", "SecondaryTextColor")
			clear.Visible = false
			Search.Focused:Connect(function() UI.Motion:play(focus, 0.14, {Transparency = 0.42}) end)
			Search.FocusLost:Connect(function() UI.Motion:play(focus, 0.14, {Transparency = 1}) end)
			clear.Activated:Connect(function() Search.Text = "" end)
		end
		local List = UI:box(nil,"List",8,top,usable,28,nil,nil,"ScrollingFrame")
		Theme:bind(List,{ScrollBarImageColor3="Muted"})
		local None = UI:text(List,"Empty","No matches",6,0,usable-12,28)
		local buttons,tabs,headers = {},{},{}
		if chips then
			for i,page in ipairs(pages) do
				headers[i] = UI:caption(List,"Group"..i,page.text or ("Group "..i),3,0,usable-6,25,"Muted",false,nil,"Section titles")
			end
		end
		-- Page and search changes reuse rows. Unvisited choices need no instances
		-- or input listeners until they actually appear in the list.
		local createItem
		-- Fixed-height lists use one viewport plus two guard rows. Chip groups wrap,
		-- so their geometry is measured independently below.
		local pooled = not chips and #values > 32
		local matches, selected = {}, {}
		local function paint(entry, item)
			local active = selected[item]==true or self.value==item
			local button = entry.button
			if entry.active~=active then
				local animate = entry.active~=nil
				entry.active = active
				Theme:bind(entry.text,{TextColor3=active and "PrimaryColor" or "SecondaryTextColor"},animate and 0.14 or 0)
				if chips then
					Theme:bind(entry.stroke,{Color=active and "PrimaryColor" or "Inactive"},animate and 0.14 or 0)
					if animate and seconds>0 then UI.Motion:pulse(button,0.93) end
				else
					local property = entry.geometric and "BackgroundTransparency" or "TextTransparency"
					entry.fade = UI.Motion:play(entry.check,animate and seconds or 0,{[property]=active and 0 or 1})
					if entry.back then entry.back.Visible=active end
					if active and animate and seconds>0 then UI.Motion:pulse(entry.check,0.6) end
				end
			end
		end
		local first
		local function scrollRows(force)
			if not pooled or self.panel ~= Panel or not Panel.Parent then return end
			local unit = 28 * window.scale.Scale * Panel.Reveal.Scale
			local start = math.clamp(math.floor(List.CanvasPosition.Y / math.max(unit, 1)), 0, math.max(0, #matches - 8))
			if start == first and not force then return end
			first = start
			for slot = 1, 8 do
				local item = matches[start + slot]
				local entry = buttons[slot]
				if not item then
					if entry then entry.button.Visible = false end
					continue
				end
				if not entry then
					entry = createItem(item)
					buttons[slot] = entry
				elseif entry.item ~= item then
					entry.item, entry.active = item, nil
					entry.button.Name, entry.text.Text = item, item
					entry.button.BackgroundTransparency = 1
					if entry.fade then entry.fade:Cancel() entry.fade = nil end
				end
				entry.button.Position = UDim2.fromOffset(0, (start + slot - 1) * 28)
				entry.button.Visible = true
				paint(entry, item)
			end
		end
		local function update()
			if self.panel ~= Panel or not Panel.Parent then return end
			for _, header in pairs(headers) do header.Parent.Visible = false end
			local x,y,group = 2,0,nil
			local query = Search and Search.Text:lower():match("^%s*(.-)%s*$") or ""
			table.clear(matches)
			table.clear(selected)
			if multi then for _,item in ipairs(self.value) do selected[item]=true end end
			for i,item in ipairs(values) do
				local onPage = not paging or membership[item] == self.page or (options.searchAll and query ~= "")
				local visible = onPage and normalized[item]:find(query,1,true) ~= nil
				if pooled then
					if visible then table.insert(matches,item) y += 28 end
					continue
				end
				local entry = buttons[i]
				if not entry and not visible then continue end
				if not entry then
					entry = createItem(item)
					buttons[i] = entry
				end
				paint(entry,item)
				local button=entry.button
				button.Visible = visible == true
				if visible then
					if chips then
						if group~=membership[item] then
							if group then y+=36 end
							group,x=membership[item],2
							if headers[group] then
								headers[group].Parent.Visible = true
								headers[group].Parent.Position = UDim2.fromOffset(3, y)
								y += 29
							end
						end
						if x+entry.w>usable-4 then x,y=2,y+31 end
						button.Position = UDim2.fromOffset(x,y)
						x+=entry.w+6
					else
						button.Position = UDim2.fromOffset(0,y)
						y+=28
					end
				end
			end
			if chips and group then y+=29 end
			for i, tab in ipairs(tabs) do
				local active = i == self.page
				Theme:bind(tab, {
					BackgroundColor3 = active and "TabOnColor" or "Section",
					TextColor3 = active and "PrimaryTextColor" or "SecondaryTextColor",
				}, 0.14)
			end
			None.Visible = y == 0
			local shown = math.clamp(y, 28, chips and 310 or 168)
			List.Size = UDim2.fromOffset(usable,shown)
			List.ClipsDescendants = true
			List.ScrollBarThickness = y>shown and 2 or 0
			List.CanvasSize = UDim2.fromOffset(0,y)
			scrollRows(true)
			if not List.Parent then List.Parent = Panel end
			Popup.place(window,Panel,Box,width,top+8+shown)
		end
		self.refreshList = update
		if paging then
			local arrows = #pages > 3
			local perRow = math.min(#pages, 3)
			local rightArrow = width - 31
			local width = math.floor((usable - (arrows and 52 or 0) + 4) / perRow)
			local Strip = UI:box(Panel, "Pages", arrows and 34 or 8, header, perRow*width-4, 26, nil, nil, "ScrollingFrame")
			Strip.ScrollingDirection = Enum.ScrollingDirection.X
			Strip.CanvasSize = UDim2.fromOffset(#pages*width-4, 0)
			Strip.ClipsDescendants = true
			local function reveal()
				local first = math.clamp(self.page-2, 0, #pages-perRow)
				Strip.CanvasPosition = Vector2.new(first * width * window.scale.Scale * Panel.Reveal.Scale, 0)
			end
			self.refreshList = function() reveal() update() end
			Panel.Reveal:GetPropertyChangedSignal("Scale"):Connect(reveal)
			local function choose(page)
				local shift = page > self.page and 8 or -8
				self.page = page
				if self.rememberPage and window.dropdownPages[self.id] ~= page then
					window.dropdownPages[self.id] = page
					window.SaveManager:changed()
				end
				List.Position = UDim2.fromOffset(8+shift,top)
				UI.Motion:play(List,seconds,{Position=UDim2.fromOffset(8,top)},Effects.curve(self.animation))
				Search.Text = ""
				List.CanvasPosition = Vector2.zero
				reveal()
				update()
			end
			if arrows then
				for _, step in ipairs({-1,1}) do
					local nextPage = step == 1
					local button = UI:box(Panel, nextPage and "NextPage" or "PreviousPage", nextPage and rightArrow or 8, header, 23, 25, "Section", 4, "TextButton")
					icon(UI,button,"chevron","SecondaryTextColor").Rotation = nextPage and -90 or 90
					UI:hover(button,button)
					button.Activated:Connect(function() choose((self.page-1+step)%#pages+1) end)
				end
			end
			for i, page in ipairs(pages) do
				local name = page.text or ("Page " .. i)
				local Tab = UI:text(Strip, "Page" .. i, name, (i-1)*width, 0, width-4, 25, "SecondaryTextColor", true, 11, "TextButton", "Tabs")
				Tab.BackgroundTransparency = 0
				UI:make("UICorner", Tab, {CornerRadius = UDim.new(0, 5)})
				UI:hover(Tab, Tab)
				tabs[i] = Tab
				Tab.Activated:Connect(function() choose(i) end)
			end
			reveal()
		end
		-- Measure in the active menu font. Coalesce changes after font loads and
		-- divide by the rendered scale, including the popup's reveal animation.
		local queued = false
		local function reflow()
			if queued then return end
			queued = true
			task.defer(function()
				queued = false
				if self.panel ~= Panel or not Panel.Parent or List.AbsoluteSize.X <= 0 then return end
				local scale = List.AbsoluteSize.X / usable
				local changed = false
				for _, entry in ipairs(buttons) do
					local pixels = entry.measure.AbsoluteSize.X
					if pixels > 0 then
						local w = math.clamp(math.ceil(pixels / scale) + 22, 48, usable - 8)
						if math.abs(w - entry.w) > 1 then
							entry.w, changed = w, true
							entry.button.Size = UDim2.fromOffset(w, 25)
						end
					end
				end
				if changed then update() end
			end)
		end
		createItem = function(item)
			local w = chips and math.clamp(22 + (utf8.len(item) or #item) * 7, 48, usable - 8) or usable-3
			local Button = UI:box(List,item,0,0,w,chips and 25 or 28,"Selected",6,"TextButton")
			Button.BackgroundTransparency = 1
			local Label = UI:caption(Button,"TextLabel",item,chips and 4 or 27,0,UI:span(chips and 8 or 31),chips and 25 or 28,nil,chips,Button,"Menu items")
			local entry = {button=Button,text=Label,w=w,item=item}
			if chips then
				entry.stroke = UI:outline(Button)
				local measure = UI:text(List, "Measure", item, 0, 0, 0, 25, nil, false, nil, nil, "Menu items", false, true)
				measure.Visible, measure.TextTruncate = false, Enum.TextTruncate.None
				measure.AutomaticSize = Enum.AutomaticSize.X
				entry.measure = measure
				measure:GetPropertyChangedSignal("AbsoluteSize"):Connect(reflow)
			else
				if n==2 or n==3 or n==4 or n==5 or n==8 then
					entry.geometric=true
					local w,h=8,8
					if n==5 then w,h=3,18 elseif n==4 then w,h=12,2 end
					local check=UI:box(Button,"Check",14,14,w,h,"PrimaryColor",n==3 and 8 or 2)
					check.AnchorPoint=Vector2.new(0.5,0.5)
					if n==8 then check.Rotation=45 end
					if n==2 or n==3 then
						UI:outline(UI:box(Button,"Well",7,7,14,14,nil,n==3 and 8 or 3),"Muted")
					end
					entry.check=check
				else
					entry.check = UI:text(Button,"Check",n==6 and "+" or n==7 and "›" or "✓",4,0,20,28,"PrimaryColor",true,14)
				end
				if n==1 or n==3 or n==6 then
					entry.back=UI:box(Button,"SelectedRow",0,1,UI:span(),26,"TabOnColor",n==3 and 13 or 4)
					entry.back.ZIndex=0
				end
			end
			Button.MouseEnter:Connect(function() UI.Motion:play(Button,0.12,{BackgroundTransparency=0.36}) end)
			Button.MouseLeave:Connect(function() UI.Motion:play(Button,0.14,{BackgroundTransparency=1}) end)
			if pooled then
				Button.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
						entry.pressed = entry.item
					end
				end)
			end
			Button.Activated:Connect(function(input)
				local item = entry.item
				if pooled and input and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1)
					and entry.pressed and entry.pressed ~= item then return end
				if not multi then
					self:set(item)
					Popup.close(window, depth)
					return
				end
				local new = self:getValue()
				local index = table.find(new, item)
				if index then table.remove(new, index) else table.insert(new, item) end
				self:set(new)
			end)
			return entry
		end
		if Search then
			Search:GetPropertyChangedSignal("Text"):Connect(function()
				clear.Visible = Search.Text ~= ""
				List.CanvasPosition = Vector2.zero
				update()
			end)
		end
		if pooled then
			List:GetPropertyChangedSignal("CanvasPosition"):Connect(scrollRows)
			Panel.Reveal:GetPropertyChangedSignal("Scale"):Connect(scrollRows)
		end
		update()
		if chips then reflow() end
		-- Glide in from the trigger edge. Position changes during paging
		-- replace this tween instead of scheduling delayed row callbacks.
		if seconds>0 then
			local direction = Panel.AnchorPoint.Y>0.5 and 1 or -1
			List.Position = UDim2.fromOffset(8,top+direction*6)
			UI.Motion:play(List,seconds,{Position=UDim2.fromOffset(8,top)},Effects.curve(self.animation))
		end
	end
	Box.Activated:Connect(function() Control:open() end)
	return Control
end

return Dropdown
