-- Run from Studio's client during Play. Pass a library ModuleScript and a workload.
-- The full run covers responsive group transitions, exact scale entry and fresh-window restoration.
-- No file or cloud access. Both windows use a disposable memory store.
-- Keep classic timings comparable. Build the feature workload in a separate
-- window after the original control tree is destroyed. Ordinary runs are standalone.
-- The windowDrag.mobile report checks phone and tablet geometry in both orientations.
-- Pair these checks with Studio touch input before reporting mobile coverage.
-- holders.groups verifies menu fallback, saved spacing and a fresh autoload.
-- holders.indicators checks leading dot gaps, compact mark alignment and selection changes.
-- In "all" mode, effects.defaults checks the standalone Classic size and shadow,
-- single-axis overrides, layout reset, automatic blur and saved custom values.
-- Use "all" for release checks. The optional final argument maps project-specific
-- case names to {layout = registeredNameOrPolicy, header = optionalHeader}.
-- The optional "all" pass also loads StudioCoverage, StudioSubtabDrag,
-- StudioSurfaceEffects, StudioPageHolders, StudioPresets, StudioPickerPopups,
-- StudioInlineTabs, StudioCustomization, StudioSettingsReview, StudioWindowDrag, StudioMobileControls,
-- StudioFidelity, StudioRenderers, StudioPerformance, StudioHeaderStyles, StudioEditing and StudioControlInput from this script's parent.
-- Keep the Studio client focused for VirtualInput during the full run.
-- Pass a disposable main example factory as argument 13 for the example-specific
-- performance and profile checks. It mounts the UI once with the supplied store.
local function benchmarkFeatures(Library, options, time, frame, attach)
	local results = {layout = options.layout, records = options.records}
	local function measure(key, count, callback, prepare)
		time(key, count, callback, prepare, results)
	end
	local listItems, tableItems = {}, {}
	for i = 1, options.records do
		local key = "Track " .. i
		listItems[i] = key
		tableItems[i] = {key, tostring(i), i%2 == 0 and "Even" or "Odd"}
	end
	local start = os.clock()
	local w = Library.new({
		name = "LenyFeatureBenchmark", layout = options.layout, dock = options.dock,
		uiScale = options.scale, profileStore = options.storage, settingsTab = false,
		pageAnimation = "Instant", hideAnimation = "Instant", watermark = true,
		design = {ToggleStyle = "Checkbox", SliderStyle = "Meter", DropdownStyle = "Stacked",
			RowHeight = 42, SectionPadding = 14, BorderThickness = 1, ComponentSpacing = 2, FontSize = 14, CornerRadius = 7},
	})
	attach(w)
	local tab = w:createTab({text = "Studio", icon = "grid"})
	local first = tab:createSubTab({text = "Mixer"})
	local controls = first:createSection({text = "Sound", tabs = {"Playback", "Details"}, id = "sound"})
	local main = controls:tab("Playback")
	local parent = main:createToggle({text = "Output", state = true, id = "output"})
	local group = main:branch(parent)
	local child = group:createToggle({text = "Music", style = "Switch", state = true})
	local meter = group:branch(child):createSlider({id = "gain", text = "Level", min = 0, max = 10, step = 0.05})
	local range = main:createRangeSlider({id = "cut", text = "Clip", step = 0.125, style = "Meter"})
	local progress = main:createProgress({id = "bar", text = "Percent"})
	local menu = main:createDropdown({id = "mode", text = "Mode", values = {"Solo", "Group"}})
	local input = controls:tab("Details"):createInput({id = "title", text = "Project", maxLength = 32})
	local side = first:createSection({text = "Navigation", position = "Right"})
	local lock = side:createDockLock()
	local picker = side:createDockPicker()
	local list, data
	local function populate(page)
		local left = page:createSection({text = "Queue"})
		local right = page:createSection({text = "Tracks", position = "Right"})
		list = left:createListBox({id = "queue", text = "Queue", values = listItems, rows = 5})
		data = right:createDataTable({id = "tracks", text = "Tracks", columns = {"Name", "Index", "Group"}, values = tableItems, rows = 5})
	end
	local browser = tab:createSubTab({text = "Browser", build = options.onDemand and populate or nil})
	if not options.onDemand then populate(browser) end
	w:mount()
	results.mount = math.round((os.clock()-start)*1000000)
	results.initialInstances = #w.screenGui:GetDescendants()
	assert(parent.style == "Checkbox" and child.style == "Switch" and menu.style == "Stacked")
	assert((data == nil) == options.onDemand, "Unexpected browser construction")
	frame()
	measure("sectionTab", 6, function(j) controls:selectTab(j%2 == 1 and "Details" or "Playback") end)
	measure("branch", 8, function(j) parent:set(j%2 == 0, true) end)
	assert(meter.root.Visible and not input.root.Visible)
	measure("decimal", 24, function(j) meter:set(j*0.05, true) end)
	measure("decimalRange", 16, function(j) range:set({j*0.125, j+0.375}, true) end)
	measure("progress", 24, function(j) progress:set(j*4) end)
	measure("watermark", 6, function(j) w:setWatermark(j%2 == 0, "Take " .. j) end)
	measure("dockLock", 4, function() lock:press() end)
	assert(not w.dockLocked and w.dockUI.drag.Visible and not picker.readOnly)
	controls:selectTab("Details")
	measure("input", 12, function(j) input:set("Take " .. j, true) end)
	start = os.clock()
	w.tabRows[2].select()
	results.openBrowser = math.round((os.clock()-start)*1000000)
	frame()
	results.instances = #w.screenGui:GetDescendants()
	measure("listFilter", 4, function(j) list:filter(j%2 == 0 and "" or "Track 1") end)
	measure("tableFilter", 4, function(j) data:filter(j%2 == 0 and "" or "Even") end)
	measure("tableSort", 4, function(j) data:sortBy(2, j%2 == 0) end)
	local last = listItems[#listItems]
	assert(data.root.Body.Items[last].Position.Y.Offset == 0, "Numeric sort mismatch")
	assert(data:filter("Odd") == math.ceil(options.records/2), "Partial search mismatch")
	data:filter("")
	assert(list:filter("missing") == 0 and list:filter("") == options.records)
	measure("selection", 8, function(j) data:set(listItems[j%2 == 0 and 1 or #listItems], true) end)
	list:set(last)
	meter:set(3.75)
	range:set({0.125, 4.875})
	menu:set("Group")
	parent:set(false)
	lock:press()
	assert(w.dockLocked and not w.dockUI.drag.Visible and picker:open() == false)
	local savedDock = w.dock
	assert(w:setDock(savedDock == "Right" and "Top" or "Right") == false and w.dock == savedDock)
	measure("snapshot", 4, function() w.SaveManager:getSavedData("New") end)
	local profile = w.SaveManager:save("New")
	assert(profile.values.bar == nil and profile.layout.dockLocked)
	results.profileBytes = #w.SaveManager:export("New")
	local function disturb()
		if w.dockLocked then lock:press() end
		w:setDock(savedDock == "Right" and "Left" or "Right")
		w:setWatermark(false)
		parent:set(true)
		meter:set(0)
		range:set({0, 1})
		menu:set("Solo")
		controls:selectTab("Playback")
		input:set("")
		data:clearSort()
		list:set("")
		data:set("")
	end
	-- Mutate before each sample, outside the timed interval. Repeated loads
	-- of unchanged values would miss most layout, sorting and redraw work.
	measure("load", 1, function() w.SaveManager:load("New") end, disturb)
	assert(w.dockLocked and lock.value and picker.readOnly and w.dock == savedDock)
	assert(w.watermark and w.watermarkFrame.Visible and not parent.value)
	assert(controls.selectedTab == "Details" and input.value == "Take 12")
	assert(data.value == listItems[1] and data.sortColumn == 2 and data.descending and list.value == last)
	assert(meter.value == 3.75 and range.value[1] == 0.125 and range.value[2] == 4.875 and menu.value == "Group")
	assert(progress.value == 96)
	frame()
	results.restorePassed = true
	return results
end

-- Omit layout for Sidebar or pass false to measure just the classic workload.
return function(module, tabs, pages, rows, samples, onDemand, dock, scale, layout, records, includeVariants, projectLayouts, mainFactory)
	assert(tabs >= 2 and pages >= 2 and rows >= 4 and rows % 4 == 0 and samples >= 1, "Use at least two tabs, two pages per tab and a multiple of four rows.")
	if layout == nil then layout = "Sidebar" end
	records = records or 100
	assert(records%1 == 0 and records >= 2, "Use an integer record count of at least two")
	local Library = require(module)
	local window
	local run = game:GetService("RunService")
	local function frame() run.Heartbeat:Wait() end
	local function test()
		local output = {}
		local function measure(key, count, callback, beforeSample, destination)
			local times = {}
			for warmup = 1, 2 do
				if beforeSample then beforeSample() end
				callback(warmup)
			end
			for i = 1, samples do
				frame()
				if beforeSample then beforeSample() end
				local start = os.clock()
				for j = 1, count do callback(j) end
				times[i] = math.round((os.clock() - start) * 1000000 / count)
			end
			local target = destination or output
			target[key] = table.concat(times, ",")
		end
		local picks = {"One","Two","Three","Four"}
		local storage = {read = function() return nil end, write = function() return true end}
		local changes = 0
		local function changed() changes += 1 end
		local start = os.clock()
		window = Library.new({name = "LenyPerformanceCheck", title = "Leny performance check",
			dock = dock, uiScale = scale, settingsTab = false, profileStore = storage, pageAnimation = "Instant"})
		local w = window
		local last, first, slider, dropdown
		for t = 1, tabs do
			local tab = w:createTab({text = "Tab "..t, icon = "grid"})
			for p = 1, pages do
				local function populate(page)
					local section
					for i = 1, rows do
						if i%12==1 then section = page:createSection({text = "Section "..math.ceil(i/12)}) end
						local id = t.."/"..p.."/"..i
						if i%4 == 1 then
							local c=section:createToggle({id=id,text="Switch "..i,callback=changed})
							first=first or c
						elseif i%4 == 2 then
							local c=section:createSlider({id=id,text="Level "..i,default=40})
							slider=slider or c
						elseif i%4 == 3 then
							if not dropdown then
								dropdown=section:createThemePicker({id=id,text="Choice "..i})
							else
								section:createDropdown({id=id,text="Choice "..i,list=picks,default="One"})
							end
						else
							last=section:createLabel({id=id,text="Note "..i})
						end
					end
				end
				local page = tab:createSubTab({text = "Page "..p, build = onDemand and populate or nil})
				if not onDemand then populate(page) end
			end
		end
		w:mount()
		output.mount=math.round((os.clock()-start)*1000000)
		output.initialInstances=#w.screenGui:GetDescendants()
		if onDemand then
			assert(w.Flags["1/1/1"] and not w.Flags["1/2/1"],"An unopened page was built")
			frame()
			start=os.clock()
			w.tabRows[2].select()
			output.firstOpen=math.round((os.clock()-start)*1000000)
			-- Visit all remaining pages before timing repeat operations.
			for t=1,tabs do
				w:selectTab(t)
				for p=1,pages do w.tabRows[p].select() end
				frame()
			end
			w:selectTab(1)
			w.tabRows[1].select()
		end
		local count = 0
		for _ in pairs(w.Flags) do count+=1 end
		assert(count==tabs*pages*rows,"Missing controls")
		frame()
		output.instances=#w.screenGui:GetDescendants()
		local function sub(n) w.tabRows[n].select() end
		local function visible(area,item)
			local pos,dim=area.AbsolutePosition,area.AbsoluteSize
			local at,size=item.AbsolutePosition,item.AbsoluteSize
			return at.Y>=pos.Y-2 and at.Y+size.Y<=pos.Y+dim.Y+2 and at.X>=pos.X-2 and at.X+size.X<=pos.X+dim.X+2
		end
		w:selectTab(tabs)
		sub(pages)
		frame()
		output.selectedRail=visible(w.rail,w.nav[tabs].button)
		output.selectedPage=visible(w.sidebar,w.tabRows[pages].button)
		local function bottom(area) area.CanvasPosition=Vector2.new(1000000,1000000) end
		bottom(w.rail) bottom(w.sidebar) bottom(w.content)
		frame()
		output.lastRail=visible(w.rail,w.nav[tabs].button)
		output.lastPage=visible(w.sidebar,w.tabRows[pages].button)
		output.lastControl=visible(w.content,last.root)
		local full=w.content.CanvasSize.Y.Offset
		w.query.Text="Note "..rows
		frame() frame()
		assert(last.root.Visible and w.content.CanvasSize.Y.Offset<full,"Filter missed final row")
		w.query.Text=""
		frame() frame()
		assert(w.content.CanvasSize.Y.Offset==full,"Clearing search did not restore height")
		local finalSlider=w.Flags[tabs.."/"..pages.."/"..(rows-2)]
		measure("pageFilter",4,function(j)
			local labels=j%2==0
			w:filterPage("",labels and "Label" or "Slider")
			assert(last.root.Visible==labels and finalSlider.root.Visible~=labels,"Nonmatching controls stayed on the page")
		end)
		measure("pageMulti",4,function(j)
			w:filterPage("",j%2==0 and {"Slider","Label"} or {"Slider","Dropdown"})
			assert(last.root.Visible==(j%2==0) and finalSlider.root.Visible)
		end)
		w:clearPageFilter()
		assert(last.root.Visible and finalSlider.root.Visible and w.content.CanvasSize.Y.Offset==full)
		assert(w.Flags[tabs.."/"..pages.."/"..rows]==last)
		w:selectTab(1)
		frame()
		measure("tab",4,function(j) w:selectTab(j%2==1 and tabs or 1) end)
		measure("page",10,function(j) sub(j%2==1 and pages or 1) end)
		measure("layout",12,function() w:layout() end)
		measure("filter",6,function(j)
			local query = j%2==1 and "note" or ""
			for _,s in ipairs(w.active.columns[1]) do s:layout(query) end
		end)
		-- Measure full navigation search separately from the page-local filter.
		measure("globalSearch",3,function(j)
			local matches=w:findControls(j%2==1 and "slider" or "note")
			assert(#matches>0 and matches[1].current,"Search ranking mismatch")
		end)
		-- Scope timing uses a fixed query. Release keyboard focus before yielding
		-- so typing in the Play client cannot change the benchmark input.
		w:openSearch("note")
		w.query:ReleaseFocus(false)
		frame()
		assert(w.searchExpanded and w.query.Text=="note","Search was interrupted before the scope workload")
		output.searchResults=#w.searchResults
		output.searchInstances=#w.root.SearchOverlay.Panel.Results:GetDescendants()
		assert(output.searchResults>0 and output.searchInstances<100,"Result pool grew with the dataset")
		measure("searchScope",4,function(j)
			local pageOnly=j%2==1
			w:setSearchScope(pageOnly and "Pages" or "Controls")
			local expected=pageOnly and 0 or output.searchResults
			assert(w.searchExpanded and w.query.Text=="note","Search was interrupted during the scope workload")
			assert(#w.searchResults==expected,("Search scope %s returned %d entries, expected %d"):format(
				pageOnly and "Pages" or "Controls",#w.searchResults,expected))
		end)
		assert(#w.root.SearchOverlay.Panel.Results:GetDescendants()==output.searchInstances)
		w:openSearch("")
		w.query:ReleaseFocus(false)
		measure("searchElement",4,function(j)
			local current=j%2==0
			w:setSearchFilters({element="Slider",currentPage=current})
			assert(#w.searchResults==(current and rows/4 or tabs*pages*rows/4),"Exact slider count mismatch")
		end)
		output.pageSliders=#w.searchResults
		measure("searchMulti",4,function(j)
			local current=j%2==0
			w:setSearchFilters({elements={"Slider","Label"},currentPage=current})
			assert(#w.searchResults==(current and rows/2 or tabs*pages*rows/2),"Combined filter count mismatch")
		end)
		output.pageCombined=#w.searchResults
		assert(#w.root.SearchOverlay.Panel.Results:GetDescendants()==output.searchInstances)
		w.closeSearch()
		measure("slider",32,function(j) slider:set(j,true) end)
		local popup=require(module.Components.Popup)
		measure("dropdown",1,function() dropdown:open() end)
		output.menuInstances=#dropdown.panel:GetDescendants()
		popup.close(w,1,true)
		frame() frame()
		measure("theme",2,function(j) w:setPreset(j%2==1 and "Iris" or "Default") end)
		measure("font",2,function(j) w:setLabelFont("Controls",{size=j%2==1 and 14 or 15}) end)
		measure("snapshot",6,function() w.SaveManager:getSavedData("Test") end)
		first:set(true)
		w.SaveManager:save("Profile")
		first:set(false)
		local before=changes
		measure("load",1,function() w.SaveManager:load("Profile") end)
		assert(first.value==true and changes-before==(samples+2)*tabs*pages*(rows/4),"Callback or restore mismatch")
		assert(w.hideAnimation=="Zoom")
		if layout then
			window:destroy()
			window = nil
			frame() frame()
			output.features = benchmarkFeatures(Library, {
				dock = dock, scale = scale, layout = layout, records = records,
				storage = storage, onDemand = onDemand == true,
			}, measure, frame, function(current) window = current end)
		end
		if includeVariants then
			if window then window:destroy() window=nil end
			frame() frame()
			local result={layout=layout or "Sidebar",count=0}
			local startTime=os.clock()
			window=Library.new({layout=result.layout,settingsTab=false,uiScale=scale,profileStore=storage,
				pageAnimation="Instant",saveDesign=true,name="VariantBenchmark"})
			local v=window
			local p=v:createTab({text="Library"}):createSubTab({text="Elements"})
			local cards={}
			for i=1,#Library.types.Section do
				cards[i]=p:createSection({text="Section "..i,type=i,position=i%2==1 and "Left" or "Right"})
				result.count+=1
			end
			for _,family in ipairs({"Checkbox","Switch","Button","Slider","RangeSlider","Dropdown","ColorPicker","Input","Divider","Progress","Curve","ItemGrid","BarChart","BindTable","Segments","IconStrip","Keybind"}) do
				for i=1,#Library.types[family] do
					local c=cards[result.count%#cards+1]
					local o={id=family..i,text=family.." "..i,type=i}
					if family=="Segments" then o.items={"A","B"} end
					if family=="IconStrip" then o.items={"grid","eye"} end
					if family=="ItemGrid" then o.items={"A","B","C","D","E","F","G"} end
					if family=="BarChart" then o.items={{id="A",value=35},{id="B",value=80}} end
					if family=="Button" then o.callback=function() end end
					if family=="Dropdown" then o.list=picks o.default="Two" end
					if family=="RangeSlider" then o.default={20,80} end
					c["create"..family](c,o)
					result.count+=1
				end
			end
			v:mount()
			result.mount=math.round((os.clock()-startTime)*1000000)
			result.instances=#v.screenGui:GetDescendants()
			local function time(name,reps,fn,prepare) measure(name,reps,fn,prepare,result) end
			local f=v.Flags
			time("keybindVisibility",#Library.types.Keybind,function(j) local bind=f["Keybind"..j] bind:setListed(not bind.listed) end)
			f.Keybind2:setListed(false)
			v:setWatermark(true,"Reading width")
			time("watermark",3,function(j) v:setWatermarkStyle(j) end)
			v:setTitleEffect("Wave")
			time("checkbox",#Library.types.Checkbox,function(j) f["Checkbox"..j]:press() end)
			time("slider",#Library.types.Slider,function(j) f["Slider"..j]:set(4*j,true) end)
			time("picker",#Library.types.ColorPicker,function(j) f["ColorPicker"..j]:open() end)
			time("pickerPopup",#Library.pickerPopupTypes,function(j)
				v:setPickerPopupType(j)
				f.ColorPicker1:open()
			end)
			v:setPickerPopupType(nil)
			time("menu",#Library.types.Dropdown,function(j) f["Dropdown"..j]:open() end)
			require(module.Components.Popup).close(v,1,true)
			time("exportDesign",3,function() v:exportDesign() end)
			f.Checkbox1:set(true,true)
			f.Input1:set("Saved",true)
			v.SaveManager:save("Variant")
			result.profileBytes=#v.SaveManager:export("Variant")
			time("restore",1,function() v.SaveManager:load("Variant") end,function()
				f.Checkbox1:set(false,true)
				f.Input1:set("Changed",true)
				v:setWatermarkStyle(1) v:setTitleEffect("Still") f.Keybind2:setListed(true)
			end)
			result.restorePassed=f.Checkbox1.value==true and f.Input1.value=="Saved" and not f.Keybind2.listed and v.watermarkStyle==3 and v.titleEffect=="Wave"
			assert(result.restorePassed and result.count==356,"Variant benchmark failed")
			output.variants=result
		end
		if includeVariants then
			if window then window:destroy() window=nil end
			frame()
			local metrics={}
			local startTime=os.clock()
			local ui=Library.new({layout="Console",quickProfiles=true,sizeX=960,sizeY=640,profileStore=storage,settingsTab=false,animation=0})
			window=ui
			local p=ui:createTab({text="Bench"}):createSubTab({text="Panels"})
			local l=p:createSection({text="Editor"})
			local r=p:createSection({text="Details",position="Right"})
			local curve=l:createCurve({text="Curve",id="bench.curve"})
			local items={}
			for i=1,math.min(500,records) do items[i]={id="Entry "..i,group=i%2==0 and "Even" or "Odd"} end
			local grid=l:createItemGrid({text="Grid",items=items})
			local chart=r:createBarChart({text="Rounds",items={{id="A",value=12},{id="B",value=30},{id="C",value=45}}})

			local mode=l:createSegments({text="Mode",items={"A","B"}})
			local strip=l:createIconStrip({text="View",items={"grid","eye"}})
			local function action(label) return {text=label,callback=function() end} end
			local actions=r:createButtonColumns({{action("Low"),action("Medium")},{action("High")}})
			ui:bindKey({id="test.bind",default="V"})
			l:createBindTable({text="Keys"})
			ui:mount()
			metrics.mount=math.round((os.clock()-startTime)*1000000)
			metrics.instances=#ui.screenGui:GetDescendants()
			local function sample(name,n,fn) measure(name,n,fn,nil,metrics) end
			sample("controlPadding",8,function(i) ui:setControlPadding("bench.curve",{left=i,top=i,bottom=1,right=3}) end)
			sample("compactHeader",4,function(i) ui:setHeader({showTopBar=i%2==0}) end)
			sample("layoutOnly",4,function(i) ui:setLayoutPreset(({"Onyx","Cobalt","Jade","Classic"})[i],"Layout only") end)
			ui:setLayoutPreset("Onyx","Layout only")
			sample("sidebarIdentity",4,function(i) ui:setHeader({showFooter=i%2==0,showBadge=i%2==0}) end)
			ui:setLayoutPreset("Classic","Layout only")
			sample("buttonColumns",20,function(i) actions[i%2+1]:press(1) end)
			sample("columnFilter",4,function(i)
				if i%2==1 then ui:filterPage("Medium","Button") else ui:clearPageFilter() end
			end)
			sample("sectionTitles",4,function(i) ui:setAppearanceOptions({headingPlacement=i%2==1 and "Above" or "Inside"}) end)
			sample("windowEffects",12,function(i) ui:setSurfaceEffects({window="Both",windowGlowOpacity=12+i}) end)
			sample("curve",20,function(i) curve:setPoint(3,i/20,true) end)
			sample("gridFilter",4,function(i) grid:filter("",i%2==0 and "Even" or "All") end)
			sample("barUpdate",20,function(i) chart:setValues({i,20-i,15},true) end)

			sample("selectors",20,function(i) mode:set(i%2==0 and "B" or "A",true) strip:set(i%2==0 and "eye" or "grid",true) end)
			-- Measure each appearance operation on real bound controls. Restore the same
			-- style before timing profile load so paired runs start in a known state.
			sample("style",4,function(i) ui:setStyleMode(({"Ribbon","Frost","Terminal","Classic"})[i]) end)
			sample("geometry",4,function(i) ui:setLayoutMode(({"Shelf","Bookends","Crossbar","Console"})[i]) end)
			sample("spacing",4,function(i) ui:setSpacing({SectionPadding=8+i,ComponentSpacing=i}) end)
			sample("header",6,function(i) ui:setHeader({order=i,tabLeft=10+i,tabRight=14+i,tabTop=i,tabBottom=8+i,subtabs=i%2==1 and "Dock" or "Page"}) end)
			sample("holder",5,function(i)
				ui:setHeader({tabHeight=40+i,tabWidthPercent=70+i,tabPaddingX=i*2,tabPaddingY=i,tabGap=2+i,tabRadius=i*2,tabIconGap=i+1,subtabIconGap=i,
					subtabDotGap=i*2,autoExpandGroups=i%2==0})
				ui:setDockSize(141+i,54+i)
			end)
			sample("pageAlignment",4,function(i) ui:setHeader({tabAlign=({"Auto","Left","Center","Right"})[i]}) end)
			sample("pickerOrder",5,function(i) ui:setPickerOrder(i) end)
			sample("motion",4,function(i) ui:setAppearanceOptions({motionSpeed=i%2==1 and "Quick" or "Normal",feedback=i%2==1 and "Sweep" or "By variant"}) end)
			sample("background",4,function(i) ui.Theme:setTheme("PageTransparency",i/10) end)
			sample("inlineHeader",4,function(i)
				ui:setHeader({subtabs="Page header",subtabType=i%2==0 and 13 or 12,
					titlePlacement=i%2==0 and "Tab holder" or "Top bar",headerLine=i%2==1,rowLines=i%2==1})
			end)
			ui:setHeader({subtabs="Page"})
			sample("pickerPopupType",#Library.pickerPopupTypes,function(i) ui:setPickerPopupType(i) end)
			sample("pageStyle",#Library.subtabStyles,function(i) ui:setHeader({subtabType=i}) end)
			sample("effects",4,function(i)
				local mode=({"Off","Shadow","Glow","Both"})[i]
				ui:setSurfaceEffects({controls=mode,subtabs=mode,tabs=mode,sections=mode})
			end)
			sample("glowOpacity",12,function(i) ui:setSurfaceEffects({glowOpacity=30+i}) end)
			local mgr=ui.SaveManager
			mgr:save("Studio")
			sample("flyout",3,function() ui:openProfiles() require(module.Components.Popup).close(ui,1,true) end)
			measure("restore",1,function() mgr:load("Studio") end,function() curve:setPoint(3,.1,true) ui:setSurfaceEffects(nil) ui:setPickerPopupType(1) ui:setHeader({subtabType=1,tabIconGap=0,subtabIconGap=0,subtabDotGap=0,autoExpandGroups=true,tabAlign="Auto",titlePlacement="Top bar",headerLine=true}) end,metrics)
			metrics.restorePassed=ui:getControlPadding("bench.curve").left==8 and ui.headingPlacement=="Inside" and ui:getSurfaceEffects().windowGlowOpacity==24 and ui.header.tabAlign=="Right" and ui.pickerPopupType==#Library.pickerPopupTypes and ui.header.titlePlacement=="Tab holder" and not ui.header.headerLine and ui:getSurfaceEffects().glowOpacity==42 and ui.header.subtabType==#Library.subtabStyles and curve.value[3]==1 and strip.value=="eye" and mode.value=="B" and ui.design.SectionPadding==12 and ui.Theme.PageTransparency==.4 and ui.header.subtabs=="Page" and ui.header.tabBottom==14 and ui.header.tabGap==7 and ui.header.tabIconGap==6 and ui.header.subtabIconGap==5 and ui.header.subtabDotGap==10 and ui.header.autoExpandGroups==false and ui.header.tabWidthPercent==75 and ui:getDockSize()==146 and ui.pickerOrder[1]=="Code"
			assert(metrics.restorePassed,"Interactive profile mismatch")
			output.interactive=metrics
		end
		if includeVariants then
			if window then window:destroy() window=nil end
			local simple=Library.new({name="DirectTabs",layout=layout,settingsTab=false,profileStore=storage,pageAnimation="Instant"})
			window=simple
			for i=1,2 do
				local tab=simple:createTab({text="Panel "..i})
				local group=tab:createSection({text="Items"})
				for j=1,12 do group:createLabel({text="Item "..j}) end
			end
			simple:mount()
			measure("directTab",8,function(i) simple:selectTab(i%2+1) end)
			assert(simple.directTab and not simple.sidebar.Visible and #simple.tabRows==0)
			output.directSearch=#simple:findControls("Item 12")
			assert(output.directSearch==2)
			-- Time each design on the same two short pages, separate from dense search.
			measure("layoutPreset",#Library.layoutPresets,function(i)
				simple:setLayoutPreset(Library.layoutPresets[i])
				assert(simple.directTab and not simple.sidebar.Visible)
			end)
		end
		-- An exhaustive pass can run once per batch, or with this single call.
		if includeVariants=="all" then
			if window then window:destroy() window=nil end
			output.fidelity=require(script.Parent.StudioFidelity)(module)
			output.renderers=require(script.Parent.StudioRenderers)(module)
			output.editing=require(script.Parent.StudioEditing)(module)
			output.coverage=require(script.Parent.StudioCoverage)(module)
			output.subtabDrag=require(script.Parent.StudioSubtabDrag)(module)
			output.effects=require(script.Parent.StudioSurfaceEffects)(module)
			output.holders=require(script.Parent.StudioPageHolders)(module)
			output.presets=require(script.Parent.StudioPresets)(module)
			output.pickerPopups=require(script.Parent.StudioPickerPopups)(module)
			output.inlineTabs=require(script.Parent.StudioInlineTabs)(module)
			output.customization=require(script.Parent.StudioCustomization)(module)
			output.windowDrag=require(script.Parent.StudioWindowDrag)(module,projectLayouts)
			output.mobileControls=require(script.Parent.StudioMobileControls)(module)
			output.settingsReview=require(script.Parent.StudioSettingsReview)(module)
			output.headerStyles=require(script.Parent.StudioHeaderStyles)(module)
			output.performance=require(script.Parent.StudioPerformance)(module,mainFactory)
			if mainFactory then
				output.mainExample=require(script.Parent.StudioSampleSweep)(mainFactory)
				assert(output.mainExample.workspaceRestored,"Main example section and graph checks did not run")
			end
			output.controlInput=require(script.Parent.StudioControlInput)(module)
			assert(not next(output.controlInput.failures),game:GetService("HttpService"):JSONEncode(output.controlInput.failures))
		end
		return output
	end
	local ok,result=pcall(test)
	if window then window:destroy() end
	frame() frame()
	assert(ok,result)
	return result
end
