-- Client benchmark. Durations are microseconds per call, excluding frame waits.
-- The optional factory mounts a disposable copy of MainExample using the supplied adapter.
return function(lib, factory)
	local Leny=require(lib)
	local popup=require(lib.Components.Popup)
	local w
	local store={read=function()end, write=function()return true end}
	local results={}
	local function measure(label, fn, after, n)
		local samples={}
		for j=1,(n or 11)+2 do
			task.wait()
			debug.profilebegin(label)
			local start=os.clock()
			fn(j)
			local us=math.round((os.clock()-start)*1000000)
			debug.profileend()
			if j>2 then table.insert(samples,us) end
			if after then after(j) end
		end
		table.sort(samples)
		local r={min=samples[1],median=samples[math.ceil(#samples/2)],p95=samples[math.ceil(#samples*.95)],max=samples[#samples],n=#samples}
		results[label]=r
		return r
	end
	local function close() popup.close(w,1,true) end
	local function menus()
		w=Leny.new({name="LenyTimingReview",settingsTab=false,profileStore=store})
		w.screenGui.DisplayOrder=-20
		local card=w:createTab({text="Test"}):createSection({text="Menus"})
		local controls={}
		for _,n in ipairs({8,80,240}) do
			local opts={}
			for i=1,n do opts[i]=string.format("Option %03d",i) end
			table.insert(controls,card:createDropdown({id="d"..n,text="Items "..n,values=opts,search=true,default=opts[1]}))
		end
		local pages={}
		for p=1,10 do
			local opts={}
			for i=1,24 do opts[i]="Group "..p.." item "..i end
			pages[p]={text="Group "..p,values=opts}
		end
		table.insert(controls,card:createDropdown({id="paged240",text="240 paged",pages=pages,searchAll=true}))
		table.insert(controls,card:createThemePicker({id="theme",text="Theme"}))
		local picker=card:createPicker({id="color",text="Color",default=Color3.new(1,1,1)})
		w:mount()
		task.wait(.25)
		for _,row in ipairs(controls)do
			local nodes
			local r=measure(row.id,function()row:open()end,function()nodes=#row.panel:GetDescendants() close() end)
			r.nodes=nodes
		end
		local nodes
		local r=measure("picker",function()picker:open()end,function()nodes=#w.overlays[1].Panel:GetDescendants() close() end)
		r.nodes=nodes
		-- Fractional positions, end clamps and selection after filtering across pages.
		local checks=0
		for _,scale in ipairs({65,100,125,150}) do
			w:setScale(scale)
			task.wait()
			for _,row in ipairs({controls[3],controls[4]}) do
				row:open()
				task.wait(.3)
				local list=row.panel.List
				local search=row.panel.SearchBar.Search
				local last=row==controls[3] and "Option 240" or "Group 1 item 24"
				local function count()
					local n=0
					for _,b in ipairs(list:GetChildren()) do
						if b:IsA("TextButton") and b.Visible then n+=1 end
					end
					return n
				end
				assert(count()<=8,"Unbounded row pool")
				list.CanvasPosition=Vector2.new(0,1e6)
				task.wait() task.wait()
				local button=list:FindFirstChild(last)
				assert(button and button.Visible,"Missing last item at "..scale.."%")
				assert(math.abs(button.AbsolutePosition.Y+button.AbsoluteSize.Y-list.AbsolutePosition.Y-list.AbsoluteSize.Y)<3,"End gap")
				list.CanvasPosition=Vector2.new(0,math.floor(28*8.5*w.scale.Scale))
				task.wait() task.wait()
				local first=row==controls[3] and "Option 009" or "Group 1 item 9"
				assert(list:FindFirstChild(first),"Fractional scrolling skipped a visible item")
				search.Text="Missing item"
				task.wait()
				assert(count()==0 and list.Empty.Visible,"Empty result")
				local target=row==controls[3] and "Option 240" or "Group 10 item 24"
				search.Text=target
				task.wait() task.wait()
				assert(count()==1 and list:FindFirstChild(target).Visible,"Stale search")
				row:set(target,true)
				search.Text=""
				task.wait()
				assert(row.value==target and count()<=8)
				row:set(row==controls[3] and "Option 001" or "Group 1 item 1",true)
				close()
				checks+=1
			end
		end
		results.scrollChecks=checks
		w:setScale(100)
		-- Reuse only the same committed swatch and a compatible arrangement.
		local reopens=0
		for id in ipairs(Leny.pickerPopupTypes) do
			w:setPickerPopupType(id)
			picker:open()
			local panel=w.overlays[1].Panel
			panel.Value.TextBox.Text="invalid"
			close()
			assert(not w.colorDraft and not panel.Parent)
			picker:open()
			assert(w.overlays[1].Panel==panel and panel.Value.TextBox.Text=="#FFFFFF","Stale picker "..id)
			close()
			reopens+=1
		end
		results.pickerReopens=reopens
		local old=w.pickerCache.panel
		picker:set(Color3.fromHex("2173A8"),.24,true)
		picker:open()
		assert(old~=w.overlays[1].Panel and w.colorDraft.alpha==.24,"Picker value invalidation")
		close()
		old=w.pickerCache.panel
		w:setPickerOrder("Code first")
		picker:open()
		assert(old~=w.overlays[1].Panel,"Picker order invalidation")
		close()
		local retained=w.pickerCache.panel
		w:destroy()
		assert(not w.pickerCache and #retained:GetChildren()==0,"Cached picker leaked")
		w=nil
	end
	local function liveBindings()
		w=Leny.new({name="LenyBindingCheck",settingsTab=false,profileStore=store,pageAnimation="Instant"})
		w.screenGui.DisplayOrder=-20
		local home=w:createTab({text="Home"}):createSection({text="Main"})
		local other=w:createTab({text="Other"}):createSection({text="Controls"})
		local a=home:createLabel({text="Original needle"})
		local b=other:createLabel({text="Other needle"})
		local theme=w.Theme
		local function swatch(row)
			local frame=Instance.new("Frame")
			frame.Parent=row.root
			theme:bind(frame,{BackgroundColor3="PrimaryColor"})
			return frame
		end
		local visible,hidden,rebound=swatch(a),swatch(b),swatch(b)
		local callbacks=0
		local function changed() callbacks+=1 end
		local flag=other:createCheckbox({text="Enabled",type=1,state=true,callback=changed})
		local items={"One","Two","Three","Four","Five","Six","Seven"}
		local pick=other:createSegments({text="Choice",items={"One","Two"},callback=changed})
		local strip=other:createIconStrip({text="Icons",items={"grid","eye"},callback=changed})
		local grid=other:createItemGrid({text="Tiles",items=items,callback=changed})
		local chart=other:createBarChart({text="Bars",type=1,items={{id="A",value=4},{id="B",value=2}},callback=changed})
		w:mount()
		local initial=w:findControls("needle")
		assert(#initial==2 and initial[1].control==a and initial[1].current)
		initial[1].title="edited result"
		assert(w:findControls("needle")[1].title==a.text,"Search result escaped into index")
		a:set("Renamed label")
		assert(#w:findControls("needle")==1 and w:findControls("renamed")[1].control==a)
		local notified=0
		theme:onChanged(function(key) if key=="PrimaryColor" then notified+=1 end end)
		for i=1,12 do
			theme:setTheme("PrimaryColor",Color3.fromRGB(i*10,60,180))
			assert(visible.BackgroundColor3==theme.PrimaryColor)
		end
		theme:bind(rebound,{BackgroundColor3="Muted"})
		local muted=Color3.fromRGB(182,162,211)
		theme:setTheme("Muted",muted)
		assert(notified==12,"Missing palette event")
		w:selectTab(2)
		assert(hidden.BackgroundColor3==theme.PrimaryColor and rebound.BackgroundColor3==muted,"Stale page colors")
		assert(w:findControls("needle",{currentPage=true})[1].control==b)
		w:selectTab(1)
		w.SaveManager:save("Repeat")
		callbacks=0
		w.SaveManager:load("Repeat")
		assert(callbacks==5,"Same-value restore lost callbacks")
		flag:set(false,true) pick:set("Two",true) strip:set("eye",true)
		grid:set("Seven",true) chart:set("B",true)
		callbacks=0
		w.SaveManager:load("Repeat")
		assert(callbacks==5 and flag.value and pick.value=="One" and strip.value=="grid")
		assert(grid.value=="One" and grid.page==1 and chart.value=="A")
		chart:setValues({1,4},true)
		assert(chart.root.Plot.Bar1.Fill.Size.Y.Scale==.25,"Unchanged selection hid a data refresh")
		w:selectTab(2)
		assert(hidden.BackgroundColor3==theme.PrimaryColor and rebound.BackgroundColor3==theme.Muted)
		results.liveBindings={colorChanges=notified,restored=callbacks,search=true}
		w:destroy()
		assert(not next(theme._bindings) and not next(theme._pages or {}))
		w=nil
	end
	local function full()
		w=factory(store)
		w.screenGui.DisplayOrder=-20
		task.wait(.3)
		local layouts,refresh=0,0
		local layout,refreshDock=w.layout,w.refreshDock
		w.layout=function(...)layouts+=1 return layout(...) end
		w.refreshDock=function(...)refresh+=1 return refreshDock(...) end
		local function test(which)
			local manager=w.SaveManager
			local start=manager:save(which)
			local num=0
			for _ in pairs(w.Flags)do num+=1 end
			local records=0
			for _ in pairs(start.values) do records+=1 end
			local s=measure(which.."Snapshot",function() manager:getSavedData(which) end)
			s.flags=num s.values=records s.nodes=#w.screenGui:GetDescendants()
			s.bytes=#manager:export(which)
			measure(which.."Save",function()manager:save(which,true) end)
			local bundle=manager:export(which,true)
			s.designBytes=#bundle
			assert(s.designBytes>s.bytes and not start.design,"Expected lightweight gallery preference")
			assert(not manager.profiles[which:lower()].design,"Export changed the profile")
			local layoutCount,dockCount
			local t=measure(which.."Load",function()layouts,refresh=0,0 manager:load(which) end,function()layoutCount,dockCount=layouts,refresh end)
			t.layouts=layoutCount t.docks=dockCount
		end
		test("Start")
		local function visit(window)
			local count = 0
			for index in ipairs(window.searchData) do
				window:selectTab(index)
				local pages = {}
				for _, row in ipairs(window.tabRows) do
					if row.select then table.insert(pages, row.select) end
				end
				for _, selectPage in ipairs(pages) do
					selectPage()
					if window.active.rebuildPreview then task.wait() end
					count += 1
				end
				if #pages == 0 then count += 1 end
			end
			window:selectTab(1)
			task.wait()
			return count
		end
		results.pages=visit(w)
		task.wait(.3)
		test("Full")
		-- Keep active-page work separate from the first reveal after editing.
		assert(w:visitSearchResult(1,"General"))
		task.wait(.35)
		local palette=w.Theme
		local original=palette.PrimaryColor
		local count
		local lookup=measure("FullLookup",function(i)
			count=#w:findControls(i%2==0 and "Slider" or "Theme")
		end,function() assert(count>0,"Missing search results") end,21)
		lookup.entries=#w:findControls("")
		measure("FullAccent",function(i)
			palette:setTheme("PrimaryColor",Color3.fromRGB(120+i,156,235))
		end,nil,21)
		local start=os.clock()
		assert(w:visitSearchResult(1,"Section layout") and w:visitSearchResult(1,"General"))
		results.firstReturnUs=math.round((os.clock()-start)*1000000)
		task.wait(.35)
		measure("FullNavigation",function(i)
			assert(w:visitSearchResult(1,i%2==0 and "General" or "Section layout"))
		end,nil,21)
		assert(w:visitSearchResult(1,"General"))
		palette:setTheme("PrimaryColor",original)
		task.wait(.3)
		assert(#w.recentPreviews==2,"Unbounded gallery")
		local archived=0
		for _ in pairs(w.previewFlags) do archived+=1 end
		results.archived=archived
		assert(archived>0 and results.FullSnapshot.values>2000)
		local before=results.FullSnapshot.nodes
		visit(w)
		task.wait()
		results.secondTour=#w.screenGui:GetDescendants()
		visit(w)
		task.wait(.4)
		results.thirdTour=#w.screenGui:GetDescendants()
		assert(results.thirdTour<=results.secondTour+10,"Repeated gallery growth "..before.." "..results.secondTour.." "..results.thirdTour)
		-- Optional client timing suite. Run after the growth checks so the
		-- animation frames do not affect the repeated-tour measurements.
		local visibility = script.Parent:FindFirstChild("StudioVisibility")
		if visibility then
			local measureVisibility = require(visibility)
			assert(w:visitSearchResult(1,"General"))
			task.wait(.35)
			results.visibility = measureVisibility(w,3)
			assert(w:visitSearchResult(2,"1   "..Leny.animations[1]))
			task.wait(.4)
			results.visibilityMotion = measureVisibility(w,3,{"Zoom","Slide right","Fade"})
		end
		local id="motion.0.Slider.1"
		local key="0   "..Leny.animations[0]
		local function motion(n)
			assert(w:visitSearchResult(2,n.."   "..Leny.animations[n]))
			task.wait()
		end
		assert(w.previewFlags[id],"First page still mounted")
		local found=false
		for _,entry in ipairs(w:findControls("slider")) do
			if entry.page==key and entry.control and entry.control.id==id then found=true end
		end
		assert(found,"Archived control missing from search")
		w:selectPaddingControl(id)
		w:setControlPadding(id,{left=6})
		motion(0)
		assert(w:getControlPadding(id).left==6)
		local moved=w.active.columns[1][1]
		assert(moved.grip and moved.dockSide==1,"Motion card needs a working grip")
		moved:dock("Right",1)
		local cardId=moved.id
		w.Flags[id]:set(77)
		w.Flags["motion.0.ItemGrid.1"]:filter("Mint")
		w.Flags["motion.0.BarChart.replay"]:press()
		local bar=w.Flags["motion.0.BarChart.1"].items[1].value
		motion(1) motion(2)
		assert(not w.Flags[id] and w.previewFlags[id] and w.SaveManager.pending[id]==77)
		local retired=w.SaveManager:save("Retired")
		assert(retired.layout.sectionDock[cardId].side==2,"Missing placement for retired section")
		motion(0)
		assert(w.dockCards[cardId].dockSide==2 and w.dockCards[cardId].dockOrder==1,"Retired section moved back")
		results.sectionRecycled=true
		assert(w.Flags[id].value==77 and w.Flags["motion.0.ItemGrid.1"].matchCount==1)
		assert(w.Flags["motion.0.BarChart.1"].items[1].value==bar)
		results.recycled=true
		w:destroy()
		w=nil
	end
	local ok,err=xpcall(function()liveBindings() menus() if factory then full() end end,debug.traceback)
	if w then w:destroy() end
	if not ok then error(err,0) end
	return results
end