-- Verify the actual settings dropdown, live decoration, profile and dock fallback.
-- Measure actual scaled text, not the button or the requested font size.
local function indicators(w,result)
	local report={dots=0,marks=0,icons=0,switches=0,maxGapError=0,maxEdgeError=0}
	result.indicators=report
	local function settle()
		task.wait()
		task.wait()
	end
	local function checkRow(entry,align)
		local label,button=entry.label,entry.button
		local scale=w.scale.Scale
		local width=math.min(label.AbsoluteSize.X,label.TextBounds.X)
		assert(width>0,entry.name.." empty bounds")
		local left=label.AbsolutePosition.X
		if label.TextXAlignment==Enum.TextXAlignment.Center then left+=(label.AbsoluteSize.X-width)/2 end
		if w.dockUI.subtabType==9 then
			local dot=button.PageMark
			local leading=left
			if entry.icon then
				leading=entry.icon.AbsolutePosition.X
				local gap=left-leading-entry.icon.AbsoluteSize.X
				assert(math.abs(gap-w.header.subtabIconGap*scale)<1.1,entry.name.." icon gap")
				report.icons+=1
			end
			local gap=leading-dot.AbsolutePosition.X-dot.AbsoluteSize.X
			local errorPx=math.abs(gap-6*scale)
			assert(errorPx<=1.1,entry.name.." leading dot gap "..gap.." at scale "..scale)
			assert(dot.AbsolutePosition.X>=button.AbsolutePosition.X-1,"Dot outside row")
			assert(math.abs(dot.AbsolutePosition.Y+dot.AbsoluteSize.Y/2-button.AbsolutePosition.Y-button.AbsoluteSize.Y/2)<=1,
				"Dot vertical alignment")
			report.maxGapError=math.max(report.maxGapError,errorPx)
			report.dots+=1
		else
			local rect=button.MarkBounds
			local anchor=align=="Left" and 0 or align=="Center" and .5 or 1
			local rendered=rect.AbsolutePosition.X+rect.AbsoluteSize.X*anchor
			local errorPx=math.abs(rendered-left-width*anchor)
			assert(errorPx<=1.6,entry.name.." "..align.." mark drift "..errorPx)
			assert(rect.PageMark.Position.X.Scale==anchor,"Incorrect alignment after a style change")
			report.maxEdgeError=math.max(report.maxEdgeError,errorPx)
			report.marks+=1
		end
	end
	local function active(expected)
		task.wait(.21)
		local count=0
		for _,entry in ipairs(w.tabRows) do
			if entry.button.Visible then
				local mark=entry.button.PageMark
				if mark.BackgroundTransparency<.05 then
					count+=1
					assert(entry.name==expected,"Selection moved to "..entry.name)
				else assert(mark.BackgroundTransparency>.95,"Stale indicator") end
				checkRow(entry)
			end
		end
		assert(count==1,expected.." expected one selected marker")
		report.switches+=1
	end
	w.viewport.Size=UDim2.fromOffset(1800,1100)
	w:applyLayout({width=700,height=540})
	w:setHeader({subtabs="Page",subtabType=9,tabAlign="Left",format="Hidden"})
	assert(w:openSettings("General"))
	for _,placement in ipairs({"Page","Page header"}) do
		for _,align in ipairs({"Left","Center","Right","Auto"}) do
			w:setHeader({subtabs=placement,tabAlign=align})
			assert(w:openSettings("General"))
			active("General")
			local first,group=w.tabRows[1],w.tabRows[2]
			local x,y=first.label.AbsolutePosition.X,group.label.AbsolutePosition.X
			assert(w:openSettings("Colors"))
			active("Appearance")
			assert(first.label.AbsolutePosition.X==x and group.label.AbsolutePosition.X==y,"Selection shifted labels")
		end
	end
	-- Rapid changes, profile restore and the inline/dropdown breakpoint.
	for _=1,5 do w:openSettings("General") w:openSettings("Colors") end
	active("Appearance")
	w.SaveManager:save("Indicators")
	w:setHeader({subtabs="Dock",subtabType=3})
	w.SaveManager:load("Indicators")
	assert(w.header.subtabType==9 and w.header.subtabs=="Page header")
	active("Appearance")
	w:applyLayout({width=1600})
	active("Colors")
	w:applyLayout({width=700})
	active("Appearance")
	w:setHeader({autoExpandGroups=false}) -- keep a real dropdown in the alignment sweep
	w:selectTab(2)
	for _,scale in ipairs({65,100,125,150}) do
		w:setScale(scale)
		w:setLabelFont("Tabs",{size=scale==100 and 12 or 15,font="Montserrat",fontStyle="Bold"})
		for _,gap in ipairs({0,6,20}) do
			w:setHeader({subtabs="Page",subtabType=9,subtabIconGap=gap})
			settle()
			for _,e in ipairs(w.tabRows) do if e.button.Visible then checkRow(e) end end
		end
		for id=14,24 do
			for _,align in ipairs({"Left","Center","Right"}) do
				w:setHeader({subtabs=id%2==0 and "Page header" or "Page",subtabType=id,markAlign=align})
				settle()
				for _,e in ipairs(w.tabRows) do if e.button.Visible then checkRow(e,align) end end
			end
		end
	end
	w:setHeader({subtabs="Dock"})
	for _,e in ipairs(w.tabRows) do
		assert(not e.button:FindFirstChild("PageMark",true) and not e.button:FindFirstChild("MarkBounds"),"Stale dock mark")
	end
	report.cleaned=true
