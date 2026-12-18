-- Window-local search drawer. Share one index across scope changes and recycle result rows.
-- Reading the index must never run a deferred builder or apply a control value.
local Search={}
local icon=require(script.Parent.Parent.Modules.Icons)
local Popup=require(script.Parent.Popup)
local offset=UDim2.fromOffset
local width,height,maxRows=326,50,10
local scopes={"All","Controls","Pages","Profiles"}
local PageFilter=require(script.Parent.Parent.Modules.PageFilter)
local aliases=PageFilter.aliases
local hints={
	General="keybind shortcut watermark notification theme scale animation",
	Typography="font family size weight style text", Colors="theme palette accent",
	Backgrounds="transparency opacity background", Motion="animation speed easing",
	["Layout & style"]="layout design dock sidebar font section titles preset buttons rows column layout only full preset",
	Header="title search config subtab sidebar grouped category badge initials footer indent profile fade height width full user icon name labels top bar",
	Spacing="individual element control padding gap margins left right top bottom", ["Color picker"]="color picker order",
}

local displayName=PageFilter.label

local function index(w)
	-- Compute the display label once per distinct kind. Keep the cache local so
	-- rebuilt pages, renamed controls and unloaded windows retain no stale state.
	local entries,names={},{}
	for i,tab in ipairs(w.searchData or {}) do
		local function scan(name,group)
			local path=tab.name..(name and " / "..name or "")
			local page=tab.direct or tab.subpages and tab.subpages[name] or w.builtViews[tab.name..(name and "/"..name or "")]
			local current=w.activeIndex==i and (not name or w.headerPage.item==name)
			local function add(label,kind,section,control,more,profile)
				-- Recheck every input used to build the searchable text. Keep the
				-- cache on the row so retired controls can be collected immediately.
				-- A button group has several labels per row and is indexed individually.
				local row=control and not control.buttons and control
				local heading=section and section.text
				local tabName=control and control.tab
				local doc=row and row.searchDocument
				local entry=doc and doc.entry
				if not entry or entry.title~=label or entry.element~=kind or doc.more~=more
					or doc.path~=path or doc.group~=group or doc.heading~=heading or doc.tabName~=tabName
					or entry.section~=section or entry.tab~=i or entry.page~=name or entry.current~=current then
					local location=path
					if heading then location..=" / "..heading end
					if tabName then location..=" / "..tabName end
					local typeName=names[kind] or displayName(kind)
					names[kind]=typeName
					local sub=location.."  ·  "..typeName
					local words=(label.." "..sub.." "..kind.." "..(group or "").." "..(more or "").." "..(aliases[kind] or "")):lower()
					entry={title=label,detail=sub,words=words,key=label:lower(),current=current,
						location=location,typeName=typeName,element=control and kind or nil,
						scope=profile and "Profiles" or control and "Controls" or "Pages",
						tab=i,page=name,section=section,control=control,profile=profile}
					if row then
						row.searchDocument={entry=entry,more=more,path=path,group=group,heading=heading,tabName=tabName}
					end
				end
				table.insert(entries,entry)
			end
			local terms=page and page.searchTerms or ""
			if tab.name=="Settings" then terms=terms.." "..(hints[name] or "") end
			add(name or tab.name,"Page",nil,nil,terms)
			if tab.profiles then
				for _,profile in ipairs(w.SaveManager:list(true)) do add(profile.name,"Profile",nil,nil,"config",profile.name) end
			end
			for _,column in ipairs(page and (page.previewIndex or page.columns) or {}) do
				for _,section in ipairs(column) do
					for _,c in ipairs(section.rows) do
						if c.kind~="Divider" then
							if c.buttons and #c.buttons>0 then
								for _,b in ipairs(c.buttons) do add(b.text,"Button",section,c) end
							else
								add(c.text,PageFilter.element(c),section,c,c.searchText)
							end
						end
					end
				end
			end
		end
		if tab.groups then
			for _,g in ipairs(tab.groups) do for _,name in ipairs(g.items) do scan(name,g.name) end end
		else scan(nil,nil) end
	end
	return entries
end

