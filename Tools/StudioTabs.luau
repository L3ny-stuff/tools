-- Direct sections, mixed navigation and a saved direct page across every dock layout.
return function(module)
	local Library=require(module)
	local layouts=Library.layouts
	local windows={}
	local checks={layouts=0,roundTrips=0,mixed=0,rejected=0,profile=false,grips=0}
	local function make(layout,placement)
		local w=Library.new({name="TestTabs",layout=layout,settingsTab=false,sizeX=800,sizeY=584,
			uiScale=placement=="Page" and 125 or 100,header={subtabs=placement},pageAnimation="Instant",animation=0,
			profileStore={read=function() end,write=function() return true end}})
		table.insert(windows,w)
		return w
	end
	local function check(w)
		assert(w.directTab and not w.menu.Visible and not w.split.Visible and not w.pageTabs,"Unexpected secondary navigation")
		assert(#w.tabRows==0 and not w.sidebar.Visible and not w.dockUI.subtabGrip.Visible and not w.dockUI.tabs.Visible)
		assert(w.content.Size.X.Offset>=w.sizeX-100,"Unused sidebar space")
		assert(w.content.Size.Y.Offset>=w.sizeY-155,"Unused page strip")
		local dock=w.dockUI
		local axis=w.horizontal and "X" or "Y"
		local edge=dock.surface.Position[axis].Offset+dock.surface.Size[axis].Offset
		local gripEnd=dock.drag.Position[axis].Offset+dock.drag.Size[axis].Offset
		local gap=edge-gripEnd
		assert(gap>=0 and gap<=18,"Move grip left an empty collapse slot on "..axis.." gap "..gap)
		assert(w.rail.Position[axis].Offset+w.rail.Size[axis].Offset<=dock.drag.Position[axis].Offset,"Rail overlaps move grip")
		checks.grips+=1
		assert(w.active.root.Visible and w.headerPage.item==nil)
	end
	local function close(w)
		w:destroy()
		table.remove(windows)
	end
	local ok,err=pcall(function()
		for _,layout in ipairs(layouts) do
			for _,placement in ipairs({"Page","Dock"}) do
				local w=make(layout,placement)
				local a=w:createTab({text="Studio"})
				local s=a:createSection({text="Canvas"})
				local x=s:createSlider({text="Exposure",default=19})
				a:createSection({text="Help",position="Right"}):createLabel({text="Reference"})
				local b=w:createTab({text="Settings"})
				b:createSubTab({text="General"}):createSection({text="Info"}):createLabel({text="About"})
				b:createSubTab({text="Advanced"}):createSection({text="Other"}):createLabel({text="Expert"})
				local c=w:createTab({text="Extras"})
				c:createSection({text="Notes"}):createInput({text="Title"})
				assert(not pcall(a.createSubTab,a,{text="Invalid"}) and not pcall(b.createSection,b,{text="Invalid"}))
				checks.rejected+=2
				w:createProfiles()
				w:mount() check(w)
				assert(w.Flags["Studio/Canvas/Exposure"]==x and #w:findControls("expert")==1)
				w:selectTab(2)
				assert(not w.directTab and w.dockUI.tabs.Visible and w.sidebar.Visible and w.menu.Visible)
				assert(w.pageTabs==(placement=="Page"))
				w.tabRows[2].select()
				w:selectTab(3) check(w)
				assert(w.headerPage.id=="Extras" and w.header.subtabs==placement)
				x:set(88) w.SaveManager:save("Mixed")
				w:selectTab(2) assert(w.headerPage.id=="Settings/Advanced")
				x:set(11) w.SaveManager:load("Mixed")
				assert(x.value==88 and w.headerPage.id=="Extras")
				check(w)
				w:openSearch("Exposure")
				w.searchKey(Enum.KeyCode.Return)
				assert(w.headerPage.id=="Studio" and x.value==88)
				check(w)
				w:selectTab(4) check(w)
				w:selectTab(2) assert(w.menu.Visible and w.headerPage.item=="Advanced")
				checks.mixed+=1 checks.roundTrips+=1
				close(w)
			end
			checks.layouts+=1
		end
		local w=make("Sidebar","Page")
		w:createTab({text="One"}):createSection({text="Controls"}):createLabel({text="First"})
		w:createTab({text="Two"}):createSection({text="Controls"}):createLabel({text="Second"})
		w:createProfiles()
		w:mount() check(w)
		w:selectTab(2) check(w)
		w:selectTab(3) check(w)
		checks.profile=true
		close(w)
	end)
	for _,w in windows do w:destroy() end
	assert(ok,err)
	return checks
end
