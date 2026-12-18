-- Verify layout-only application, the compact header and individual element
-- spacing with real page, slider, shortcut and add-on instances.
return function(module)
	local L=require(module)
	local Drag=require(module.Components.SubtabDrag)
	local raw,windows=nil,{}
	local report={layouts=0,headerDrops=0,shortcuts=0,padding=0}
	local function frame() task.wait() task.wait() end
	local function make()
		local w=L.new({name="CustomChecks"..#windows,quickProfiles=true,animation=0,appearanceSettings=true,
			saveDesign=true,sizeX=840,sizeY=608,pageAnimation="Instant",
			profileStore={read=function() return raw end,write=function(value) raw=value return true end}})
		table.insert(windows,w)
		local tab=w:createTab({text="Dashboard",category="Library"})
		local c=tab:createSubTab({text="View"}):createSection({text="Controls"})
		local a=c:createSlider({id="first",text="Size",default=25,padding={right=3}})
		local b=c:createSlider({id="second",text="Size",default=75})
		local t=c:createSwitch({text="Options",id="t"})
		t:createSlider({text="Fine",id="fine",default=22})
		local group=c:createButtonColumn({id="buttons",buttons={
			{text="One",callback=function() a:set(1) end},{text="Two",callback=function() a:set(2) end},
		}})
		tab:createSubTab({text="Other"}):createSection({text="Other"}):createLabel({text="Later"})
		w:createTab({text="Direct"}):createSection({text="Direct"}):createLabel({text="Page"})
		w:createProfiles()
		w:mount()
		return w,c,a,b,t,group
	end
	local function run()
		local w,c,a,b,t,group=make()
		local x,y=a.root.Position.X.Offset,a.root.Position.Y.Offset
		local bx,by=b.root.Position.X.Offset,b.root.Position.Y.Offset
		local size=a.root.Size.X.Offset
		assert(w:getControlPadding("first").right==3)
		w:openSettings("Spacing")
		local f=w.Flags
		f["spacing.find"]:set("first")
		frame()
		assert(f["spacing.results"].root.Match1.Visible)
		w:selectPaddingControl("first")
		for side,value in pairs({left=9,right=7,top=5,bottom=3}) do
			f["spacing.control."..side]:set(value)
			assert(w:getControlPadding("first")[side]==value)
			report.padding+=1
		end
		w:selectTab(1)
		assert(a.root.Position==UDim2.fromOffset(x+9,y+5) and a.root.Size.X.Offset==size-13,"row inset")
		assert(b.root.Position==UDim2.fromOffset(bx,by+8) and w:getControlPadding("second").left==0,"sibling changed")
		local previous=group.height
		group.buttons[1]:setPadding({top=5,bottom=4,left=6})
		assert(group.height==previous+9 and group.buttons[2].root.Position.Y.Offset==group.buttonHeight+group.gap+9,"child")
		local fine=t:getAddon("fine")
		local original=fine.root.Position
		fine:setPadding({left=7,top=3})
		assert(fine.root.Position==original+UDim2.fromOffset(7,3),"add-on")
		assert(not pcall(function() a:setPadding({left=2,right=-1}) end))
		assert(w:getControlPadding("first").left==9)
		local before=w.Theme.PrimaryColor
		local face=w.font
		w:openSettings("Layout & style")
		f["appearance.presetScope"]:set("Layout only")
		f["appearance.preset.Onyx"]:press()
		w:selectTab(1)
		assert(w.styleMode=="Classic" and w.font==face and w.Theme.PrimaryColor==before and w.root.Glow and c.onyx,"layout only")
		assert(w.sideToolbar and w.design.NavigationStyle=="Onyx" and a.value==25 and a.type==1)
		report.classic=true
		w:openSettings("Header")
		f["header.showTopBar"]:set(false)
		f["header.sidebarWidth"]:set(182)
		w:selectTab(1)
		frame()
		assert(w.wideRail==182 and w.root.MoveWindow.Visible and not w.root.HeaderLine.Visible and w.title.Visible)
		local bar=w.root.TitleBar
		local function right(obj) return obj.AbsolutePosition.X+obj.AbsoluteSize.X end
		local function placement(name)
			frame()
			assert(not w.root.HeaderLine.Visible and w.header.showTopBar==false,name)
			local search,config=bar.SearchSlot,w.profileButton
			assert(bar.Visible and search.Visible and config.Visible and config.Size.X.Offset==30,name.." icons")
			assert(right(w.pageFilterHost)<=bar.AbsolutePosition.X+1,name.." right edge")
			assert(right(bar)<=right(w.root) and math.abs(bar.AbsolutePosition.Y-w.pageFilterHost.AbsolutePosition.Y)<1,name.." row")
			if w.inlineTabs then assert(right(w.dockUI.tabs)<=w.pageFilterHost.Filter.AbsolutePosition.X+1,name.." filter") end
		end
		placement("Onyx")
		w.SaveManager:save("Custom")
		f["spacing.control.reset"]:press()
		assert(a.root.Position.X.Offset==c.padding and w:getControlPadding("first").right==3)
		f["header.autoWidth"]:press()
		assert(w.header.sidebarWidth==0 and w.wideRail~=182)
		local second,card,slider=make()
		second.SaveManager:load("Custom")
		assert(second.presetScope=="Layout only" and second.styleMode=="Classic" and second.header.showTopBar==false)
		assert(second.header.sidebarWidth==182 and second.wideRail==182 and second:getControlPadding("first").left==9)
		assert(slider.root.Position.X.Offset==card.padding+9 and second:getControlPadding("second").left==0)
		second:openSettings("Spacing")
		second:selectPaddingControl("first")
		assert(second.Flags["spacing.control.top"].value==5)
		report.profile=true
		w:setLayoutPreset("Classic")
		assert(w.header.showTopBar==false)
		w:selectTab(1)
		for _,name in ipairs(L.layouts) do
			w:setLayoutMode(name)
			w:setHeader({subtabs="Dock",format="Breadcrumb",configs=true,search=true})
			frame()
			local box=w.pageFilterHost
			local pt=box.AbsolutePosition+box.AbsoluteSize*.5
			-- A short viewport can place the detached rail across the compact title.
			-- StudioInlineTabs separately checks its occluded and exposed hit areas.
			if w.dock=="Outside" and not Drag.destination(w,pt) then
				local surface=w.dockUI.surface
				local v=pt-surface.AbsolutePosition
				assert(v.X>=0 and v.Y>=0 and v.X<surface.AbsoluteSize.X and v.Y<surface.AbsoluteSize.Y,"Unexpected blocked drop")
				w:setDock("Outside",.5,1,"Bottom")
				frame()
				pt=box.AbsolutePosition+box.AbsoluteSize*.5
			end
			assert(Drag.drop(w,pt) and w.header.subtabs=="Page header",name.." target")
			placement(name)
			w:filterPage("Size")
			assert(w.pageFilterHost.Bar.Visible and not w.dockUI.tabs.Visible)
			w:clearPageFilter()
			if not w.dockUI.tabs.Visible then task.wait(.22) end
			frame()
			local rail=w.rail
			assert(Drag.drop(w,rail.AbsolutePosition+rail.AbsoluteSize*.5) and w.header.subtabs=="Dock",name.." return")
			report.headerDrops+=2
			report.layouts+=1
		end
		-- Profiles and other direct pages remove the secondary list only.
		report.profiles=0
		local popup=require(module.Components.Popup)
		for _,preset in ipairs(L.layoutPresets) do
			w:setLayoutPreset(preset)
			w:selectTab(1)
			w.tabRows[2].select()
			frame()
			local rail=w.rail
			local ui=w.dockUI
			local x0,y0=rail.Position.X.Offset,rail.Position.Y.Offset
			local horizontal=(w.horizontal or w.stackRail)==true
			local kind=ui.subtabType
			local layout,subtabs=w.design.NavigationStyle,w.header.subtabs
			w:openProfiles()
			popup.close(w,1,true)
			assert(w.headerPage.item=="Other" and ui.subtabType==kind,preset.." shortcut")
			w:selectTab(3)
			frame()
			assert(w.directTab and not ui.tabs.Visible and not w.menu.Visible,preset.." unused controls")
			assert(((w.horizontal or w.stackRail)==true)==horizontal,preset.." rail direction")
			if horizontal then assert(math.abs(rail.Position.Y.Offset-y0)<2,preset.." horizontal position")
			else assert(math.abs(rail.Position.X.Offset-x0)<2,preset.." vertical position") end
			assert(w.design.NavigationStyle==layout and w.header.subtabs==subtabs,preset.." changed layout")
			w:selectTab(1)
			frame()
			assert(ui.subtabType==kind and ui.tabs.Visible and w.headerPage.item=="Other",preset.." return")
			assert(rail.Position.X.Offset==x0 and rail.Position.Y.Offset==y0,preset.." lost position")
			report.profiles+=1
		end
		w:setLayoutPreset("Classic")
		w:setHeader({sidebarHeight="Full height",sidebarWidth=175})
		assert(w.sideToolbar and w.wideRail==175 and w.design.NavigationStyle=="Sidebar" and w.styleMode=="Classic")
		w:setHeader({sidebarHeight="Standard"})
		assert(not w.sideToolbar)
		for _,name in ipairs({"Classic","Onyx","Cobalt","Jade","Slate","Dusk"}) do
			w:setLayoutPreset(name)
			w:setHeader({subtabs="Page header",search=true,configs=true})
			for _,size in ipairs({{375,740},{810,330},{1300,840}}) do
				w.viewport.Size=UDim2.fromOffset(size[1],size[2])
				frame()
				placement(name)
				report.shortcuts+=1
			end
		end
		w:setHeader({configs=false,search=false})
		assert(not bar.Visible and not w.pageFilterHost.Visible)
		w:setHeader({configs=true,search=true,showTopBar=true})
		assert(bar.Visible and not w.root.MoveWindow.Visible and w.profileCaption.Visible)
	end
	local ok,err=xpcall(run,debug.traceback)
	for _,w in ipairs(windows) do w:destroy() end
	assert(ok,err)
	return report
end
