-- Disposable client regression. Exercises actual mounted controls and a fresh
-- profile consumer. Returns measured coverage for the Studio results report.
return function(module)
	local L=require(module)
	local Popup=require(module.Components.Popup)
	local Http=game:GetService("HttpService")
	local results={combinations=0,fonts=0,backgrounds=0,rejected=0,sections=0}
	local windows,raw={},nil
	local function make(o)
		o.profileStore={read=function() return raw end,write=function(s) raw=s return true end}
		local w=L.new(o)
		table.insert(windows,w)
		return w
	end
	local function reject(fn)
		assert(not pcall(fn),"invalid value accepted")
		results.rejected+=1
	end
	local function visit(w,title)
		for _,r in ipairs(w.tabRows) do if r.name==title and r.select then r.select() return end end
		error("Missing settings page "..title)
	end
	local function test()
		local w=make({settingsTab=false,animation=0,sizeX=870,sizeY=590})
		local p=w:createTab({text="Test"}):createSubTab({text="One"})
		local a=p:createSection({id="first",text="First"})
		local row=a:createSlider({text="Stacked",default=57,suffix="%"})
		local b=p:createSection({id="second",text="Other",position="Right",spacing={SectionPadding=9}})
		b:createCheckbox({text="Test"})
		w:mount()
		assert(w.styleMode=="Classic" and w.design.NavigationStyle=="Sidebar" and w.font=="Builder Sans")
		assert(row.type==1 and row.root.Line.Circle and row.root.Line.Size.Y.Offset==6 and row.root.Box.Value.Text=="57%")
		local original=row.root
		for i,name in ipairs(L.styles) do
			local previous=w.design.NavigationStyle
			w:setStyleMode(i)
			assert(w.design.NavigationStyle==previous,"style changed layout")
			assert(w.styleMode==name and w.UI.faces.Controls.size>=10)
			local f=w.UI.faces["Section titles"]
			if name=="Frost" then assert(f.size==11 and w.UI.faces.Controls.size==14) end
			if name=="Terminal" then assert(w.font=="Roboto Mono" and f.face.Weight==Enum.FontWeight.Bold) end
			if name=="Paper" then assert(f.face.Style==Enum.FontStyle.Italic and f.size==17) end
			results.fonts+=1
			for _,layout in ipairs(L.layouts) do
				local order=w.header.order
				local picker=table.concat(w.pickerOrder)
				w:setLayoutMode(layout)
				assert(w.header.order==order and table.concat(w.pickerOrder)==picker)
				if layout=="Frost" then assert(w.stackRail) end
				if layout=="Onyx" then assert(w.dock=="Left" and w.layoutPolicy.gap==10) end
				if layout=="Navigator" then assert(w.dock=="Left" and w.layoutPolicy.minColumn==196 and w.layoutPolicy.ratio==.575) end
				if table.find({"Ribbon","Crossbar","Shelf","Bookends"},layout) then assert(w.dockShape==layout,"wrong dock "..layout) end
				assert(w.design.NavigationStyle==layout and w.styleMode==name and w.UI.faces["Section titles"]==f)
				assert(row.root==original and row.value==57 and b.padding==(b.displayType==15 and 12 or 9) and w.content.Size.X.Offset>0,name.." "..layout.." type "..tostring(b.displayType).." pad "..b.padding.." width "..w.content.Size.X.Offset.." value "..row.value)
				results.combinations+=1
			end
			task.wait()
		end
		w:setAppearanceOptions({keepFont=true,density="Compact",corners="Square",motionSpeed="Quick"})
		w:setFont("Roboto","Italic")
		w:setStyleMode("Console")
		assert(w.font=="Roboto" and w.fontStyle=="Italic" and w.design.WindowRadius==0 and w.design.RowHeight==30)
		w:setSpacing({PagePadding=24,SectionPadding=18,SectionGap=17,ComponentSpacing=5,RowPadding=3,RowHeight=48})
		w:setSpacing({SectionPadding=8},"first")
		assert(a.padding==8 and b.padding==9 and w.design.RowHeight==48)
		w:setSpacing(nil,"first")
		assert(a.padding==18 and row.root.Size.X.Offset==-36)
		reject(function() w:setSpacing({RowHeight=0}) end)
		reject(function() w:setSpacing({PagePadding=20},"first") end)
		reject(function() w:setAppearanceOptions({motionSpeed="Unknown"}) end)
		w:destroy()
		local function newWindow(design)
			local ui=make({appearanceSettings=true,quickProfiles=true,searchShortcut=true,liveWatermark=true,saveDesign=true,designProfile=design})
			local content=ui:createTab({text="Workspace"}):createSubTab({text="Main"})
			local l=content:createSection({text="Curves",id="card"})
			local r=content:createSection({text="Catalog",position="Right"})
			local curve=l:createCurve({text="Points",id="curve",animation=2,callback=function(v) v[1]=99 end})
			local grid=r:createItemGrid({text="Finishes",id="grid",items={"A","B","C","D","E","F","G","H"}})
			local chart=l:createBarChart({text="Rounds",id="bars",items={{id="A",value=2},{id="B",value=7}}})
			local choice=r:createSegments({text="Mode",id="mode",items={"A","B","C"}})
			local icons=r:createIconStrip({text="Tools",id="icons",items={"grid","eye","camera"}})
			ui:bindKey({id="sample",text="Toggle preview",default="V"})
			local bindings=r:createBindTable({text="Shortcuts",id="bindings"})
			ui:createStatusPanel({text="Live",visible=false,items={"Ready"}})
			ui:mount()
			return ui,l,curve,grid,chart,choice,icons,bindings
		end
		local ui,card,curve,grid,chart,choice,icons,bindings=newWindow()
		local m=ui.SaveManager
		choice:set("B") choice:set("C") icons:set("eye")
		curve:setPoint(1,-1) curve:setPoint(2,.75) curve:setPoint(3,.32)
		local copy=curve:getValue() copy[3]=.88
		assert(curve.value[3]==.32 and curve:sample(0)==0 and math.abs(curve:sample(1)-.08)<1e-6)
		reject(function() curve:set({0,1}) end)
		reject(function() curve:setPoint(8,1) end)
		reject(function() chart:setValues({-1,1}) end)
		reject(function() grid:set("missing") end)
		grid:setPage(2) grid:set("H") grid:filter("A") assert(grid.matchCount==1) grid:filter("")
		chart:setValues({4,9}) chart:setValues({0,0},true) chart:set("B")
		assert(bindings:filter("preview")==1 and bindings:filter("missing")==0)
		bindings:filter("") ui.Flags.sample:setMode("Toggle")
		ui.statusPanel:setVisible(true)
		ui:selectTab(ui.settingsIndex)
		for _,name in ipairs({"General","Layout & style","Typography","Spacing","Colors","Motion","Header","Color picker","Backgrounds","Effects"}) do
			visit(ui,name)
			results.sections+=1
		end
		local f=ui.Flags
		f["appearance.style"]:set("Daylight")
		assert(ui.styleMode=="Daylight")
		ui:setStyleMode("Frost") -- A saved style outside the menu stays visible.
		assert(f["appearance.style"].value=="Frost")
		f["appearance.layout"]:set("Ribbon")
		f["appearance.corners"]:set("Round")
		f["appearance.motionSpeed"]:set("Relaxed")
		f["spacing.SectionPadding"]:set(16)
		f["spacing.RowHeight"]:set(45)
		ui:setSpacing({SectionPadding=7},"card")
		assert(card.padding==7 and ui.design.SectionPadding==16)
		local transparency={"Window","Rail","Sidebar","Page","Section","Control","TabOn","TabOff","Shadow"}
		for i,key in ipairs(transparency) do
			local slider=f["background."..key]
			assert(slider and slider.type==1 and slider.root.Line.Circle)
			slider:set(4*i)
			for j=1,i do assert(ui.Theme[transparency[j].."Transparency"]==j*4/100) end
			results.backgrounds+=1
		end
		task.wait(.45)
		assert(math.abs(curve.root.Graph.Plot.Point3.Position.Y.Scale-.68)<.001)
		for _,size in ipairs({{375,740},{810,330},{1280,840}}) do
			ui.viewport.Size=UDim2.fromOffset(size[1],size[2])
			task.wait()
			ui:setScale(100)
			task.wait()
			local flyout=ui:openProfiles()
			task.wait(.35)
			local d=flyout.AbsolutePosition-ui.viewport.AbsolutePosition
			assert(d.X>=-1 and d.Y>=-1 and d.X+flyout.AbsoluteSize.X<=size[1]+2 and d.Y+flyout.AbsoluteSize.Y<=size[2]+2,"profile panel clipped "..tostring(d).." "..tostring(flyout.AbsoluteSize).." "..tostring(ui.viewport.AbsoluteSize))
			Popup.close(ui,1,true)
		end
		local saved=m:save("Test")
		assert(saved.values.grid=="H" and not saved.values.bindings and not saved.values["background.Page"])
		local design=ui:exportDesign()
		ui:setStyleMode("Paper") grid:set("B") curve:setPoint(3,.6) ui:setSpacing(nil,"card")
		m:load("Test")
		assert(ui.styleMode=="Frost" and ui.design.NavigationStyle=="Ribbon" and ui.corners=="Round" and ui.motionSpeed=="Relaxed")
		assert(curve.value[3]==.32 and grid.value=="H" and ui.panelVisible and card.padding==7)
		for i,key in ipairs(transparency) do assert(f["background."..key].value==4*i) end
		m:setAutoSave(true,.5)
		choice:set("A") choice:set("B")
		task.wait(.75)
		assert(m.profiles.test.values.mode=="B","debounced write missing")
		m:setAutoSave(false)
		ui:destroy()
		local fresh,section=newWindow(design)
		assert(fresh.styleMode=="Frost" and fresh.design.NavigationStyle=="Ribbon" and section.padding==7)
		fresh.SaveManager:load("Test")
		assert(fresh.Flags.grid.value=="H" and fresh.Flags.mode.value=="B" and fresh.Flags.icons.value=="eye")
		assert(fresh.Flags.sample.mode=="Toggle" and fresh.UI.faces.Controls.size==14 and fresh.Theme.PageTransparency==.16)
		results.profile=true
		results.autoSave=true
	end
	local ok,err=pcall(test)
	for _,w in ipairs(windows) do if w.screenGui.Parent then w:destroy() end end
	assert(ok,err)
	return results
end