local function match(entries,query,scope,elements,currentPage)
	local terms={}
	query=query:lower():match("^%s*(.-)%s*$")
	for word in query:gmatch("%S+") do table.insert(terms,word) end
	local groups={{},{},{},{},{},{}}
	for _,entry in ipairs(entries) do
		if scope and scope~="All" and entry.scope~=scope then continue end
		if elements and not table.find(elements,entry.element) then continue end
		if currentPage and not entry.current then continue end
		local ok=true
		for _,word in ipairs(terms) do
			if not entry.words:find(word,1,true) then ok=false break end
		end
		if ok then
			local rank=entry.key==query and 1 or entry.key:find(query,1,true) and 2 or 3
			table.insert(groups[rank+(entry.current and 0 or 3)],entry)
		end
	end
	local result={}
	-- Do not expose cached records through findControls or searchResults.
	for _,group in ipairs(groups) do
		for _,item in ipairs(group) do table.insert(result,table.clone(item)) end
	end
	return result
end

local function readFilters(options)
	assert(type(options)=="table","Expected search filters")
	assert(options.elements==nil or options.element==nil,"Use element or elements, not both")
	local elements=PageFilter.selection(if options.elements~=nil then options.elements else options.element)
	assert(options.currentPage==nil or type(options.currentPage)=="boolean","Expected a boolean currentPage")
	return elements,options.currentPage==true
end

-- Reveal the owning section without running a button or enabling a disabled branch.
local function reveal(w,entry)
	local section,c=entry.section,entry.control
	if c and c.retired then
		c = w.Flags[c.id]
		if not c then return end
		section = c.owner
	end
	local node
	if entry.profile then
		local list=w.active.root:FindFirstChild("List")
		node=list and list:FindFirstChild(entry.profile)
	elseif c then
		local parent=c.parentToggle
		while parent do
			if not parent.value then c=parent end
			parent=parent.parentToggle
		end
		if c.tab and c.tab~=section.selectedTab then section:selectTab(c.tab) end
		node=c.root
	end
	if not node or not node.Parent then return end
	local scroll=section and section.root.Parent or w.content
	if not scroll:IsA("ScrollingFrame") then scroll=w.content end
	local y=node.Position.Y.Offset+(section and section.root.Position.Y.Offset or node.Parent.Position.Y.Offset)
	local maximum=math.max(0,scroll.CanvasSize.Y.Offset-scroll.Size.Y.Offset)
	scroll.CanvasPosition=Vector2.new(0,math.clamp(y-54,0,maximum)*w.scale.Scale)
	local mark=w.UI:outline(node,"PrimaryColor")
	mark.Name="SearchHighlight"
	mark.Transparency=.12
	task.delay(.32,function()
		if not mark.Parent then return end
		w.UI.Motion:play(mark,.6,{Transparency=1})
		task.delay(.62*(w.UI.Motion.speedFactor or 1),function() mark:Destroy() end)
	end)
end

