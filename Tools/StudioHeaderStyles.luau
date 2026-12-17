-- Check title placement on every policy, actual divider objects and the
-- junction between a rounded section and its decoration after live restyles.
return function(module)
	local UI=require(module)
	local report={layouts=0,lines=0,positions=0,corners=0}
	local w=UI.new({name="HeaderStyles",appearanceSettings=true,saveDesign=true,quickProfiles=true,
		animation=0,pageAnimation="Instant",header={subtabs="Dock",titlePlacement="Top bar"},sizeX=860,sizeY=625,
		profileStore={read=function() end,write=function() return true end}})
	local function run()
		local tab=w:createTab({text="Demo",category="Library"})
		local p=tab:createSubTab({text="General"})
		local card=p:createSection({text="Diamond",type=2})
		card:createCheckbox({text="Show",state=true})
		local row=card:createSlider({text="Level"})
		local plain=p:createSection({text="Plain",position="Right"})
		plain:createLabel({text="Top"})
		local lower=plain:createSlider({text="Value"})
		tab:createSubTab({text="Other"}):createSection({text="Options"})
		local direct=w:createTab({text="Direct",indent=true})
		direct:createSection({text="Single"})
		w:mount()
		local bar=w.root.TitleBar
		local ui=w.dockUI
		assert(w.title.Parent==bar and w.header.titlePlacement=="Top bar")
		assert(card.root.Diamond and not card.root:FindFirstChild("Accent"))
		for _,name in ipairs({"Coral","Pill","Signal","Bookends","Ribbon","Orchid"}) do
			w:setStyleMode(name)
			assert(plain.displayType==nil or plain.displayType==1,name.." title")
			assert(not plain.root:FindFirstChild("Accent") and not plain.root:FindFirstChild("Band"),name)
		end
		report.headings=6
		for _,corner in ipairs({"Square","Round","Soft","Default","Round"}) do
			w:setAppearanceOptions({corners=corner})
			assert((card.root:FindFirstChild("Accent")~=nil)==(corner=="Square"),corner)
			assert(card.root.Diamond and not row.rule.Visible)
			report.corners+=1
		end
		assert(w:openSettings("Header"))
		local f=w.Flags
		f["header.titlePlacement"]:set("Tab holder")
		assert(w.title.Parent==ui.dockTitle and ui.dockTitle.Visible)
		for _,key in ipairs({"headerLine","railLine","sidebarLine","rowLines"}) do
			f["header."..key]:set(false)
			assert(not w.header[key])
			report.lines+=1
		end
		w:selectTab(1)
		assert(not ui.railLine.Visible and not ui.line.Visible and not w.root.HeaderLine.Visible and not lower.rule.Visible)
		w.SaveManager:save("Clean")
		w:setHeader({titlePlacement="Top bar",railLine=true,sidebarLine=true,headerLine=true,rowLines=true})
		assert(w.title.Parent==bar and ui.line.Visible and ui.railLine.Visible and w.root.HeaderLine.Visible and lower.rule.Visible)
		w.SaveManager:load("Clean")
		assert(w.title.Parent==ui.dockTitle and not w.header.railLine and not w.header.rowLines and not w.header.headerLine and not w.header.sidebarLine)
		assert(f["header.titlePlacement"].value=="Tab holder" and not f["header.rowLines"].value)
		report.profile=true
		for _,layout in ipairs(UI.layouts) do
			w:setLayoutMode(layout)
			for _,placement in ipairs({"Dock","Page","Page header"}) do
				w:setHeader({subtabs=placement,subtabType=12})
				assert(not ui.line.Visible and not ui.railLine.Visible)
				local title=ui.dockTitle
				local r=w.rail
				if title.Visible then
					local start=title.Position+ui.surface.Position
					local x,y=start.X.Offset,start.Y.Offset
					assert(r.Position.X.Offset>=x+title.Size.X.Offset or r.Position.Y.Offset>=y+title.Size.Y.Offset,layout.." title overlaps tabs")
					assert(w.title.Parent==title and title.ClipsDescendants)
					if title.Size.X.Offset<76 then
						assert(title.Size.X.Offset==r.Size.X.Offset and w.title.TextWrapped and w.title.TextScaled)
					end
					report.positions+=1
				else assert(w.title.Parent==bar) end
				assert(w.profileButton.Visible and bar.SearchSlot.Visible)
				assert(w.header.titlePlacement=="Tab holder" and w.title.Text==w.header.title)
			end
			report.layouts+=1
		end
		w:setLayoutMode("Sidebar")
		w:setHeader({subtabs="Dock"})
		w:selectTab(2)
		assert(w.directTab and not ui.tabs.Visible and w.title.Visible)
		w:selectTab(1)
		w:setHeader({titlePlacement="Top bar"})
		assert(w.title.Parent==bar and not ui.dockTitle.Visible)
		w:setLayoutPreset("Navigator")
		assert(w.groupedRail and not w.indicator.Visible and ui.monogram.Parent.Visible and w.nav[1].caption.Text=="LIBRARY")
		assert(w.nav[2].button.Position.X.Offset==25 and w.nav[1].button.Position.X.Offset==10)
		assert(w.nav[1].wash.Enabled and w.nav[1].label.Visible)
		f["header.monogram"]:set("WS")
		f["header.subtitle"]:set("Project")
		assert(ui.monogram.Text=="WS" and ui.tagline.Text=="Project" and ui.tagline.Visible)
		w:selectTab(2)
		assert(w.directTab and w.nav[2].selected and w.groupedRail and not ui.tabs.Visible)
		w.SaveManager:save("Grouped")
		w:setLayoutPreset("Classic")
		assert(not w.groupedRail and not w.nav[1].caption.Visible and w.indicator.Visible and not ui.monogram.Parent.Visible)
		assert(w.title.Parent==bar and w.title.Position.X.Offset==12 and bar.SearchSlot.Visible)
		w:setHeader({monogram="",subtitle=""})
		w.SaveManager:load("Grouped")
		assert(w.groupedRail and ui.monogram.Text=="WS" and ui.tagline.Text=="Project")
		w:setDock("Top")
		assert(not w.groupedRail and not w.nav[1].wash.Enabled and w.header.tabDisplay=="Grouped")
		w:setDock("Left")
		assert(w.groupedRail and w.nav[1].wash.Enabled)
		report.grouped=true
		-- Measure the built-in Settings strip, including its dropdown fallback.
		w:setLayoutPreset("Classic")
		w.root.Parent.Size=UDim2.fromOffset(1490,860)
		task.wait()
		w:setHeader({subtabs="Page",subtabType=3,tabAlign="Left",tabGap=4})
		w:applyLayout({width=1260,height=640,header=w:getLayout().header})
		assert(w:openSettings("Colors"))
		task.wait(.22)
		local function appearance(wide)
			local general,group=w.tabRows[1],w.tabRows[2]
			assert(w.appearanceInline==wide and group.button.Visible~=wide,"Appearance width "..w.sidebar.Size.X.Offset)
			assert(group.selected=="Colors" and w.headerPage.item=="Colors","Resize lost active page")
			assert(general.label.TextSize==group.label.TextSize and general.label.FontFace==group.label.FontFace)
			local last=0
			for _,entry in ipairs(w.tabRows) do
				if entry.button.Visible then
					local x=entry.button.Position.X.Offset
					assert(x>=last-1,"Overlap in appearance strip")
					last=x+entry.button.Size.X.Offset
				end
			end
			assert(last<=w.sidebar.Size.X.Offset+1,"Appearance strip overflow")
			return last
		end
		report.settingsWide=appearance(true)
		w:applyLayout({width=690,height=510,header=w:getLayout().header})
		task.wait(.15)
		report.settingsCompact=appearance(false)
		w:applyLayout({width=1260,height=640,header=w:getLayout().header})
		task.wait(.15)
		assert(appearance(true)>0)

		for _,bad in ipairs({{titlePlacement="Missing"},{railLine=2},{headerLine="No"},{rowLines=1}}) do
			assert(not pcall(function() w:setHeader(bad) end))
		end
	end
	local ok,err=xpcall(run,debug.traceback)
	w:destroy()
	assert(ok,err)
	return report
end
