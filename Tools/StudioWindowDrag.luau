-- Client integration test. Capture the real drag handlers on a disposable copy.
-- Simulate start, movement and release without modifying the installed library.
-- Verify native pointer routing separately in Play as described in Checks.md.
return function(module,projectLayouts,includeMobile)
	-- Full DevKit checks include touch fixtures. Generated projects pass their scope.
	if includeMobile==nil then includeMobile=true end
	local copy=module:Clone()
	copy.Name="MoveWindowTestLibrary"
	copy.Parent=script
	local w
	local function run()
		local Library=require(copy)
		local Utility=require(copy.Modules.Utility)
		local original=Utility.drag
		local bindings={}
		function Utility:drag(window,object,move,canStart,finish)
			bindings[object]={move=move,canStart=canStart,finish=finish}
			return original(self,window,object,move,canStart,finish)
		end
		local raw
		w=Library.new({name="WindowDragTest",title="Move window",sizeX=680,sizeY=450,quickProfiles=true,
			settingsTab=false,pageAnimation="Instant",animation=0,
			profileStore={read=function() return raw end,write=function(value) raw=value return true end}})
		Utility.drag=original
		local tab=w:createTab({text="Components"})
		tab:createSubTab({text="General",icon="grid"}):createSection({text="Main"}):createSlider({id="level",text="Level"})
		tab:createSubTab({text="Details"}):createSection({text="Other"})
		w:createTab({text="Single"}):createSection({text="Direct"})
		local typography=w:createTab({text="Typography"})
		typography:createSubTab({text="General"}):createSection({text="Main"})
		typography:createSubTab({text="Colors",group="Appearance"}):createSection({text="Other"})
		w:mount()
		local root,ui=w.root,w.dockUI
		-- Use a fixed logical viewport so a small display still has room to move.
		root.Parent.Size=UDim2.fromOffset(1200,850)
		task.wait()
		w:applyLayout({x=.5,y=.5})
		local report={presets=0,layouts=0,custom=0,docked=0,protected=0,
			byPreset={},byLayout={},byCustom={},input="Simulated handlers"}
		assert(w.smoothDragging and w.dragSmoothing==110,"Smooth dragging defaults")
		report.smoothDragging=true
		local function center(obj) return obj.AbsolutePosition+obj.AbsoluteSize*.5 end
		local function check(target,dx,hit)
			hit=hit or target
			local origin=center(hit)
			local drag=assert(bindings[target],target.Name.." has no drag binding")
			assert(hit.Visible and target.Visible and target.Active and hit.AbsoluteSize.X>0 and hit.AbsoluteSize.Y>0
				and (not drag.canStart or drag.canStart(origin)),target.Name.." rejected")
			local start=root.AbsolutePosition
			local delta=Vector2.new(dx,dx/2)
			w.drag={object=target,finish=drag.finish}
			drag.move(origin,origin)
			drag.move(origin+delta,origin)
			w:stopDrag()
			-- A smooth drag reaches its target after release. Bound the wait so a
			-- missing drag handler still fails instead of stalling the whole suite.
			local deadline=os.clock()+1
			while w.smoothDragging and (root.AbsolutePosition-start-delta).Magnitude>=1 and os.clock()<deadline do
				game:GetService("RunService").Heartbeat:Wait()
			end
			local moved=root.AbsolutePosition-start
			assert(not w.drag and (moved-delta).Magnitude<1,target.Name.." drag distance "..tostring(moved))
			return {target=target.Name,dx=moved.X,dy=moved.Y}
		end
		-- These are deterministic geometry checks. A simulator or device must
		-- separately deliver InputObjects through the visible hit targets.
		local viewports={
			phoneLandscape=Vector2.new(750,323), phonePortrait=Vector2.new(390,736),
			tabletLandscape=Vector2.new(1024,710), tabletPortrait=Vector2.new(768,966),
		}
		report.mobile={viewports={},cases=0,input="Simulated handlers"}
		local function viewport(v)
			root.Parent.Size=UDim2.fromOffset(v.X,v.Y)
			task.wait()
			w:applyLayout({width=612,height=470,x=.5,y=.5,uiScale=100})
			assert((root.Parent.AbsoluteSize-v).Magnitude<1,"Unexpected viewport")
		end
		local function resize(dx,dy)
			local grip=root.WindowResize
			local binding=assert(bindings[grip],"Missing resize binding")
			local origin=center(grip)
			local pos,size=root.AbsolutePosition,root.AbsoluteSize
			local start=origin-root.Parent.AbsolutePosition
			local bounds=root.Parent.AbsoluteSize
			assert(grip.Visible and grip.Active and start.X>=0 and start.Y>=0
				and start.X<bounds.X and start.Y<bounds.Y,"Resize corner inaccessible")
			w.drag={object=grip,finish=binding.finish}
			binding.move(origin,origin)
			binding.move(origin+Vector2.new(dx,dy),origin)
			w:stopDrag(origin+Vector2.new(dx,dy))
			local actual=root.AbsoluteSize-size
			assert(not w.drag and root.AbsolutePosition==pos,"Resize moved the top left or stayed active")
			local edge=pos-root.Parent.AbsolutePosition+root.AbsoluteSize
			assert(edge.X<=bounds.X+.5 and edge.Y<=bounds.Y+.5,"Resize escaped safe area")
			return actual
		end
		local function verifyTitle()
			local holder=ui.dockTitle
			if not holder.Visible then return end
			local p,s=holder.AbsolutePosition,holder.AbsoluteSize
			local x,y=w.title.AbsolutePosition-p,w.title.AbsoluteSize
			assert(w.title.Parent==holder and holder.ClipsDescendants and x.X>=-1 and x.Y>=-1
				and x.X+y.X<=s.X+1 and x.Y+y.Y<=s.Y+1,"Title escaped the primary rail")
			if ui.tabs.Visible and ui.tabs.AbsoluteSize.X>0 and ui.tabs.AbsoluteSize.Y>0 then
				local start,extent=ui.tabs.AbsolutePosition,ui.tabs.AbsoluteSize
				local overlap=math.min(p.X+s.X,start.X+extent.X)-math.max(p.X,start.X)
				local height=math.min(p.Y+s.Y,start.Y+extent.Y)-math.max(p.Y,start.Y)
				assert(overlap<=1 or height<=1,"Dock title overlaps the subtab holder")
			end
		end
		local function mobile(item)
			item.mobile={}
			for name,v in pairs(viewports) do
				report.mobile.viewports[name]={v.X,v.Y}
				local ok,problem=pcall(function()
					viewport(v)
					w:setHeader({showTopBar=true})
					task.wait()
					verifyTitle()
					local surface=w.title.Visible and w.title or root.TitleBar
					local move=check(surface==w.title and surface.Parent or surface,4,surface)
					local delta=resize(-32,-16)
					assert(delta==Vector2.new(-32,-16),"Shrink failed "..tostring(delta))
					w:setHeader({showTopBar=false})
					task.wait()
					verifyTitle()
					local compact=check(root.MoveWindow,-4)
					assert(resize(32,16)==-delta,"Grow failed")
					item.mobile[name]={target=move.target,dx=move.dx,dy=move.dy,
						grip=compact.dx,resizeX=delta.X,resizeY=delta.Y}
					report.mobile.cases+=1
				end)
				assert(ok,name.." "..tostring(problem))
			end
			viewport(Vector2.new(1200,850))
		end
		-- A preset combines a layout and header settings. Exercise both catalogs
		-- independently so adding a layout without a preset still adds a test.
		local function sweep(kind,name,configure)
			local ok,result=pcall(function()
				w:setHeader({showTopBar=true})
				configure()
				task.wait()
				verifyTitle()
				local target=w.title.Visible and w.title.Parent or root.MoveWindow
				local item={normal=check(target,24,w.title.Visible and w.title or nil)}
				w:setHeader({showTopBar=false})
				task.wait()
				item.compact=check(root.MoveWindow,-24)
				if w.title.Visible then
					check(w.title.Parent,24,w.title)
					check(root.MoveWindow,-24)
					item.compactTitle=true
				end
				if includeMobile then mobile(item) end
				w:setHeader({showTopBar=true})
				return item
			end)
			assert(ok,kind.." "..name.." failed window drag: "..tostring(result))
			return result
		end
		for _,name in ipairs(Library.layoutPresets) do
			local item=sweep("Preset",name,function() w:setLayoutPreset(name) end)
			if item.normal.target=="DockTitle" then report.docked+=1 end
			report.byPreset[name]=item
			report.presets+=1
		end
		w:setLayoutPreset("Classic")
		for _,name in ipairs(Library.layouts) do
			report.byLayout[name]=sweep("Layout",name,function()
				w:setLayoutMode(name)
				w:setHeader({titlePlacement="Tab holder"})
			end)
			report.layouts+=1
		end
		-- Application registrations live on the supplied module. Resolve them
		-- there before applying each project-specific layout to the isolated copy.
		local Policy=require(module.Modules.LayoutPolicy)
		for name,case in pairs(projectLayouts or {}) do
			assert(type(name)=="string" and name~="" and type(case)=="table" and case.layout,
				"Supply projectLayouts as a map from test names to {layout=..., header=...}")
			report.byCustom[name]=sweep("Custom",name,function()
				w:setLayoutPreset("Classic")
				local layout=case.layout
				if type(layout)=="string" then
					if not Library.hasLayout(layout) then
						local policy=Policy.resolve(layout)
						Library.registerLayout(layout,policy)
					end
				else
					layout=Policy.resolve(layout)
				end
				w:setLayoutMode(layout)
				if case.header then w:setHeader(case.header) end
			end)
			report.custom+=1
		end
		w:setLayoutPreset("Onyx")
		w:setHeader({showTopBar=true,configs=true,search=true})
		task.wait()
		local accepts=bindings[root.TitleBar].canStart
		local top=assert(bindings[root],"Missing top area binding").canStart
		for _,item in ipairs({w.profileButton,root.TitleBar.SearchSlot,w.pageFilterHost.Filter,ui.selector,ui.subtabGrip}) do
			assert(item.Visible and not accepts(center(item)) and not top(center(item)),item.Name.." must keep input")
			report.protected+=1
		end
		local gap=(ui.selector.AbsolutePosition+ui.selector.AbsoluteSize+ui.subtabGrip.AbsolutePosition)*.5
		assert(accepts(gap),"Unused selector space should allow movement")
		-- The toolbar sits above both inline subtabs and direct pages. Check
		-- rendered geometry, including the return trip, at the actual UI scale.
		report.toolbarGaps={}
		local function verifyGap(key)
			task.wait()
			local line=root.HeaderLine
			local gap=(w.content.AbsolutePosition.Y-line.AbsolutePosition.Y-line.AbsoluteSize.Y)/w.scale.Scale
			assert(w.sideToolbar and gap>=7 and gap<=17,key.." toolbar gap "..tostring(gap))
			report.toolbarGaps[key]=gap
		end
		verifyGap("inline")
		w:selectTab(2)
		verifyGap("direct")
		w:setHeader({headerLine=false})
		verifyGap("noDivider")
		w:setHeader({headerLine=true})
		check(ui.dockTitle,24)
		w:selectTab(1)
		verifyGap("returnToInline")
		w:setHeader({showTopBar=false})
		check(ui.dockTitle,-24)
		check(root.MoveWindow,24)
		w:setLayoutPreset("Classic")
		w:setHeader({showTopBar=false,format="Breadcrumb",subtabs="Dock",tabDisplay="Icons",titlePlacement="Top bar"})
		task.wait()
		check(w.breadcrumb,-24)
		local position=root.AbsolutePosition
		w.SaveManager:save("Moved")
		check(root.MoveWindow,24)
		w.SaveManager:load("Moved")
		task.wait()
		assert((root.AbsolutePosition-position).Magnitude<1,"Saved position changed")
		report.restored=true
		-- Keep icon and caption together when content has spare horizontal space.
		w:setHeader({showTopBar=true,tabDisplay="Grouped",titlePlacement="Tab holder",subtabs="Page",subtabType=3,tabAlign="Left"})
		local function measured(entry,icon)
			return (entry.label.AbsolutePosition.X-icon.AbsolutePosition.X-icon.AbsoluteSize.X)/w.scale.Scale
		end
		-- Lock both grips without disabling ordinary tab selection or window dragging.
		local placement=w.header.subtabs
		w:chooseDockLock(true)
		assert(not ui.drag.Visible and not ui.subtabGrip.Visible and w:setDock("Right")==false)
		w:setHeader({subtabs="Dock"})
		assert(w.header.subtabs==placement,"Locked subtab moved")
		w:chooseDockLock(false)
		assert(ui.drag.Visible,"Missing unlocked grip")
		report.dockLock=true
		w:selectTab(3)
		task.wait()
		local general,dropdown=w.tabRows[1].label,w.tabRows[2].label
		assert(general.TextSize==dropdown.TextSize and general.FontFace==dropdown.FontFace,"Dropdown and plain subtab fonts differ")
		assert(general.UITextSizeConstraint.MaxTextSize==dropdown.UITextSizeConstraint.MaxTextSize,"Tab size cap differs")
		report.subtabFontSize=general.TextSize
		w:selectTab(1)
		report.iconGaps={}
		for _,n in ipairs({0,4,20}) do
			w:setHeader({tabIconGap=n,subtabIconGap=n,tabAlign=n==4 and "Auto" or "Left"})
			task.wait()
			local a,b=w.nav[1],w.tabRows[1]
			assert(math.abs(measured(a,a.active)-n)<1.1,"Tab icon gap")
			assert(math.abs(measured(b,b.icon)-n)<1.1 and b.label.TextXAlignment==Enum.TextXAlignment.Left,"Subtab icon gap")
			assert(not w.tabRows[2].icon,"Text-only subtab acquired an icon")
			table.insert(report.iconGaps,n)
		end
		assert(not pcall(w.setHeader,w,{subtabIconGap=21}))
		w:setHeader({tabIconGap=7,subtabIconGap=3})
		w:setPageAnimation("Adaptive")
		w.SaveManager:save("Navigation")
		w:setHeader({tabIconGap=0,subtabIconGap=20})
		w:setPageAnimation("Fade")
		w.SaveManager:load("Navigation")
		assert(w.header.tabIconGap==7 and w.header.subtabIconGap==3 and w.pageAnimation=="Adaptive","Navigation restore")
		local Motion=require(copy.Components.PageMotion)
		local disabled=w.UI.Motion.disabled
		report.pageTransitions=0
		for _,name in ipairs(Motion.styles) do
			w:setPageAnimation(name)
			w:visitSearchResult(1,"Details")
			w:visitSearchResult(1,"General")
			Motion.stop(w)
			assert(not w.pageMotion and w.active.root.Position==UDim2.fromOffset(0,0),name.." interrupted")
			report.pageTransitions+=1
		end
		w.UI.Motion.disabled=true
		w:setPageAnimation("Adaptive")
		w:selectTab(2)
		assert(not w.pageMotion,"Reduced motion should bypass page transitions")
		w:selectTab(1)
		w.UI.Motion.disabled=disabled
		w:setPageAnimation("Instant")
		w:setLayoutPreset("Classic")
		-- Generated projects sample once, then retain the same public palette IDs.
		local presets=require(copy.Themes.Presets)
		local names=presets.names
		assert(names[1]=="Default" and table.find(names,"Light") and table.find(names,"Midnight"),"Missing standard theme")
		local seen={}
		for _,name in ipairs(names) do
			assert(presets.has(name) and not seen[name],"Unknown or duplicate palette "..name)
			seen[name]=true
		end
		w:setPreset("Light")
		assert(w.Theme.Page.G>.55,"Light surface")
		w:setPreset("Midnight")
		assert(w.Theme.Page.G<.55 and w.Theme.Section.G>w.Theme.Page.G,"Midnight palette")
		-- Legacy profiles keep their individual colors and explicit font sizes.
		assert(not seen.Dark and not presets.has("Dark"),"Retired preset was registered")
		w:setLabelFont("Controls",{size=13})
		w:setLabelFont("Window title",{size=17})
		local previous=w.SaveManager:save("Legacy palette")
		local accent=w.Theme.PrimaryColor
		previous.theme.Preset="Dark"
		w:setPreset("Light")
		w:setLabelFont("Controls",{size=15})
		w:setLabelFont("Window title",{size=15})
		w.SaveManager:load("Legacy palette")
		assert(w.Theme.Preset=="Default" and w.Theme.PrimaryColor==accent,"Legacy palette restore")
		assert(w.UI.faces.Controls.size==13 and w.UI.faces["Window title"].size==17,"Font override restore")
		w:setLabelFont("Controls",nil)
		w:setLabelFont("Window title",nil)
		local started=os.clock()
		for _=1,10 do
			local old=w.Theme.Preset
			local picked=w:randomPreset()
			assert(picked~=old and seen[picked] and w.Theme.Preset==picked,"Random theme did not change")
		end
		report.themes={count=#names,legacyRestored=true,fontRestored=true,randomSamples=10,randomMeanUs=math.round((os.clock()-started)*100000)}
		-- A recipe may point to a palette absent from the ten visible choices.
		w:setPreset("Forest")
		w.SaveManager:save("Style base")
		w:setPreset("Light")
		w.SaveManager:load("Style base")
		assert(w.Theme.Preset=="Forest","Style base reload")
		w:setPreset("Default")
		assert(w.Theme.Page==w.defaults.Page and w.Theme.PrimaryColor==w.defaults.PrimaryColor,"Default color restore")
		report.themes.restored=true
		if not includeMobile then report.mobile=nil return report end
		local function rotateTo(v,expected)
			root.Parent.Size=UDim2.fromOffset(v.X,v.Y)
			-- Deferred signals and lazy GUI layout can take separate frames.
			for _=1,12 do
				task.wait()
				if root.Parent.AbsoluteSize==v and root.AbsoluteSize==expected then return end
			end
			error("Rotation to "..tostring(v).." expected "..tostring(expected).." got "..tostring(root.AbsoluteSize))
		end
		-- Resize each constrained axis, reload it, then rotate back to desktop.
		for name,v in pairs({phoneLandscape=viewports.phoneLandscape,phonePortrait=viewports.phonePortrait}) do
			viewport(v)
			local before=w:getLayout()
			local landscape=v.X>v.Y
			resize(landscape and 0 or -18,landscape and -14 or 0)
			local pos,size=root.AbsolutePosition,root.AbsoluteSize
			local saved=w:getLayout()
			assert(saved.width==before.width and saved.height==before.height,"Desktop dimensions changed")
			assert((landscape and saved.compactHeight==size.Y) or (not landscape and saved.compactWidth==size.X))
			w.SaveManager:save(name)
			w:resetLayout()
			assert(not w:getLayout().compactHeight and not w:getLayout().compactWidth)
			w.SaveManager:load(name)
			task.wait()
			assert((root.AbsolutePosition-pos).Magnitude<1 and root.AbsoluteSize==size,name.." profile mismatch")
			local start=root.AbsoluteSize
			resize(-5000,-5000)
			assert(root.AbsoluteSize==Vector2.new(landscape and 460 or 344,landscape and 286 or 388),"Minimum size")
			resize(5000,5000)
			assert(root.AbsoluteSize.X>=start.X and root.AbsoluteSize.Y>=start.Y,"Expansion limit")
			w.SaveManager:load(name)
			rotateTo(Vector2.new(1200,850),Vector2.new(612,470))
			rotateTo(v,size)
		end
		report.mobile.restored=true
		-- At the smallest supported height only the long axis can shrink.
		viewport(Vector2.new(710,272))
		local delta=resize(-24,-24)
		assert(math.abs(delta.X+24)<1.1 and math.abs(delta.Y)<1,"Scaled phone limits")
		report.mobile.scaled=true
		viewport(Vector2.new(500,410))
		w:setLayoutMode("Sidebar")
		w:setHeader({titlePlacement="Tab holder",title="An unusually long window title that must stay within the rail",subtabs="Dock"})
		for _,side in ipairs({"Left","Right"}) do
			w:setDock(side)
			task.wait()
			verifyTitle()
			assert(ui.dockTitle.Visible and w.title.TextWrapped and w.title.TextScaled)
			assert(ui.dockTitle.AbsoluteSize.X<=w.rail.AbsoluteSize.X+1)
			assert(ui.tabs.AbsolutePosition.Y<=ui.dockTitle.AbsolutePosition.Y+1,"Phantom subtab margin")
		end
		w:setHeader({titlePlacement="Top bar"})
		assert(not w.title.TextScaled and not w.title.TextWrapped,"Compact font leaked")
		report.mobile.titleBounds=true
		return report
	end
	local ok,result=xpcall(run,debug.traceback)
	if w then w:destroy() end
	copy:Destroy()
	assert(ok,result)
	return result
end
