-- Rendered bounds, filter exclusivity, real grip hit testing, and label fitting.
return function(module)
	local UI=require(module)
	local Drag=require(module.Components.SubtabDrag)
	local w=UI.new({name="InlineTabs",animation=0,pageAnimation="Instant",appearanceSettings=true,
		sizeX=850,sizeY=590,profileStore={read=function() end,write=function() return true end}})
	local out={layouts=0,styles=0,drops=0,compact=0}
	local function frame() task.wait() task.wait() end
	local function point(box) return box.AbsolutePosition+box.AbsoluteSize*.5 end
	local function run()
		local first=w:createTab({text="Example"})
		first:createSubTab({text="General"}):createSection({text="Section"}):createSlider({text="Test",id="value"})
		first:createSubTab({text="Display",group="Appearance"}):createSection({text="Other"})
		local long=w:createTab({text="Long"})
		long:createSubTab({text=string.rep("W",90)}):createSection({text="Single"})
		local many=w:createTab({text="Many"})
		for i=1,18 do many:createSubTab({text="Options "..i}):createSection({text="Page "..i}) end
		w:createTab({text="Direct"}):createSection({text="Toolbar"})
		w:mount()
		local ui=w.dockUI
		local box=ui.tabs
		local trigger=w.pageFilterHost.Filter
		local function right(o) return o.AbsolutePosition.X+o.AbsoluteSize.X end
		local function check(name)
			assert(w.inlineTabs and box.Visible and box.Size.Y.Offset==34,name.." visibility")
			assert(box.AbsolutePosition.Y+box.AbsoluteSize.Y<=w.content.AbsolutePosition.Y+1,name.." content")
			if w.pageFilterHost.Visible then assert(right(box)<=trigger.AbsolutePosition.X+1,name.." filter") end
			if w.breadcrumb.Visible then assert(right(w.breadcrumb)<=box.AbsolutePosition.X+1,name.." caption") end
		end
		for _,layout in ipairs(UI.layouts) do
			w:setLayoutMode(layout)
			w:setHeader({subtabs="Dock",subtabType=13,format="Tab only"})
			frame()
			local host=w.pageFilterHost
			local target=point(host)
			-- A detached rail can cover the middle of the header in a short viewport.
			-- Test occlusion first, then use a visible part of the same drop surface.
			local rail=ui.surface
			local delta=target-rail.AbsolutePosition
			if rail.Active and delta.X>=0 and delta.Y>=0 and delta.X<rail.AbsoluteSize.X and delta.Y<rail.AbsoluteSize.Y then
				assert(not Drag.destination(w,target),"Overlapping rail intercepted a header drop")
				local left=rail.AbsolutePosition.X-host.AbsolutePosition.X
				local rightSpace=right(host)-right(rail)
				if math.max(left,rightSpace)>=12 then
					local x=left>rightSpace and host.AbsolutePosition.X+left/2 or right(rail)+rightSpace/2
					target=Vector2.new(x,target.Y)
				else
					w:setDock("Outside",.5,1,"Bottom")
					frame()
					target=point(host)
				end
				out.occluded=(out.occluded or 0)+1
			end
			assert(Drag.destination(w,target)=="Page header" and Drag.drop(w,target),layout.." drop into title")
			frame()
			check(layout)
			w:filterPage("Test")
			assert(not box.Visible and w.pageFilterHost.Bar.Visible and not w.breadcrumb.Visible,layout.." open filter")
			w:clearPageFilter()
		if not box.Visible then task.wait(.22) end
			assert(box.Visible and not w.pageFilterHost.Bar.Visible)
			assert(Drag.drop(w,point(ui.page)) and w.header.subtabs=="Page",layout.." drop below")
			frame()
			assert(Drag.drop(w,point(w.rail)) and w.header.subtabs=="Dock",layout.." drop into rail")
			out.drops+=3
			out.layouts+=1
		end
		w:setLayoutMode("Sidebar")
		for id,name in ipairs(UI.subtabStyles) do
			w:setHeader({subtabs="Page header",subtabType=id})
			frame()
			check(name)
			assert(ui.subtabType==id,name)
			out.styles+=1
		end
		out.alignments=0
		for _,placement in ipairs({"Page","Page header"}) do
			for _,style in ipairs({1,3,12,13}) do
				local left,mid,rightX
				for _,align in ipairs({"Left","Center","Right"}) do
					w:setHeader({subtabs=placement,subtabType=style,tabAlign=align,format="Hidden"})
					frame()
					local firstButton=style==13 and box or style==12 and ui.selector or w.tabRows[1].button
					local x=firstButton.AbsolutePosition.X
					if align=="Left" then left=x elseif align=="Center" then mid=x else rightX=x end
					if placement=="Page header" then check(align) end
					out.alignments+=1
				end
				assert(left<mid and mid<rightX and math.abs(2*mid-left-rightX)<=2,placement.." style "..style)
			end
		end
		w.SaveManager:save("Inline")
		w:setHeader({subtabs="Dock",subtabType=1,tabAlign="Auto"})
		w.SaveManager:load("Inline")
		assert(w.inlineTabs and ui.subtabType==13 and w.header.tabAlign=="Right")
		out.profile=true
		-- Pin the menu for this dropdown width and font regression. Automatic
		-- group expansion is exercised separately by StudioPageHolders.
		w:setHeader({subtabs="Page",autoExpandGroups=false})
		frame()
		local short=box.Size.X.Offset
		assert(short>100 and short<330,"short width "..short)
		assert(box.Position.X.Offset+short==ui.fitX+ui.fitWidth,"right boundary")
		assert(w.tabRows[2].refresh and w.tabRows[2].button.Visible and not w.tabRows[3].button.Visible)
		assert(w.sidebar.CanvasSize.X.Offset==w.sidebar.Size.X.Offset,"unexpected scrolling")
		w:setLabelFont("Tab groups",{size=21,font="Montserrat",fontStyle="Bold"})
		frame()
		assert(box.Size.X.Offset==short,"category font changed the dropdown trigger")
		w:setLabelFont("Tabs",{size=21,font="Montserrat",fontStyle="Bold"})
		frame()
		assert(box.Size.X.Offset>short,"font remeasure")
		out.short,out.larger=short,box.Size.X.Offset
		w:setDockLocked(true)
		assert(box.Size.X.Offset==out.larger-24,"lock")
		w:setDockLocked(false)
		w:selectTab(2)
		frame()
		out.long=box.Size.X.Offset
		assert(out.long>out.larger and w.sidebar.Size.X.Offset==ui.limit,"long title")
		w:selectTab(3)
		frame()
		assert(box.Size.X.Offset==out.long and w.sidebar.CanvasSize.X.Offset>w.sidebar.Size.X.Offset,"overflow")
		assert(w.sidebar.ScrollBarThickness==0 and ui.nextTabs.Visible and not ui.prevTabs.Visible,"Arrow start")
		ui.stepTabs(1)
		frame()
		assert(w.sidebar.CanvasPosition.X>0 and ui.prevTabs.Visible,"Arrow advance")
		for _=1,18 do ui.stepTabs(1) end
		frame()
		assert(not ui.nextTabs.Visible and ui.prevTabs.Visible,"Arrow end")
		for _=1,18 do ui.stepTabs(-1) end
		frame()
		assert(not ui.prevTabs.Visible and ui.nextTabs.Visible,"Arrow return")
		out.arrows=true
		w.tabRows[18].select()
		frame()
		assert(w.sidebar.CanvasPosition.X>0,"scroll to selected")
		w:selectTab(1)
		frame()
		assert(box.Size.X.Offset==out.larger and box.Position.X.Offset+out.larger==ui.fitX+ui.fitWidth,"shrink after overflow")
		assert(not ui.prevTabs.Visible and not ui.nextTabs.Visible,"Arrows must clear on short rows")
		assert(not pcall(function() w:setHeader({tabAlign="Invalid"}) end))
		assert(w:openSettings("Header"))
		local alignment=w.Flags["header.tabAlign"]
		assert(alignment.value=="Right")
		alignment:set("Left")
		assert(w.header.tabAlign=="Left")
		w:selectTab(1)
		w:setHeader({subtabs="Page header",format="Hidden"})
		w:setHeader({subtabType=14,markAlign="Left"})
		frame()
		for _,entry in ipairs(w.tabRows) do
			if entry.button.Visible then
				local label,mark=entry.label,entry.button.MarkBounds.PageMark
				local x=label.AbsolutePosition.X
				if label.TextXAlignment==Enum.TextXAlignment.Center then x+=math.max(0,label.AbsoluteSize.X-label.TextBounds.X)/2 end
				assert(math.abs(mark.AbsolutePosition.X-x)<2,"Mark must start at first letter")
			end
		end
		out.markAnchor=true
		w:setHeader({subtabType=13})
		for _,size in ipairs({{375,740},{810,330},{1300,840}}) do
			w.viewport.Size=UDim2.fromOffset(size[1],size[2])
			frame()
			check("compact")
			assert(w.header.subtabType==13 and not w.breadcrumb.Visible)
			out.compact+=1
		end
		w:selectTab(4)
		assert(not box.Visible and not w.inlineTabs and not w.menu.Visible)
		w:selectTab(1)
		assert(w.inlineTabs and box.Visible)
	end
	local ok,err=xpcall(run,debug.traceback)
	w:destroy()
	assert(ok,err)
	return out
end
