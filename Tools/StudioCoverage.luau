-- Optional exhaustive pass for StudioBenchmark. Use this module beside the
-- benchmark, or call it by itself in a client session. Timing is synchronous
-- work in microseconds per operation. Animated frames are not included.
return function(module)
	local L=require(module)
	local Popup=require(module.Components.Popup)
	local result={us={},count={}}
	local w
	local function measure(name,count,action)
		local total=0
		for i=1,count do
			local before=os.clock()
			action(i)
			total+=os.clock()-before
			if i%8==0 then task.wait() end
		end
		result.us[name]=math.round(total*1e6/count)
		result.count[name]=count
	end
	local function run()
		local raw
		local store={read=function() return raw end,write=function(value) raw=value return true end}
		w=L.new({title="Test",name="Coverage",appearanceSettings=true,quickProfiles=true,
			sizeX=840,sizeY=630,profileStore=store,saveDesign=true,searchShortcut=true,liveWatermark=true})
		local t=w:createTab({text="Components"})
		local page=t:createSubTab({text="General"})
		for i=2,12 do t:createSubTab({text="Page "..i}) end
		local a=page:createSection({text="Controls",id="first"})
		local b=page:createSection({text="Sample",position="Right",id="second"})
		local key=w:bindKey({id="test.key",text="Action",group="Preview",default="V"})
		local binds=a:createBindTable({text="Edit shortcuts"})
		local sample=b:createPicker({text="Color",type=1})
		local grid=b:createItemGrid({text="Sample",items={"A","B","C","D","E","F","G"}})
		local panel=w:createStatusPanel({text="Status",items={"Ready"}})
		w:mount()
		local f=w.Flags
		local items={"General","Layout & style","Colors","Backgrounds","Effects","Spacing","Typography","Motion","Color picker","Header"}
		measure("settingsPages",#items,function(i) assert(w:openSettings(items[i])) end)
		for _,r in ipairs(w.tabRows) do assert(not r.icon,"Settings label includes an icon") end
		assert(not f["appearance.grid"] and f["appearance.layout"] and f["appearance.style"])
		measure("style",#L.styles,function(i)
			w:setStyleMode(i)
			assert(w.design.NavigationStyle=="Sidebar")
		end)
		w:setLayoutMode("Sidebar") w:setStyleMode("Classic")
		measure("subtabLayouts",#L.layouts*2,function(i)
			local name=L.layouts[math.ceil(i/2)]
			w:setLayoutMode(name)
			w:setHeader({subtabs=i%2==0 and "Page" or "Dock"})
			assert(w.pageTabs==(i%2==0))
		end)
		w:setLayoutMode("Sidebar") w:setStyleMode("Classic")
		w:setHeader({titlePlacement="Top bar",tabDisplay="Icons",sidebarHeight="Auto",subtabs="Dock",format="Breadcrumb",subtabType=1,tabAlign="Auto",tabRadius=10})
		local slots={Title=w.title,Search=w.root.TitleBar.SearchSlot,Configs=w.profileButton}
		measure("headerOrder",#L.headerOrders,function(i)
			w:setHeader({order=i})
			local x=0
			for _,name in ipairs(string.split(L.headerOrders[i]," / ")) do
				local obj=slots[name]
				assert(obj.Position.X.Offset>=x,"top bar overlap")
				x=obj.Position.X.Offset+obj.Size.X.Offset
			end
			assert(x<=w.sizeX)
		end)
		assert(w.profileButton.Text=="" and w.profileButton:FindFirstChild("Icon") and w.profileButton.Size.X.Offset==30)
		measure("configVisibility",12,function(i)
			local show=i%2==0
			w:setHeader({order=math.ceil(i/2)})
			f["header.configs"]:set(show)
			assert(w.profileButton.Visible==show and w.header.configs==show)
			local expected=w.sizeX-24-30-w.header.gap-(show and 30+w.header.gap or 0)
			assert(w.title.Size.X.Offset==expected,"hidden config icon reserved width")
			local panel=w:openProfiles()
			assert(panel.Heading.Text=="Configurations")
			Popup.close(w,1,true)
		end)
		measure("headerLabels",4,function(i)
			w:setHeader({format=({"Hidden","Page only","Tab only","Breadcrumb"})[i]})
			w:setPageTitle("Controls "..i,"Components/General")
		end)
		f["header.title"]:set("Workspace")
		f["header.subtabs"]:set("Page")
		local clip=w.dockUI.tabs
		local function aligned()
			local left=w.content.Position.X.Offset+(w.design.PagePadding or w.layoutPolicy.margin or 11)
			local right=w.content.Position.X.Offset+w.content.Size.X.Offset-(w.design.PagePadding or w.layoutPolicy.margin or 11)-1
			assert(clip.Position.X.Offset==left and clip.Position.X.Offset+clip.Size.X.Offset==right,"subtab and section grid edges")
			assert(f["header.alignSubtabs"].value and w.header.tabWidthPercent==100)
		end
		aligned()
		measure("sectionAlignment",#L.layouts,function(i)
			w:setLayoutMode(L.layouts[i])
			aligned()
		end)
		w:setLayoutMode("Sidebar")
		w:setSpacing({PagePadding=23})
		aligned()
		w:setSpacing(nil)
		aligned()
		local l,r=w.tabRows[1].button,w.tabRows[2].button
		assert(clip.Size.Y.Offset==40 and l.Size.Y.Offset==28 and r.Size.Y.Offset==28,"page tab dimensions")
		assert(math.abs(l.Size.X.Offset-r.Size.X.Offset)<=1)
		assert(w.sidebar.Position.X.Offset+l.Position.X.Offset==5)
		assert(clip.Size.X.Offset-w.sidebar.Position.X.Offset-r.Position.X.Offset-r.Size.X.Offset==5+w.dockUI.subtabGrip.Size.X.Offset)
		assert(w.sidebar.CanvasSize.X.Offset==w.sidebar.Size.X.Offset)
		measure("tabInsets",4,function(i)
			f["header.tab"..({"Left","Right","Top","Bottom"})[i]]:set(i*5)
		end)
		assert(not f["header.alignSubtabs"].value,"manual side margins were ignored")
		local tabs=w.dockUI.tabs
		measure("tabRadius",4,function(i)
			f["header.tabRadius"]:set(5*i)
			assert(tabs.PageRadius.CornerRadius.Offset==5*i)
		end)
		assert(tabs.Position.X.Offset-w.dockUI.page.Position.X.Offset==5)
		assert(w.dockUI.page.Size.X.Offset-tabs.Size.X.Offset==15)
		assert(tabs.Position.Y.Offset-w.breadcrumb.Position.Y.Offset-37==15)
		assert(w.content.Position.Y.Offset-tabs.Position.Y.Offset-tabs.Size.Y.Offset==20)
		assert(w.sidebar.ScrollBarThickness==0 and tabs.Size.Y.Offset==40)
		local keys={"tabWidthPercent","tabHeight","tabPaddingX","tabPaddingY","tabGap","subtabDotGap"}
		local chosen={70,58,18,9,13,16}
		measure("holder",#keys,function(i)
			f["header."..keys[i]]:set(chosen[i])
			assert(w.header[keys[i]]==chosen[i])
		end)
		assert(tabs.Size.X.Offset==math.round((w.dockUI.page.Size.X.Offset-15)*.7))
		assert(tabs.Size.Y.Offset==58 and w.sidebar.Size.Y.Offset==58)
		local first=w.tabRows[1].button
		assert(w.sidebar.Position.X.Offset+first.Position.X.Offset==18 and first.Position.Y.Offset==9 and first.Size.Y.Offset==38)
		assert(w.tabRows[2].button.Position.X.Offset-first.Position.X.Offset-first.Size.X.Offset==13)
		assert(not pcall(function() w:setHeader({tabPaddingX=33}) end))
		f["header.autoExpandGroups"]:set(false)
		f["header.holder.reset"]:press()
		assert(w.header.autoExpandGroups and w.header.subtabDotGap==6)
		assert(tabs.Size.Y.Offset==40 and first.Size.Y.Offset==28 and f["header.tabHeight"].value==40)
		assert(w.header.tabWidthPercent==100 and w.header.tabRadius==20 and w.header.tabGap==6)
		for i,key in ipairs(keys) do f["header."..key]:set(chosen[i]) end
		measure("dockSize",4,function(i)
			f["header.dockWidth"]:set(160+i)
			f["header.dockHeight"]:set(60+i)
			local x,y=w:getDockSize()
			assert(x==160+i and y==60+i)
		end)
		local group
		for _,entry in ipairs(w.tabRows) do if entry.heading and entry.name=="Appearance" then group=entry end end
		assert(group and #group.items==#items-1 and not group.items[1].button.Visible,"horizontal group expanded inline")
		w:setHeader({subtabs="Dock"})
		assert(group.items[1].button.Visible and not tabs:FindFirstChild("PageRadius"),"sidebar fold or shape changed")
		assert(w.sidebar.ScrollBarThickness==0 and w.sidebar.Size.X.Offset==164)
		for _,edge in ipairs({"Top","Bottom"}) do
			w:setDock(edge)
			assert(w.sidebar.ScrollBarThickness==0 and tabs.Size.Y.Offset==64)
			assert(not group.items[1].button.Visible)
		end
		w:setDock("Left")
		w:setHeader({subtabs="Page"})
		w:selectTab(1)
		assert(w.breadcrumb.Text=="Controls 4" and w.title.Text=="Workspace")
		local frames={{375,740},{810,330},{1300,840}}
		for _,size in ipairs(frames) do
			w.viewport.Size=UDim2.fromOffset(size[1],size[2])
			task.wait()
			for _,scale in ipairs({65,100,150}) do
				w:setScale(scale)
				task.wait()
				local rows=w.tabRows
				rows[#rows].select()
				task.wait()
				assert(w.sidebar.CanvasSize.X.Offset>w.sidebar.Size.X.Offset,"long list lost scrolling")
				local last=rows[#rows].button
				local delta=last.AbsolutePosition.X-tabs.AbsolutePosition.X
				assert(delta>=-2 and delta+last.AbsoluteSize.X<=tabs.AbsoluteSize.X+2,"last subtab clipped")
				assert(w.content.Position.Y.Offset>=tabs.Position.Y.Offset+tabs.Size.Y.Offset,"page overlap")
				rows[1].select()
				assert(w.header.tabBottom==20)
			end
		end
		w:setScale(100)
		measure("surfaceTransparency",9,function(i)
			local k=({"Window","Rail","Sidebar","Page","Section","Control","TabOn","TabOff","Shadow"})[i]
			f["background."..k]:set(i*5)
		end)
		measure("spacing",6,function(i)
			local k=({"PagePadding","SectionGap","SectionPadding","ComponentSpacing","RowPadding","RowHeight"})[i]
			f["spacing."..k]:set(({14,16,8,2,7,42})[i])
		end)
		measure("sectionPadding",6,function(i) w:setSpacing({SectionPadding=8+i},"first") end)
		assert(a.padding==14 and b.padding==8)
		measure("shortcut",4,function(i) key:setMode(({"Press","Hold","Release","Toggle"})[i]) end)
		measure("bindingFilter",6,function(i) binds:filter(i%2==1 and "Act" or "") end)
		measure("panel",4,function(i) panel:setItems({"Frame "..i}) panel:setVisible(i%2==0) end)
		measure("watermark",4,function(i) w:setWatermark(i%2==0,"Stats") end)
		measure("feedback",8,function(i)
			local v=({"Instant","Ease","Spring","Pop","Bounce","Sweep","Turn","By variant"})[i]
			w:setAppearanceOptions({feedback=v,popupMotion=v})
			f["motion.try"]:press()
			sample:open()
			if i<=7 then assert(w.overlays[1].Panel:GetAttribute("Animation")==i-1) end
			Popup.close(w,1,true)
		end)
		w:setAppearanceOptions({motionSpeed="Off"})
		local n=#L.types.ColorPicker
		measure("pickerCombinations",#L.pickerOrders*n,function(i)
			w:setPickerOrder(math.floor((i-1)/n)+1)
			local picker=f["picker.test."..((i-1)%n+1)]
			local color=picker:getColor()
			assert(math.min(color.R,color.G,color.B)>=0 and math.max(color.R,color.G,color.B)<=1,"invalid preview color")
			picker:open()
			local pop=w.overlays[1].Panel
			assert(pop.Reveal.Scale==pop:GetAttribute("Fit") or math.abs(pop.Reveal.Scale-pop:GetAttribute("Fit"))<.001)
			for _,obj in ipairs(pop:GetChildren()) do
				if obj:IsA("GuiObject") and (obj.Name=="Apply Color" or obj.Name=="Value" or obj.Name=="Transparency" or obj.Name=="Live preview") then
					assert(obj.Position.Y.Offset>=38 and obj.Position.Y.Offset+obj.Size.Y.Offset<=pop.Size.Y.Offset,"picker clipped")
				end
			end
			Popup.close(w,1,true)
		end)
		f["picker.part"]:set("Actions")
		f["picker.up"]:press()
		local order=table.concat(w.pickerOrder)
		grid:setPage(2) grid:set("G")
		w:setAppearanceOptions({motionSpeed="Quick",popupMotion="Sweep",feedback="Pop"})
		local store=w.SaveManager
		f["header.configs"]:set(false)
		f["header.autoExpandGroups"]:set(false)
		store:save("Coverage")
		w:setLayoutMode("Frost") w:setStyleMode("Frost")
		w:setHeader({title="Changed",configs=true,autoExpandGroups=true,subtabDotGap=1,tabBottom=1,tabWidthPercent=50,tabHeight=36,tabGap=0,tabPaddingX=32,tabPaddingY=20})
		assert(w.tabRows[1].button.Size.Y.Offset>=26)
		w:resetDockSize()
		assert(f["header.dockWidth"].value==141 and f["header.dockHeight"].value==54)
		w:setPageTitle(nil,"Components/General")
		w:setPickerOrder(1)
		w:setSpacing(nil,"first")
		measure("fullRestore",1,function() store:load("Coverage") end)
		assert(w.title.Text=="Workspace" and w.breadcrumb.Text=="Controls 4")
		assert(not w.profileButton.Visible and not f["header.configs"].value)
		assert(not w.header.alignSubtabs)
		assert(w.header.tabBottom==20 and w.header.tabRadius==20 and w.header.tabRight==10 and w.pageTabs)
		for i,key in ipairs(keys) do assert(w.header[key]==chosen[i] and f["header."..key].value==chosen[i]) end
		assert(f["header.dockWidth"].value==164 and f["header.dockHeight"].value==64)
		assert(grid.value=="G" and w.header.order==L.headerOrders[6] and a.padding==14)
		assert(w.feedback=="Pop" and w.popupMotion=="Sweep" and table.concat(w.pickerOrder)==order)
		assert(w.panelVisible and w.watermark and key.mode=="Toggle")
		assert(not w.header.autoExpandGroups and w.header.subtabDotGap==16,"Group or dot setting was lost")
		result.profileBytes=#store:export("Coverage")
		result.designBytes=#w:exportDesign()
		result.restorePassed=true
	end
	local ok,err=pcall(run)
	if w then w:destroy() end
	assert(ok,err)
	return result
end
