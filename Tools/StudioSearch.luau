-- Client regression for the global search drawer. No file or cloud writes.
return function(module)
	local UI=require(module)
	local Run=game:GetService("RunService")
	local function frame() Run.Heartbeat:Wait() Run.Heartbeat:Wait() end
	local report={}
	for _,layout in ipairs({"Sidebar","Console"}) do
		local w=UI.new({name="SearchCheck",layout=layout,settingsTab=false,sizeX=920,sizeY=570,
			uiScale=layout=="Console" and 120 or 100,pageAnimation="Instant",profileStore={read=function() end,write=function() return true end}})
		local ok,err=pcall(function()
			local count,commands=0,0
			local t=w:createTab({text="Display"})
			local page=t:createSubTab({text="Home"})
			local s=page:createSection({text="Content"})
			local toggle=s:createToggle({text="Captions",id="captions"})
			local hidden=s:branch(toggle):createSlider({text="Caption opacity",id="opacity"})
			local range=s:createRangeSlider({text="Brightness limits",id="limits",default={15,80}})
			local grid=s:createCheckbox({text="Render grid",id="grid"})
			s:createSwitch({text="Render lines",id="lines"})
			s:createLabel({text="Slider help"})
			s:createButton({text="Clear workspace",callback=function() commands+=1 end})
			local actions=s:createButtons({{text="Back",callback=function() commands+=1 end},{text="Next",callback=function() commands+=1 end}})
			local extra=page:createSection({text="Slider examples",position="Right"})
			local unrelated=extra:createLabel({text="Unrelated"})
			local tab=w:createTab({text="Workspace"})
			tab:createSubTab({text="Unrelated",build=function() error("A sibling builder ran") end})
			tab:createSubTab({text="Advanced",searchTerms="mixing equalizer",build=function(p)
				count+=1
				local x=p:createSection({text="List",id="list"})
				x:createLabel({text="Help"})
				local other=p:createSection({text="Levels",position="Right",tabs={"One","Two"},id="levels"})
				local view=other:tab("Two")
				for i=1,32 do view:createSlider({text="Band "..i,id="band"..i}) end
			end})
			local manager=w:createProfiles()
			w:mount()
			manager:save("Mix")
			-- Exercise the real section children, including a grouped row and a disabled branch.
			local full=s.root.Size.Y.Offset
			local original=actions.buttons[2].root.Position
			w:filterPage("slider")
			assert(range.root.Visible and not hidden.root.Visible and not unrelated.root.Visible)
			assert(not extra.root.Visible and s.root.Size.Y.Offset<full and not w.searchExpanded)
			w:filterPage("","RangeSlider")
			assert(range.root.Visible and not toggle.root.Visible and not actions.root.Visible)
			local kinds={"RangeSlider","Checkbox","Checkbox"}
			w:filterPage("",kinds)
			kinds[1]="Label"
			assert(grid.root.Visible and range.root.Visible and not actions.root.Visible and not hidden.root.Visible)
			assert(#w.pageFilter.elements==2 and w.pageFilter.elements[1]=="RangeSlider")
			w:filterPage("render",{"RangeSlider","Checkbox"})
			assert(grid.root.Visible and not range.root.Visible and not w.Flags.lines.root.Visible)
			w:filterPage("",{})
			assert(w.pageFilter==nil and actions.root.Visible)
			assert(not pcall(function() w:filterPage("",{[2]="Slider"}) end))
			w:clearPageFilter()
			w:filterPage("",{"Checkbox","Slider"})
			task.wait(.25)
			assert(w.pageFilterOpen and w.pageFilterHost.Bar.Visible and w.pageFilterHost.Bar.GroupTransparency==0)
			w:filterPage("next")
			assert(actions.root.Visible and actions.buttons[2].root.Visible and not actions.buttons[1].root.Visible)
			assert(actions.buttons[2].root.Size.X.Scale==1 and actions.buttons[2].root.Position.X.Scale==0)
			w:filterPage("missing result")
			assert(w.empty.Visible and not s.root.Visible and not extra.root.Visible)
			local filtered=manager:save("Filtered")
			assert(filtered.values.limits[1]==15 and not manager:export("Filtered"):find("missing result",1,true))
			w:clearPageFilter()
			assert(not w.empty.Visible and s.root.Size.Y.Offset==full and extra.root.Visible)
			assert(actions.buttons[1].root.Visible and actions.buttons[2].root.Position==original and commands==0)
			assert(not toggle.value and not hidden.root.Visible and count==0)
			w:filterPage("slider","Slider")
			assert(w.empty.Visible)
			local function search(q)
				w:openSearch(q) frame()
				assert(w.searchExpanded and w.root.SearchOverlay.Visible)
				return w.searchResults
			end
			local function enter()
				w.searchKey(Enum.KeyCode.Return) frame()
				assert(not w.searchExpanded and w.query.Text=="")
			end
			assert(#search("no match here")==0 and not w.pageFilterOpen and not w.empty.Visible)
			local panel=w.root.SearchOverlay.Panel
			assert(panel.Results.Empty.Visible and panel.Results.Hint.Visible)
			assert(panel.AnchorPoint.X==1 and panel.Position.X.Scale==1)
			assert(panel.AbsoluteSize.X<w.root.AbsoluteSize.X and panel.AbsoluteSize.Y<=w.root.AbsoluteSize.Y)
			w.searchKey(Enum.KeyCode.Down) w.searchKey(Enum.KeyCode.Escape)
			assert(not w.searchExpanded)
			w:openSearch("render")
			task.wait(.25)
			assert(w.searchExpanded and panel.Parent.Visible and panel.GroupTransparency==0)
			w:setSearchFilters({elements={"Checkbox","Switch","Checkbox"}})
			assert(#w.searchResults==2 and panel.Filters.Element.Label.Text=="2 types")
			assert(#w:findControls("render",{element={"Checkbox","Switch"}})==2)
			assert(not pcall(function() w:setSearchFilters({elements={},element="Slider"}) end))
			assert(not pcall(function() w:setSearchFilters({elements={false}}) end))
			w:setSearchFilters({elements={}})
			assert(panel.Filters.Element.Label.Text=="All types")
			w.closeSearch()
			assert(not w.searchExpanded and not panel.Parent.Interactable and not w.query:IsFocused())
			task.wait(.26)
			assert(not panel.Parent.Visible)
			-- A running close must stop even when its replacement is instantaneous.
			w:openSearch("render") task.wait(.22) w.closeSearch()
			w:setAppearanceOptions({motionSpeed="Off"})
			w:openSearch("render") task.wait(.23)
			assert(math.abs(panel.Parent.Dim.BackgroundTransparency-.72)<.001)
			w.closeSearch()
			w:setAppearanceOptions({motionSpeed="Normal"})
			w:filterPage("",{"Checkbox","Slider"}) task.wait(.22) w:clearPageFilter()
			w:setAppearanceOptions({motionSpeed="Off"})
			w:filterPage("",{"Checkbox","Slider"}) task.wait(.22)
			assert(w.pageFilterHost.Bar.GroupTransparency==0 and w.pageFilterHost.Bar.Position.Y.Offset==4)
			w:clearPageFilter()
			w:openSearch("render") w.closeSearch()
			assert(not panel.Parent.Visible)
			w:filterPage("",{"Checkbox","Slider"}) w:clearPageFilter()
			assert(not w.pageFilterHost.Bar.Visible)
			w:setAppearanceOptions({motionSpeed="Normal"})
			local all=#search("")
			local totals=0
			for _,scope in ipairs({"Controls","Pages","Profiles"}) do
				w:setSearchScope(scope)
				assert(#w.searchResults>0)
				for _,item in ipairs(w.searchResults) do assert(item.scope==scope and item.typeName and item.location) end
				totals+=#w.searchResults
			end
			assert(totals==all and count==0 and commands==0)
			assert(not pcall(function() w:setSearchScope("Unknown") end))
			assert(not pcall(function() w:setSearchFilters({currentPage="yes"}) end))
			assert(not pcall(function() w:setSearchFilters({element=1}) end))
			local typeChecks=0
			for _,spec in ipairs({{"Slider","slider",1},{"RangeSlider","slider",1},{"Label","slider",2},
				{"Checkbox","render",1},{"Switch","render",1},{"Button","",3},{"Dropdown","",0}}) do
				local options={element=spec[1]}
				search(spec[2])
				w:setSearchFilters(options)
				local hits=w:findControls(spec[2],options)
				assert(#hits==spec[3] and #w.searchResults==#hits and w.query.Text==spec[2],spec[1])
				for _,item in ipairs(w.searchResults) do assert(item.element==spec[1] and item.scope=="Controls") end
				typeChecks+=1
			end
			assert(count==0 and commands==0 and panel.Results.Empty.Visible)
			w:setSearchScope("Pages")
			assert(not panel.Filters.Visible and #w.searchResults>0)
			w:setSearchScope("All")
			assert(panel.Filters.Visible and #w.searchResults==all and panel.Filters.Element.Label.Text=="All types")
			w.closeSearch()
			assert(#search("caption opacity")==1)
			w:setSearchScope("Pages")
			assert(#w.searchResults==0 and w.query.Text=="caption opacity")
			w:setSearchScope("Controls")
			assert(#w.searchResults==1)
			enter()
			assert(not toggle.value and not hidden.root.Visible and toggle.root:FindFirstChild("SearchHighlight"))
			search("Clear workspace") enter() assert(commands==0)
			assert(#search("equalizer")==1 and count==0,"Search eagerly built a page")
			enter()
			assert(count==1 and w.activeIndex==2 and w.headerPage.item=="Advanced")
			search("")
			w:setSearchFilters({element="Slider"})
			assert(#w.searchResults==33)
			w:setSearchFilters({element="Slider",currentPage=true})
			assert(#w.searchResults==32 and #w:findControls("",{element="Slider",currentPage=true})==32)
			for _,item in ipairs(w.searchResults) do assert(item.current) end
			w:setSearchFilters({element="RangeSlider",currentPage=true})
			assert(#w.searchResults==0 and panel.Results.Empty.Visible)
			assert(#search("")>33 and panel.Filters.Element.Label.Text=="All types")
			local hits=search("band slider")
			assert(#hits==32 and hits[1].current)
			local list=w.root.SearchOverlay.Panel.Results
			local pool=#list:GetChildren()
			assert(pool<=13 and #list:GetDescendants()<100)
			w.searchKey(Enum.KeyCode.PageDown) frame()
			assert(list.CanvasPosition.Y>0)
			w.searchKey(Enum.KeyCode.PageUp) frame()
			assert(list.CanvasPosition.Y==0)
			w.searchKey(Enum.KeyCode.Up) frame()
			assert(list.CanvasPosition.Y>0,"Selection did not scroll")
			enter()
			local row=w.Flags.band32
			assert(row.root.Visible and row.owner.selectedTab=="Two")
			local scroll=row.root:FindFirstAncestorWhichIsA("ScrollingFrame")
			local y=row.root.AbsolutePosition.Y-scroll.AbsolutePosition.Y
			assert(y>=-1 and y+row.root.AbsoluteSize.Y<=scroll.AbsoluteWindowSize.Y+1,"Result outside scroll region")
			search("profile mix") enter()
			assert(w.activeIndex==3 and commands==0)
			search("band 2") w.closeSearch()
			w:setHeader({search=false})
			w:openSearch() assert(not w.searchExpanded)
			w:setHeader({search=true})
			search("band") w:setVisible(false) assert(not w.searchExpanded)
			w:setVisible(true)
			assert(count==1 and #list:GetChildren()==pool)
			w:openSearch("no match here")
			w:setSearchFilters({element="Slider",currentPage=true})
			manager:save("DuringSearch")
			local json=manager:export("DuringSearch")
			w.closeSearch()
			assert(not json:find("equalizer",1,true) and not json:find("no match here",1,true) and not json:find('"currentPage"',1,true))
			-- Recheck the final virtualized row on both sides of the compact breakpoint.
			local fits=0
			for _,size in ipairs({{375,740},{810,330},{1300,840}}) do
				w.viewport.Size=UDim2.fromOffset(size[1],size[2])
				frame()
				for _,percent in ipairs({65,100,150}) do
					w:setScale(percent)
					frame()
					search("band slider")
					w:setSearchFilters({element="Slider"})
					w.searchKey(Enum.KeyCode.Up)
					frame()
					local gap=w.root.AbsolutePosition+w.root.AbsoluteSize-panel.AbsolutePosition-panel.AbsoluteSize
					assert(panel.AbsolutePosition.X>=w.root.AbsolutePosition.X and gap.X>=-1 and gap.Y>=-1)
					local found=false
					for _,item in ipairs(list:GetChildren()) do
						if item.Name=="Result" and item.Visible and item:FindFirstChild("Name").Text=="Band 32" then
							local top=item.AbsolutePosition.Y-list.AbsolutePosition.Y
							found=top>=-1 and top+item.AbsoluteSize.Y<=list.AbsoluteWindowSize.Y+1
						end
					end
					assert(found and #list:GetDescendants()<100,"Last search result clipped or pool exceeded limit")
					fits+=1
					w.closeSearch()
				end
			end
			search("Band 32") enter()
			w:filterPage("Band 32","Slider")
			assert(row.root.Visible and not w.Flags.band31.root.Visible)
			w:selectTab(1)
			assert(not w.pageFilterOpen and toggle.root.Visible and extra.root.Visible)
			report[layout]={rows=#hits,instancesInList=pool,builders=count,callbacks=commands,scopes=4,viewportChecks=fits,elementChecks=typeChecks,pageFilter=true,multiSelect=true,closeMotion=true,motionReversal=true}
		end)
		w:destroy()
		assert(ok,err)
	end
	return report
end
