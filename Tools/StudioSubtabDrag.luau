-- Exercise the same hit testing and commit used on pointer release. Time only
-- successful drops, excluding frame waits, profile I/O and setup.
return function(module)
	local L=require(module)
	local Drag=require(module.Components.SubtabDrag)
	local windows={}
	local function make(settings,shared)
		local raw
		local w=L.new({name="TabDrop"..#windows,animation=0,sizeX=840,sizeY=590,
			settingsTab=settings,appearanceSettings=settings,header={subtabs="Dock"},
			profileStore=shared or {read=function() return raw end,write=function(v) raw=v return true end}})
		table.insert(windows,w)
		local t=w:createTab({text="Tabs"})
		t:createSubTab({text="First"})
		local p=t:createSubTab({text="Second"})
		p:createSection({text="Values",id="values"}):createSlider({text="Amount",id="amount",default=13,min=0,max=100})
		w:mount()
		if settings then assert(w:openSettings("Header")) w:selectTab(1) end
		w.tabRows[2].select()
		return w
	end
	local report={layouts=0,roundTrips=0,pageUs=0,dockUs=0,rejected=0}
	local function point(box,x)
		return box.AbsolutePosition+box.AbsoluteSize*Vector2.new(x or .5,.5)
	end
	local function reject(w,pos)
		local before=w.header.subtabs
		assert(not Drag.drop(w,pos) and w.header.subtabs==before,"unexpected drop")
		report.rejected+=1
	end
	local function transfer(w,t,name)
		local sm,tm=w.SaveManager,t.SaveManager
		sm:save(name)
		assert(tm:import(sm:export(name))==name)
		tm:load(name)
		assert(t.pageTabs==w.pageTabs and t.header.subtabs==w.header.subtabs,"placement "..name)
		assert(t.Flags.amount.value==w.Flags.amount.value,"slider "..name)
		assert(t.header.subtabType==w.header.subtabType,"holder "..name)
		report.roundTrips+=1
	end
	local function run()
		local w,t=make(true),make(true)
		local ui=w.dockUI
		local edges={"Left","Top","Right","Bottom","Outside"}
		local outside=Vector2.new(-9999,-9999)
		local control=w.Flags["header.subtabs"]
		assert(control,"Settings control")
		for i,layout in ipairs(L.layouts) do
			w:setLayoutMode(layout)
			w:setHeader({subtabs="Dock",subtabType=(i-1)%#L.subtabStyles+1,tabLeft=13,tabRight=17,tabGap=6})
			w:setDock(edges[1+(i-1)%#edges],.01,.02,"Left")
			w.Flags.amount:set(i*5)
			task.wait()
			local current=w.headerPage
			assert(ui.subtabGrip.Visible,"missing grip "..layout)
			reject(w,point(ui.tabs))
			reject(w,outside)
			local pos=point(ui.page,.76)
			local at=os.clock()
			assert(Drag.drop(w,pos),"page "..layout)
			report.pageUs+=os.clock()-at
			task.wait()
			assert(w.pageTabs and control.value=="Page" and w.headerPage==current,"selection "..layout)
			assert(w.header.tabLeft==13 and w.header.tabRight==17 and w.header.tabGap==6,"spacing")
			assert(w.sidebar.AbsolutePosition.X+w.sidebar.AbsoluteSize.X<=ui.subtabGrip.AbsolutePosition.X+1,"overlap")
			reject(w,point(ui.page,.76))
			transfer(w,t,"Page "..i)
			w:setDockLocked(true)
			assert(not ui.subtabGrip.Visible,"locked grip")
			reject(w,point(ui.surface))
			w:setDockLocked(false)
			task.wait()
			pos=point(ui.surface)
			at=os.clock()
			assert(Drag.drop(w,pos),"dock "..layout)
			report.dockUs+=os.clock()-at
			assert(not w.pageTabs and control.value=="Dock" and w.headerPage==current,"return "..layout)
			assert(w.Flags.amount.value==i*5,"value changed")
			transfer(w,t,"Dock "..i)
			report.layouts+=1
		end
		-- A plain library can save Dock before its first drag, even without Settings.
		local raw
		local shared={read=function() return raw end,write=function(v) raw=v return true end}
		local plain,fresh=make(false,shared),make(false)
		local sm=plain.SaveManager
		sm:save("Original")
		task.wait()
		assert(Drag.drop(plain,point(plain.dockUI.page)),"standalone placement")
		transfer(plain,fresh,"Standalone")
		report.standalone=fresh.pageTabs
		sm:load("Original")
		assert(not plain.pageTabs,"profile saved before first drag did not restore Dock")
		report.original=true
		local Http=game:GetService("HttpService")
		local old=Http:JSONDecode(sm:export("Original"))
		old.name,old.layout.header="Legacy",nil
		sm:import(Http:JSONEncode(old))
		plain:setHeader({subtabs="Page"})
		sm:load("Legacy")
		assert(not plain.pageTabs,"old profile without a header")
		report.legacy=true
		sm:setAutoload("Original")
		assert(sm.active=="Legacy","changing autoload replaced the active profile")
		sm:load("Original")
		sm:setAutoSave(true,.5)
		task.wait()
		assert(Drag.drop(plain,point(plain.dockUI.page)))
		plain.Flags.amount:set(81)
		task.wait(.8)
		sm:setAutoSave(false)
		local snapshot=sm:export("Original")
		assert(not snapshot:find("SubtabGrip",1,true) and not snapshot:find("SubtabTarget",1,true)
			and not snapshot:find("SubtabPreview",1,true),"transient UI in a profile")
		plain:destroy()
		local rebuilt=make(false,shared)
		assert(rebuilt.pageTabs and rebuilt.Flags.amount.value==81,"autosave and autoload")
		assert(not rebuilt.root:FindFirstChild("SubtabTarget") and not rebuilt.root:FindFirstChild("SubtabPreview"))
		local rm=rebuilt.SaveManager
		rm:setAutoSave(true,.5)
		task.wait()
		assert(Drag.drop(rebuilt,point(rebuilt.dockUI.surface)))
		task.wait(.8)
		rm:setAutoSave(false)
		rebuilt:destroy()
		local docked=make(false,shared)
		assert(not docked.pageTabs and docked.Flags.amount.value==81,"return drag without value changes")
		report.autoReload=true
		t:setHeader({subtabs="Dock"})
		t:setDockLocked(true)
		t.SaveManager:load("Page 1")
		assert(not t.pageTabs and t.dockLocked,"profile bypassed an enforced lock")
		report.pinned=true
		report.pageUs=math.round(report.pageUs*1e6/report.layouts)
		report.dockUs=math.round(report.dockUs*1e6/report.layouts)
	end
	local ok,err=pcall(run)
	for _,w in ipairs(windows) do if w.screenGui.Parent then w:destroy() end end
	assert(ok,err)
	return report
end
