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
			fn()
			local us=math.round((os.clock()-start)*1000000)
			debug.profileend()
			if j>2 then table.insert(samples,us) end
			if after then after(j) end
		end
		table.sort(samples)
		local r={min=samples[1],median=samples[math.ceil(#samples/2)],max=samples[#samples],n=#samples}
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
	local ok,err=xpcall(function()menus() if factory then full() end end,debug.traceback)
	if w then w:destroy() end
	if not ok then error(err,0) end
	return results
end