-- A page filter changes layout only. It never mutates a control or builds another page.
local PageFilter={}
local offset=UDim2.fromOffset
local icon=require(script.Parent.Icons)
local aliases={Checkbox="toggle",Switch="toggle",Button="action",Disclosure="action",
	ColorPicker="color picker colour",RangeSlider="range slider",Input="text field",Dropdown="select",Keybind="shortcut"}
PageFilter.aliases=aliases

function PageFilter.element(control)
	if control.kind=="Toggle" then return control.style end
	if control.kind=="Action" then return control.isButton and "Button" or "Disclosure" end
	if control.kind=="Buttons" then return "Button" end
	return control.kind
end

function PageFilter.label(kind)
	return (kind:gsub("(%l)(%u)","%1 %2"))
end

-- Both pickers accept a single name or a list. No selection means all types.
-- Copy the input so later edits to a caller's table cannot change a live filter.
function PageFilter.selection(value)
	if value==nil then return nil end
	if type(value)=="string" then value={value} end
	assert(type(value)=="table","Expected an element name or an array of names")
	local result,seen,total={},{},0
	for key,name in pairs(value) do
		assert(type(key)=="number" and key%1==0 and key>=1 and key<=#value,"Expected an array of names")
		assert(type(name)=="string" and name:find("%S"),"Expected an element name")
		total+=1
		if not seen[name] then table.insert(result,name) seen[name]=true end
	end
	assert(total==#value,"Expected a dense array of names")
	return #result>0 and result or nil
end

function PageFilter.toggle(selected,kind)
	if not kind then return nil end
	local nextTypes=selected and table.clone(selected) or {}
	local i=table.find(nextTypes,kind)
	if i then table.remove(nextTypes,i) else table.insert(nextTypes,kind) end
	return #nextTypes>0 and nextTypes or nil
end

function PageFilter.includes(selected,kind)
	if not kind then return selected==nil end
	return selected~=nil and table.find(selected,kind)~=nil
end

function PageFilter.summary(selected)
	if not selected then return "All types" end
	return #selected==1 and PageFilter.label(selected[1]) or #selected.." types"
end

-- Match the row itself. A section called "Sliders" must not make its buttons match "slider".
local function matches(filter,control)
	local kind=PageFilter.element(control)
	if kind=="Divider" or (filter.elements and not table.find(filter.elements,kind)) then return false end
	if #filter.words==0 then return true end
	local text=control.searchText or control.text
	local words=(text.." "..kind.." "..PageFilter.label(kind).." "..(aliases[kind] or "")):lower()
	for _,word in ipairs(filter.words) do
		if not words:find(word,1,true) then return false end
	end
	return true
end

function PageFilter.row(filter,control)
	if not control.buttons then return not filter or matches(filter,control) end
	for _,child in ipairs(control.buttons) do
		child.root.Visible=not filter or matches(filter,child)
	end
	return control:layoutButtons()
end

function PageFilter.attach(w,Popup)
	local ui=w.UI
	local host=ui:box(w.root,"PageFilter",0,0,0,37)
	host.ZIndex=6
	w.pageFilterHost=host
	local trigger=ui:box(host,"Filter",ui:span(78),5,78,27,"Control",6,"TextButton")
	ui:hover(trigger,trigger)
	ui:text(trigger,"Label","Filter",25,0,47,27,"SecondaryTextColor",true,13,nil,"Buttons",true)
	for i=0,2 do ui:box(trigger,"Line",10+i*2,9+i*4,13-i*4,2,"SecondaryTextColor",1) end
	local bar=ui:box(host,"Bar",0,4,ui:span(),29,"Control",7,"CanvasGroup")
	ui:outline(bar,"PrimaryColor").Transparency=.54
	bar.Visible=false
	local query=ui:text(bar,"Query","",9,0,ui:span(157),29,"PrimaryTextColor",false,13,"TextBox",nil,false,true)
	query.PlaceholderText="Filter elements…"
	query.TextTruncate=Enum.TextTruncate.None
	ui.Theme:bind(query,{PlaceholderColor3="Muted"})
	local types=ui:box(bar,"Element",ui:span(145),2,114,25,"Section",5,"TextButton")
	local label=ui:text(types,"Summary","All types",5,0,86,25,"SecondaryTextColor",true,12,nil,"Buttons",true)
	icon(ui,types,"chevron","SecondaryTextColor").Position=offset(101,12)
	local clear=ui:box(bar,"Clear",ui:span(29),1,27,27,nil,5,"TextButton")
	icon(ui,clear,"close","SecondaryTextColor")
	ui:hover(clear,clear)
	local changing=false
	local closing,revision,transition=false,0,nil
	-- A direct write with motion off does not stop a tween already in flight.
	local function interrupt()
		revision+=1
		if transition then transition:Cancel() transition=nil end
	end
	local function scrollTo(saved)
		w.content.CanvasPosition=saved and saved.root or Vector2.zero
		for i,pane in ipairs(w.active.panes or {}) do pane.CanvasPosition=saved and saved[i] or Vector2.zero end
	end
	function w:updatePageFilter()
		local open=self.pageFilterOpen==true or closing
		local show=self.header.search and self.active.columns~=nil and not self.active.layout
		host.Visible=show and (self.pageCaptionVisible or self.inlineTabs or self.sideToolbar or not self.header.showTopBar or open)
		if self.inlineTabs then self.dockUI.tabs.Visible=not open end
		trigger.Visible=not open
		bar.Visible=open==true
		self.breadcrumb.Visible=self.pageCaptionVisible and not open and self.inlineCaptionWidth~=0
		self.breadcrumb.Size=offset(self.inlineCaptionWidth or math.max(0,host.Size.X.Offset-(show and 86 or 0)),37)
	end
	function w:clearPageFilter()
		if not self.pageFilterOpen then return end
		local saved=self.pageFilterScroll
		interrupt()
		local token=revision
		closing=self.pageCaptionVisible and ui.Motion:duration(.14)>0
		self.pageFilter,self.pageFilterOpen,self.pageFilterScroll=nil,false,nil
		bar.Interactable=false
		query:ReleaseFocus(false)
		Popup.close(self,1,true)
		self:refreshDock()
		scrollTo(saved)
		local function finish()
			if token~=revision or not host.Parent then return end
			closing=false
			transition=nil
			query.Text=""
			self:updatePageFilter()
		end
		if not closing then finish() return end
		transition=ui.Motion:play(bar,.14,{GroupTransparency=1,Position=offset(0,-2)},Enum.EasingStyle.Sine)
		if transition then transition.Completed:Once(finish) else finish() end
	end
	local function apply(text,elements,keepMenu)
		local self=w
		assert(type(text)=="string","Expected filter text")
		if not self.header.search or not self.active or self.active.layout or self.pageBuild then return end
		if self.searchExpanded then self.closeSearch() end
		if not keepMenu then Popup.close(self,1,true) end
		local first=not self.pageFilterOpen
		if first then
			interrupt()
			if not closing then
				bar.GroupTransparency=1
				bar.Position=offset(0,-2)
			end
			closing=false
			bar.Interactable=true
			transition=ui.Motion:play(bar,.16,{GroupTransparency=0,Position=offset(0,4)})
			self.pageFilterOpen=true
			self.pageFilterScroll={root=self.content.CanvasPosition}
			for i,pane in ipairs(self.active.panes or {}) do self.pageFilterScroll[i]=pane.CanvasPosition end
		end
		changing=true
		if query.Text~=text then query.Text=text end
		changing=false
		local words={}
		for word in text:lower():gmatch("%S+") do table.insert(words,word) end
		self.pageFilter=(elements or #words>0) and {elements=elements,element=elements and #elements==1 and elements[1] or nil,words=words} or nil
		label.Text=PageFilter.summary(elements)
		if first then self:refreshDock() else self:layout() end
		scrollTo(not self.pageFilter and self.pageFilterScroll or nil)
	end
	function w:filterPage(text,element)
		apply(text,PageFilter.selection(element))
	end
	function w:openPageFilter(text,element)
		self:filterPage(text or "",element)
		if self.pageFilterOpen then query:CaptureFocus() end
	end
	query:GetPropertyChangedSignal("Text"):Connect(function()
		if not changing and w.pageFilterOpen and host.Parent then apply(query.Text,w.pageFilter and w.pageFilter.elements) end
	end)
	trigger.Activated:Connect(function() w:openPageFilter() end)
	clear.Activated:Connect(function() w:clearPageFilter() end)
	types.Activated:Connect(function()
		if not w.pageFilterOpen then return end
		local seen,kinds={},{"All types"}
		for _,column in ipairs(w.active.columns) do
			for _,section in ipairs(column) do
				for _,control in ipairs(section.rows) do
					local kind=PageFilter.element(control)
					if kind~="Divider" and not seen[kind] then seen[kind]=true table.insert(kinds,kind) end
				end
			end
		end
		local selected=w.pageFilter and w.pageFilter.elements
		-- A type transferred from global search must also be removable on an empty page.
		for _,kind in ipairs(selected or {}) do
			if not seen[kind] then table.insert(kinds,kind) end
		end
		table.sort(kinds)
		local h=math.min(#kinds*29,203)
		local menu=Popup.open(w,types,184,h+47,1)
		local scroll=ui:box(menu,"Options",6,6,172,h,nil,nil,"ScrollingFrame")
		scroll.ScrollBarThickness=2
		scroll.CanvasSize=offset(0,#kinds*29)
		local rows={}
		local function paint()
			for _,row in ipairs(rows) do
				local active=PageFilter.includes(selected,row.kind)
				row.mark.Visible=active
				ui.Motion:play(row.button,.1,{BackgroundTransparency=active and .82 or 1})
				ui.Theme:bind(row.label,{TextColor3=active and "PrimaryColor" or "SecondaryTextColor"},.1)
			end
		end
		for i,name in ipairs(kinds) do
			local kind=if name=="All types" then nil else name
			local b=ui:box(scroll,name,0,(i-1)*29,168,27,"PrimaryColor",5,"TextButton")
			b.BackgroundTransparency=1
			local mark=icon(ui,b,"check","PrimaryColor")
			mark.Position=offset(152,13)
			rows[i]={button=b,kind=kind,mark=mark,
				label=ui:text(b,"Title",PageFilter.label(name),9,0,130,27,"SecondaryTextColor",false,13,nil,"Menu items",true)}
			ui:hover(b,b)
			b.Activated:Connect(function()
				if not w.pageFilterOpen or w.overlays[1]~=menu.Parent then return end
				selected=PageFilter.toggle(selected,kind)
				apply(query.Text,selected,true)
				paint()
			end)
		end
		paint()
		local done=ui:box(menu,"Done",6,h+11,172,29,"Control",6,"TextButton")
		ui:text(done,"Label","Done",0,0,172,29,"PrimaryColor",true,13,nil,"Buttons")
		ui:hover(done,done)
		done.Activated:Connect(function() Popup.close(w,1) end)
	end)
end
return PageFilter