function Search.create(w,bar)
	local ui,motion=w.UI,w.UI.Motion
	PageFilter.attach(w,Popup)
	local slot=ui:box(bar,"SearchSlot",0,5,30,26)
	local trigger=ui:box(slot,"Field",0,0,30,26,"Control",8,"TextButton")
	icon(ui,trigger,"search","SecondaryTextColor")
	ui:hover(trigger,trigger)
	local layer=ui:box(w.root,"SearchOverlay",0,0,1,1)
	layer.Size=UDim2.fromScale(1,1)
	layer.ZIndex=75 layer.Visible=false
	local outside=ui:box(layer,"Dismiss",-5000,-5000,10000,10000,nil,nil,"TextButton")
	local dim=ui:box(layer,"Dim",0,0,1,1,"Shadow",12)
	dim.Size=UDim2.fromScale(1,1)
	-- The drawer shares the window's UIScale, including on compact viewports.
	local panel=ui:box(layer,"Panel",0,0,width,1,"Window",10,"CanvasGroup")
	panel.Active=true
	local target=UDim2.new(1,-9,0,9)
	panel.AnchorPoint=Vector2.new(1,0)
	panel.Position=target
	panel.ZIndex=3
	ui.surfaces:attach(panel,"popups",18)
	ui:outline(panel,"Line")
	ui:text(panel,"Heading","Search",16,6,123,30,"PrimaryTextColor",false,16,nil,"Window title")
	local count=ui:text(panel,"Count","",141,6,131,30,"Muted",false,12,nil,"Values")
	count.TextXAlignment=Enum.TextXAlignment.Right
	local esc=ui:box(panel,"Close",284,7,28,28,nil,6,"TextButton")
	icon(ui,esc,"close","SecondaryTextColor")
	ui:hover(esc,esc)
	local field=ui:box(panel,"Query",14,43,width-28,34,"Control",7)
	ui:outline(field,"PrimaryColor").Transparency=.42
	local lens=icon(ui,field,"search","PrimaryColor")
	lens.Position=offset(18,17)
	local query=ui:text(field,"Search","",35,0,width-73,34,"PrimaryTextColor",false,14,"TextBox",nil,false,true)
	query.PlaceholderText="Find anything in this window"
	query.TextTruncate=Enum.TextTruncate.None
	ui.Theme:bind(query,{PlaceholderColor3="Muted"})
	local strip=ui:box(panel,"Scopes",14,84,width-28,31)
	ui:box(strip,"Rule",0,30,width-28,1,"Line")
	local underline=ui:box(strip,"Active",0,29,48,2,"PrimaryColor",1)
	local labels={}
	local filters=ui:box(panel,"Filters",14,123,width-28,29)
	local typeButton=ui:box(filters,"Element",0,0,178,29,"Control",6,"TextButton")
	ui:hover(typeButton,typeButton)
	local typeTitle=ui:text(typeButton,"Label","All types",11,0,137,29,"SecondaryTextColor",false,13,nil,"Buttons")
	local arrow=icon(ui,typeButton,"chevron","SecondaryTextColor")
	arrow.Position=offset(160,14)
	local pageButton=ui:box(filters,"CurrentPage",186,0,112,29,"PrimaryColor",6,"TextButton")
	ui:text(pageButton,"Label","Filter page",6,0,100,29,"PrimaryColor",true,13,nil,"Buttons",true)
	pageButton.BackgroundTransparency=.84
	ui:hover(pageButton,pageButton)
	local choices=ui:box(panel,"Types",14,160,width-28,1,"Control",6,"ScrollingFrame")
	choices.Visible=false
	local done=ui:box(panel,"Done",14,0,width-28,29,"Control",6,"TextButton")
	done.Visible=false
	ui:text(done,"Label","Done",0,0,width-28,29,"PrimaryColor",true,13,nil,"Buttons")
	ui:hover(done,done)
	choices.ScrollBarThickness=2
	ui.Theme:bind(choices,{ScrollBarImageColor3="Muted"})
	local list=ui:box(panel,"Results",9,123,width-18,1,nil,nil,"ScrollingFrame")
	list.ScrollBarThickness=2
	ui.Theme:bind(list,{ScrollBarImageColor3="Muted"})
	local empty=ui:text(list,"Empty","",0,22,width-18,26,"SecondaryTextColor",true,13)
	local hint=ui:text(list,"Hint","",0,48,width-18,24,"Muted",true,12,nil,"Values")
	local entries,results,pool={},{},{}
	local selected,visible,scope=1,1,"All"
	local elements,currentPage=nil,false
	local typeRows,typeIndex,typeCount={},1,0
	local fit
	local filteredText
	local function hideTypes()
		done.Visible=false
		if choices.Visible then
			choices.Visible=false
			motion:play(arrow,.14,{Rotation=0})
		end
		list.Visible=true
	end
	local function paint()
		if not w.searchExpanded or not layer.Parent then return end
		local start=math.floor(list.CanvasPosition.Y/math.max(1,w.scale.Scale*height))
		for n,row in ipairs(pool) do
			local i=start+n
			local entry=results[i]
			row.index=i row.button.Visible=entry~=nil
			if not entry then continue end
			local active=i==selected
			row.button.Position=offset(1,(i-1)*height+1)
			row.button.BackgroundTransparency=active and .82 or 1
			if row.entry~=entry then
				row.entry=entry
				row.title.Text=entry.title
				row.path.Text=entry.scope=="Pages" and not entry.page and "Top-level tab" or entry.location
				row.kind.Text=entry.typeName
			end
		end
	end
	local function filter(keepTypes)
		if not layer.Parent or not w.searchExpanded then return end
		if not keepTypes then hideTypes() end
		filteredText=query.Text
		results=match(entries,filteredText,scope,elements,currentPage)
		w.searchResults=results
		selected=1
		empty.Visible=#results==0
		hint.Visible=empty.Visible
		if empty.Visible then
			empty.Text=scope=="All" and "No matches" or "No matching "..scope:lower()
			hint.Text=(elements or currentPage) and "Select All to clear the filters." or
				(scope=="All" and "Try a shorter name or a control type." or "Try another term or select All.")
		end
		count.Text=#results..(#results==1 and " match" or " matches")
		list.CanvasSize=offset(0,#results*height)
		list.CanvasPosition=Vector2.zero
		paint()
	end
	local function changeScope(name,selection,localOnly)
		assert(table.find(scopes,name),"Unknown search scope")
		if not w.searchExpanded then return end
		scope=name
		elements,currentPage=selection,localOnly==true
		typeTitle.Text=PageFilter.summary(elements)
		ui.Theme:bind(typeTitle,{TextColor3=elements and "PrimaryColor" or "SecondaryTextColor"})
		pageButton.Visible=not w.active.layout
		filters.Visible=scope=="All" or scope=="Controls"
		fit()
		for key,label in pairs(labels) do
			ui.Theme:bind(label,{TextColor3=key==scope and "PrimaryColor" or "SecondaryTextColor"},.1)
		end
		local tab=strip[scope]
		motion:play(underline,.14,{Position=offset(tab.Position.X.Offset,29),Size=offset(tab.Size.X.Offset,2)})
	end
	function w:setSearchScope(name)
		changeScope(name)
		filter()
	end
	function w:setSearchFilters(options)
		changeScope("Controls",readFilters(options))
		filter()
	end
	-- Only build the menu when requested. Reuse one button per distinct element.
	-- Keep zero-count choices so a restrictive query never traps the user.
	local function markTypes()
		for n=1,typeCount do
			local row=typeRows[n]
			local selectedType=PageFilter.includes(elements,row.kind)
			row.mark.Visible=selectedType
			ui.Theme:bind(row.title,{TextColor3=selectedType and "PrimaryColor" or "SecondaryTextColor"},.1)
		end
	end
	local function selectType(i,scroll)
		typeIndex=i
		for n=1,typeCount do
			typeRows[n].button.BackgroundTransparency=n==i and .8 or 1
		end
		if scroll then
			local step=31*w.scale.Scale
			local bottom=i*step-choices.Size.Y.Offset*w.scale.Scale
			choices.CanvasPosition=Vector2.new(0,math.clamp(choices.CanvasPosition.Y,math.max(0,bottom),(i-1)*step))
		end
	end
	local function choose(i)
		if not choices.Visible or not w.searchExpanded or i>typeCount then return end
		changeScope("Controls",PageFilter.toggle(elements,typeRows[i].kind),currentPage)
		filter(true)
		markTypes()
		selectType(i,false)
	end
	local function addType(i)
		local b=ui:box(choices,"Option",3,(i-1)*31+1,width-36,29,"PrimaryColor",5,"TextButton")
		local mark=icon(ui,b,"check","PrimaryColor")
		mark.Position=offset(16,14)
		local row={button=b,mark=mark,title=ui:text(b,"Label","",33,0,186,29,"SecondaryTextColor",false,13,nil,"Menu items"),
			count=ui:text(b,"Matches","",221,0,58,29,"Muted",false,12,nil,"Values")}
		row.count.TextXAlignment=Enum.TextXAlignment.Right
		typeRows[i]=row
		b.MouseEnter:Connect(function() if choices.Visible and i<=typeCount then selectType(i) end end)
		b.Activated:Connect(function() choose(i) end)
	end
	typeButton.Activated:Connect(function()
		if not w.searchExpanded then return end
		if choices.Visible then hideTypes() query:CaptureFocus() return end
		local counts,kinds={},{}
		for _,item in ipairs(entries) do
			if item.element and counts[item.element]==nil then
				counts[item.element]=0
				table.insert(kinds,item.element)
			end
		end
		table.sort(kinds)
		local hits=match(entries,query.Text,"Controls",nil,currentPage)
		for _,entry in ipairs(hits) do counts[entry.element]+=1 end
		typeCount=#kinds+1
		local active=1
		for i=1,math.max(#typeRows,typeCount) do
			if not typeRows[i] then addType(i) end
			local row,kind=typeRows[i],kinds[i-1]
			row.button.Visible=i<=typeCount
			if i>typeCount then continue end
			row.kind=kind
			row.button.Name=kind or "AllTypes"
			row.title.Text=kind and displayName(kind) or "All types"
			row.count.Text=tostring(kind and counts[kind] or #hits)
			if elements and kind==elements[1] then active=i end
		end
		markTypes()
		query:ReleaseFocus(false)
		list.Visible=false
		choices.Visible=true
		done.Visible=true
		motion:play(arrow,.14,{Rotation=180})
		choices.CanvasSize=offset(0,typeCount*31)
		choices.CanvasPosition=Vector2.zero
		selectType(active,true)
	end)
	done.Activated:Connect(function()
		if not w.searchExpanded then return end
		hideTypes()
		query:CaptureFocus()
	end)
	pageButton.Activated:Connect(function()
		if not w.searchExpanded then return end
		w:openPageFilter(query.Text,elements)
	end)
	query.Focused:Connect(hideTypes)
	local x=0
	for i,name in ipairs(scopes) do
		local size=({48,94,72,84})[i]
		local button=ui:box(strip,name,x,0,size,29,nil,nil,"TextButton")
		labels[name]=ui:text(button,"Label",name,4,0,size-8,29,"SecondaryTextColor",true,13,nil,"Buttons",true)
		button.Activated:Connect(function()
			if not w.searchExpanded then return end
			w:setSearchScope(name)
			query:CaptureFocus()
		end)
		x+=size
	end
	-- Release focus and hit targets immediately. A quick reopen cancels the exit.
	local revision,transition,backdrop=0,nil,nil
	local function close()
		if not w.searchExpanded then return end
		revision+=1
		local token=revision
		w.searchExpanded=false
		layer.Interactable=false
		outside.Visible=false
		filteredText=nil
		query:ReleaseFocus(false) query.Text=""
		entries,results={},{}
		w.searchResults=results
		for _,row in ipairs(pool) do row.entry=nil end
		local function finish()
			if token~=revision or not layer.Parent then return end
			layer.Visible=false
			hideTypes()
			transition=nil
		end
		if transition then transition:Cancel() end
		if backdrop then backdrop:Cancel() end
		backdrop=motion:play(dim,.16,{BackgroundTransparency=1},Enum.EasingStyle.Sine)
		transition=motion:play(panel,.16,{Position=target+offset(20,0),GroupTransparency=1},Enum.EasingStyle.Sine)
		if transition then transition.Completed:Once(finish) else finish() end
	end
	local function open(i)
		local entry=results[i]
		if not entry or w.pageBuild or not w.searchExpanded then return end
		close()
		local ok,visited=pcall(w.visitSearchResult,w,entry.tab,entry.page)
		if not ok then
			w:notify({title="Could not open page",text=tostring(visited)})
			return
		end
		if visited then reveal(w,entry) end
	end
	-- Keep one extra row for fractional scrolling. Never allocate a row per match.
	local function addRow(n)
		local b=ui:box(list,"Result",1,0,width-25,height-2,"PrimaryColor",7,"TextButton")
		local badge=ui:box(b,"Badge",199,5,93,20,"Control",5)
		local row={button=b,
			title=ui:text(b,"Name","",10,3,183,22,"PrimaryTextColor",false,14,nil,"Menu items"),
			kind=ui:text(badge,"Kind","",4,0,85,20,"SecondaryTextColor",true,11,nil,"Values",true),
			path=ui:text(b,"Path","",10,24,281,19,"Muted",false,11,nil,"Values")}
		pool[n]=row
		b.MouseEnter:Connect(function()
			if w.searchExpanded and row.index and results[row.index] then selected=row.index paint() end
		end)
		b.Activated:Connect(function() open(row.index) end)
	end
	list:GetPropertyChangedSignal("CanvasPosition"):Connect(paint)
	fit=function()
		if not w.searchExpanded or not layer.Parent then return end
		local y=filters.Visible and 160 or 123
		local full=w.root.Size.Y.Offset-150
		local available=math.clamp(full-(y-123),height,maxRows*height)
		visible=math.floor(available/height)
		panel.Size=offset(width,available+y+9)
		list.Position=offset(9,y)
		list.Size=offset(width-18,available)
		choices.Size=offset(width-28,math.max(31,available-35))
		done.Position=offset(14,y+available-29)
		-- Reserve enough rows for the tallest scope, even when filters are visible.
		for n=#pool+1,math.clamp(math.ceil(full/height),1,maxRows)+1 do addRow(n) end
		paint()
	end
	w.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	w.findControls=function(_,text,options)
		if options then return match(index(w),text or "","Controls",readFilters(options)) end
		return match(index(w),text or "")
	end
	w.openSearch=function(arg,text)
		if not layer.Parent or not w.header.search or w.hidden or not w.active or w.pageBuild then return end
		if type(arg)=="string" then text=arg end
		w:clearPageFilter()
		Popup.close(w,1,true)
		w:stopCapture()
		w:stopDrag()
		revision+=1
		if transition then transition:Cancel() end
		if not layer.Visible then
			dim.BackgroundTransparency=1
			panel.Position=target+offset(14,0)
			panel.GroupTransparency=1
		end
		w.searchExpanded=true
		entries=index(w)
		layer.Visible=true
		layer.Interactable=true
		outside.Visible=true
		if backdrop then backdrop:Cancel() end
		backdrop=motion:play(dim,.14,{BackgroundTransparency=.72})
		transition=motion:play(panel,.18,{Position=target,GroupTransparency=0})
		changeScope("All")
		filteredText=nil
		query.Text=text or ""
		-- Some places defer property signals. Allow immediate selection after openSearch.
		if filteredText~=query.Text then filter() end
		query:CaptureFocus()
		query.CursorPosition=#query.Text+1
	end
	w.query,w.searchResults,w.closeSearch=query,results,close
	w.searchKey=function(code)
		if choices.Visible then
			if code==Enum.KeyCode.Escape or code==Enum.KeyCode.ButtonB then hideTypes() query:CaptureFocus()
			elseif code==Enum.KeyCode.Return or code==Enum.KeyCode.KeypadEnter or code==Enum.KeyCode.Space then choose(typeIndex)
			elseif code==Enum.KeyCode.Up or code==Enum.KeyCode.Down then
				selectType((typeIndex-1+(code==Enum.KeyCode.Up and -1 or 1))%typeCount+1,true)
			end
			return true
		end
		if code==Enum.KeyCode.Escape or code==Enum.KeyCode.ButtonB then close() return true end
		if code==Enum.KeyCode.RightShift and not query:IsFocused() then close() return false end
		if code==Enum.KeyCode.Return or code==Enum.KeyCode.KeypadEnter then open(selected) return true end
		local step=({[Enum.KeyCode.Down]=1,[Enum.KeyCode.Up]=-1,[Enum.KeyCode.PageDown]=visible,[Enum.KeyCode.PageUp]=-visible})[code]
		if step and #results>0 then
			selected=(selected-1+step)%#results+1
			local h=height*w.scale.Scale
			local top=list.CanvasPosition.Y
			list.CanvasPosition=Vector2.new(0,math.clamp(top,math.max(0,(selected-visible)*h),(selected-1)*h))
			paint()
		end
		return true
	end
	trigger.Activated:Connect(function() w.openSearch() end)
	esc.Activated:Connect(close)
	outside.Activated:Connect(close)
	query:GetPropertyChangedSignal("Text"):Connect(function()
		if not layer.Parent then return end
		if w.searchExpanded then
			if filteredText~=query.Text then filter() end
		elseif w.active and (query.Text~="" or w.active.filtering) then
			w.content.CanvasPosition=Vector2.zero
			w.active.filtering=query.Text~=""
			w:layout()
		end
	end)
	query.FocusLost:Connect(function(enter)
		if enter and layer.Parent and w.searchExpanded then open(selected) end
	end)
	return trigger
end
return Search