end

-- Exercise the Header controls, two custom groups, and a fresh autoload.
local function responsiveGroups(UI,result)
	local raw,w
	local store={read=function() return raw end,write=function(value) raw=value return true end}
	local log={changes=0,options=0,layouts=0}
	local function build()
		w=UI.new({name="GroupSpacing",sizeX=1200,sizeY=590,animation=0,appearanceSettings=true,
			header={subtabs="Page",subtabType=9,format="Hidden"},profileStore=store})
		local tab=w:createTab({text="Preferences"})
		tab:createSubTab({text="General"}):createSection({text="Basics"})
		for _,item in ipairs({{"Workspace","Dashboard","grid"},{"Workspace","Notifications"},
			{"Workspace","Accessibility"},{"Review","Activity log"},{"Review","Keyboard shortcuts"}}) do
			tab:createSubTab({text=item[2],group=item[1],icon=item[3]}):createSection({text=item[2]})
		end
		w:mount()
		w.viewport.Size=UDim2.fromOffset(1860,1050)
		task.wait(.12)
	end
	local function gap(expected)
		task.wait(.05)
		local row=w.tabRows[1]
		local dot,label=row.button.PageMark,row.label
		local left=label.AbsolutePosition.X+(label.AbsoluteSize.X-label.TextBounds.X)/2
		local value=(left-dot.AbsolutePosition.X-dot.AbsoluteSize.X)/w.scale.Scale
		assert(math.abs(value-expected)<=1,"Dot gap "..value.." vs "..expected)
		log.changes+=1
	end
	local function expanded(expect)
		task.wait(.09)
		assert(w.groupsInline==expect,"Group fit at width "..w.sidebar.Size.X.Offset)
		local count,last=0,-1
		for _,row in ipairs(w.tabRows) do
			if row.refresh then
				count+=1
				assert(row.button.Visible~=expect,"Group visibility")
				for _,child in ipairs(row.items) do assert(child.button.Visible==expect,"Child visibility") end
			end
			if row.button.Visible then
				assert(row.button.Position.X.Offset>=last,"Overlapping subtabs")
				last=row.button.Position.X.Offset+row.button.Size.X.Offset
			end
		end
		assert(count==2 and w.headerPage.item=="Notifications","Group lost selection")
		if expect then assert(last<=w.sidebar.Size.X.Offset+1,"Expanded row overflow") end
		log.layouts+=1
	end
	local function run()
		build()
		assert(w:openSettings("Header"))
		local slider,auto=w.Flags["header.subtabDotGap"],w.Flags["header.autoExpandGroups"]
		assert(slider.value==6 and auto.value==true)
		for _,n in ipairs({0,1,6,12,20}) do
			slider:set(n)
			assert(w.header.subtabDotGap==n)
			gap(n)
		end
		auto:set(false)
		w.Flags["header.holder.reset"]:press()
		assert(slider.value==6 and auto.value and w.header.autoExpandGroups)
		for _,bad in ipairs({{subtabDotGap=-1},{subtabDotGap=21},{subtabDotGap=2.5},{autoExpandGroups="yes"}}) do
			assert(not pcall(w.setHeader,w,bad),"Invalid header accepted")
			log.options+=1
		end
		slider:set(14)
		auto:set(false)
		w:selectTab(1)
		w.tabRows[4].select()
		expanded(false)
		w.SaveManager:save("Menus")
		w.SaveManager:setAutoload("Menus")
		w:setHeader({autoExpandGroups=true,subtabDotGap=0})
		expanded(true)
		w.SaveManager:load("Menus")
		expanded(false)
		assert(slider.value==14 and not auto.value,"Controls not synced")
		w:destroy()
		build()
		assert(w.header.subtabDotGap==14 and not w.header.autoExpandGroups,"Autoload")
		expanded(false)
		assert(w:openSettings("Header"))
		assert(w.Flags["header.subtabDotGap"].value==14 and not w.Flags["header.autoExpandGroups"].value)
		w.Flags["header.autoExpandGroups"]:set(true)
		w:selectTab(1)
		expanded(true)
		gap(14)
		for _,placement in ipairs({"Page","Page header"}) do
			w:setHeader({subtabs=placement})
			for _,width in ipairs({1200,530,1200}) do
				w:applyLayout({width=width,header=w:getLayout().header})
				expanded(width==1200)
			end
		end
		w:setHeader({subtabs="Page",subtabType=12})
		assert(w.dockUI.selector.Visible and not w.groupsInline,"Dropdown override")
		w:setHeader({subtabs="Dock",subtabType=9})
		assert(not w.horizontal and not w.groupsInline and w.tabRows[2].button.Visible,"Vertical group")
		w:setHeader({subtabDotGap=3,autoExpandGroups=false})
		w:applyLayout({header={subtabs="Page",subtabType=9,tabAlign="Left"}})
		assert(w.header.subtabDotGap==6 and w.header.autoExpandGroups,"Legacy defaults")
		log.profile,log.autoload,log.legacy,log.selector=true,true,true,true
		result.groups=log
	end
	local ok,err=xpcall(run,debug.traceback)
	if w then w:destroy() end
	assert(ok,err)
