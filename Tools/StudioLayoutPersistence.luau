-- Round-trip each layout into a different client window and a separate memory store.
-- This also exercises exporting design choices before any Settings page has mounted.
return function(module)
	local UI=require(module)
	local Http=game:GetService("HttpService")
	local windows={}
	local function make()
		local raw
		local store={read=function() return raw end,write=function(data) raw=data return true end}
		local w=UI.new({name="LayoutProfile"..#windows,profileStore=store,appearanceSettings=true,
			saveDesign=true,quickProfiles=true,animation=0,sizeX=840,sizeY=590})
		table.insert(windows,w)
		local page=w:createTab({text="Controls"}):createSubTab({text="One"})
		local s=page:createSection({text="State",id="card"})
		s:createSlider({text="Amount",id="amount",min=0,max=100,default=0})
		s:createPicker({text="Color",id="color",default=Color3.new(1,1,1)})
		w:mount()
		return w
	end
	local report={layouts=0,hidden=0,shown=0,legacy=false}
	local function run()
		local source,target=make(),make()
		local sm,tm=source.SaveManager,target.SaveManager
		local first
		for i,layout in ipairs(UI.layouts) do
			local style=UI.styles[1+((i*5)%#UI.styles)]
			local shown=i%2==0
			local name="Layout "..i
			source:setStyleMode(style)
			source:setLayoutMode(layout)
			source:setHeader({configs=shown,search=i%3~=0,order=1+(i%6),title=name,subtabs=shown and "Page" or "Dock",
				tabPaddingX=i,tabPaddingY=i,tabHeight=40+i,tabWidthPercent=80+i,tabRadius=i,tabTop=i,tabBottom=2*i,tabGap=i})
			source:setPageTitle("Page "..i,"Controls/One")
			source:setDockSize(128+i,50+i)
			source:setPickerOrder(1+(i%#UI.pickerOrders))
			source:setSpacing({RowPadding=3+i%7},"card")
			source.Flags.amount:set(i*5)
			source.Flags.color:set(Color3.fromRGB(20,i,70),i/20)
			sm:save(name)
			local json=sm:export(name)
			if not first then first=json end
			assert(tm:import(json)==name)
			tm:load(name)
			local h=target.header
			assert(target.design.NavigationStyle==layout and target.styleMode==style,"layout or style "..layout)
			assert(h.configs==shown and target.profileButton.Visible==shown and h.search==(i%3~=0),"icon visibility")
			assert(h.order==source.header.order and h.title==name and h.subtabs==source.header.subtabs,"header")
			assert(h.pages["Controls/One"]=="Page "..i and h.tabRadius==i and h.tabGap==i and h.tabBottom==2*i)
			assert(h.tabPaddingX==i and h.tabPaddingY==i and h.tabHeight==40+i and h.tabWidthPercent==80+i)
			local width,height=target:getDockSize()
			assert(width==128+i and height==50+i and target.dock==source.dock,"dock dimensions")
			assert(table.concat(target.pickerOrder)==table.concat(source.pickerOrder),"picker order")
			assert(target.sectionSpacing.card.RowPadding==3+i%7 and target.Flags.amount.value==i*5)
			assert(math.round(target.Flags.color.value.G*255)==i and math.abs(target.Flags.color:getTransparency()-i/20)<.001,"saved color")
			if shown then report.shown+=1 else report.hidden+=1 end
			report.layouts+=1
			task.wait()
		end
		source:setHeader({subtabs="Page",alignSubtabs=true})
		source:setSpacing({PagePadding=17})
		sm:save("Aligned")
		tm:import(sm:export("Aligned"))
		tm:load("Aligned")
		assert(target.header.alignSubtabs and target.header.tabLeft==19 and target.header.tabRight==18)
		assert(target.header.tabWidthPercent==100 and target.pageTabs)
		target:setSpacing({PagePadding=6})
		assert(target.header.tabLeft==8 and target.header.tabRight==7)
		target:setHeader({tabRight=9})
		assert(not target.header.alignSubtabs and target.header.tabLeft==8 and target.header.tabRight==9)
		target:setHeader({alignSubtabs=true})
		assert(target.header.tabRight==7)
		report.aligned=true
		local old=Http:JSONDecode(first)
		old.layout.header.alignSubtabs=nil
		old.name="Previous"
		old.layout.density,old.layout.corners="Preset","Preset"
		old.layout.header.tabHeight=nil
		old.layout.header.tabPaddingX=-5
		old.layout.header.tabWidthPercent=999
		tm:import(Http:JSONEncode(old))
		tm:load("Previous")
		assert(target.header.tabHeight==40 and target.header.tabWidthPercent==100 and target.header.tabPaddingX==5)
		assert(target.density=="Default" and target.corners=="Default")
		assert(target:openSettings("Header"))
		assert(not target.Flags["header.configs"].value and target.Flags["header.tabHeight"].value==40)
		report.legacy=true
	end
	local ok,err=pcall(run)
	for _,w in ipairs(windows) do w:destroy() end
	assert(ok,err)
	return report
end