end

return function(module)
	local UI=require(module)
	local w=UI.new({name="PageHolderCheck",animation=0,appearanceSettings=true,header={subtabs="Page"},
		profileStore={read=function() end,write=function() return true end}})
	local result={styles=0,restores=0,docks=0}
	local ok,err=pcall(function()
		local tab=w:createTab({text="Page"})
		for _,name in ipairs({"General","Display","Audio"}) do tab:createSubTab({text=name}):createSection({text=name}) end
		local mixed=w:createTab({text="Mixed"})
		mixed:createSubTab({text="General"}):createSection({text="General"})
		mixed:createSubTab({text="Filters",icon="grid"}):createSection({text="Filters"})
		mixed:createSubTab({text="Color",group="Appearance"}):createSection({text="Color"})
		w:mount()
		assert(w.header.subtabType==1 and #UI.subtabStyles==26)
		assert(w:openSettings("Header"))
		local picker=w.Flags["header.subtabType"]
		for i,name in ipairs(UI.subtabStyles) do
			picker:set(name)
			assert(w.header.subtabType==i and w.dockUI.subtabType==i,name)
			local group=w.selectedRow.header
			local btn=group and group.button or w.selectedRow.button
			assert((btn:FindFirstChild("PageMark",true)~=nil)==(i==3 or i==9 or (i>=14 and i<=24)),name.." mark")
			assert((btn:FindFirstChild("PageCap")~=nil)==(i==25 or i==26),name.." cap")
			assert((btn:FindFirstChild("PageEdge")~=nil)==(i==5 or i==10),name.." stroke")
			assert((btn:FindFirstChildOfClass("UIShadow")~=nil)==(i==8),name.." shadow")
			if i>=14 and i<=24 then
				for index,alignment in ipairs({"Left","Center","Right"}) do
					w.Flags["header.markAlign"]:set(alignment)
					assert(btn.MarkBounds.PageMark.Position.X.Scale==(index-1)/2,name.." "..alignment)
					result.alignments=(result.alignments or 0)+1
				end
			end
			result.styles+=1
			w.SaveManager:save("Style "..i)
			w:setHeader({subtabs="Dock",subtabType=1,markAlign="Left"})
			assert(w.dockUI.subtabType==0 and not btn:FindFirstChild("PageEdge") and not btn:FindFirstChild("PageMark",true) and not btn:FindFirstChild("MarkBounds") and not btn:FindFirstChild("PageCap"))
			result.docks+=1
			w.SaveManager:load("Style "..i)
			assert(w.header.subtabType==i and w.pageTabs and picker.value==name,name.." load")
			if i>=14 and i<=24 then assert(w.header.markAlign=="Right","alignment restore") end
			result.restores+=1
		end
		for _,value in ipairs({0,#UI.subtabStyles+1,1.5,"4"}) do assert(not pcall(function() w:setHeader({subtabType=value}) end)) end
		assert(w.header.subtabType==#UI.subtabStyles)
		picker:set("Dropdown")
		local list=w.sidebar
		assert(w.dockUI.selector.Visible and w.dockUI.selectorLabel.Text=="Header" and not list.Visible)
		assert(w:openSubtabSelector() and list.Parent==w.selectorPanel and list.Visible)
		assert(list.ScrollingDirection==Enum.ScrollingDirection.Y)
		assert(w:openSettings("Color picker"))
		assert(not w.selectorPanel and list.Parent==w.dockUI.tabs and w.dockUI.selectorLabel.Text=="Color picker")
		w:selectTab(1)
		assert(w:openSubtabSelector())
		w.tabRows[2].select()
		assert(not w.selectorPanel and w.dockUI.selectorLabel.Text=="Display" and w.selectedRow==w.tabRows[2])
		assert(w:openSubtabSelector())
		w:setHeader({subtabs="Dock"})
		assert(not w.selectorPanel and list.Parent==w.dockUI.tabs and not w.dockUI.selector.Visible and list.Visible)
		result.dropdown=true
		indicators(w,result)
	end)
	w:destroy()
	assert(ok,err)
	responsiveGroups(UI,result)
	return result
end
