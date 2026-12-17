-- Apply the same choices exposed in Settings, then import the resulting data
-- into an independent window. Test each choice under different viewport limits.
return function(module)
	local UI=require(module)
	local Run=game:GetService("RunService")
	local windows={}
	local function frame() Run.Heartbeat:Wait() Run.Heartbeat:Wait() end
	local function make()
		local raw
		local w=UI.new({name="LayoutChoice"..#windows,appearanceSettings=true,saveDesign=true,quickProfiles=true,
			sizeX=840,sizeY=590,animation=0,pageAnimation="Instant",header={title="Keep my title",configs=false},
			profileStore={read=function() return raw end,write=function(data) raw=data return true end}})
		table.insert(windows,w)
		local tab=w:createTab({text="Example"})
		local page=tab:createSubTab({text="One"})
		local card=page:createSection({text="Level",id="level"})
		card:createCheckbox({text="Enabled",id="enabled",state=true})
		card:createSlider({text="Intensity",id="amount",default=57})
		page:createSection({text="Right",position="Right"}):createLabel({text="Preview"})
		tab:createSubTab({text="Two"}):createSection({text="Other"})
		w:mount()
		return w
	end
	local report={fullHeight=0,choices=0,restores=0,sizes=0}
	local function run()
		local a,b=make(),make()
		assert(a.design.NavigationStyle=="Sidebar" and a.styleMode=="Classic" and a.header.subtabs=="Dock")
		a:setSpacing({RowPadding=4},"level")
		assert(a:openSettings("Layout & style"))
		frame()
		local menu=UI.appearanceChoices
		assert(#menu.presets==10 and #menu.layouts==10 and #menu.styles==10 and #a.presetGroups==5)
		local included={}
		for i,name in ipairs(menu.presets) do
			assert(a.Flags["appearance.preset."..name] and not included[name], name)
			included[name]=i
		end
		report.menu={presets=#menu.presets,layouts=#menu.layouts,styles=#menu.styles}
		local g1,g2=a.presetGroups[1],a.presetGroups[2]
		report.buttonGaps={x=g1.gap,y=g2.root.Position.Y.Offset-g1.root.Position.Y.Offset-g1.height}
		assert(report.buttonGaps.x>=8 and report.buttonGaps.y>=8,"Preset grid gap")
		local original=a.Flags.amount
		local seen={}
		for i,name in ipairs(UI.layoutPresets) do
			local button=a.Flags["appearance.preset."..name]
			local choice=included[name]
			if choice then
				button:press()
				assert(a.styleMode==menu.styles[choice] and a.design.NavigationStyle==menu.layouts[choice],name)
			else
				assert(not button,"Unexpected preset in Settings: "..name)
				a:setLayoutPreset(name)
			end
			frame()
			local d=a.design.NavigationStyle
			assert(a.plainSections==(name~="Classic") and a.Flags["appearance.plainSections"].value==a.plainSections)
			assert(not seen[d] and a.layoutSelector.value==d and a.styleSelector.value==a.styleMode,name)
			seen[d]=true
			assert(a.header.title=="Keep my title" and not a.header.configs and a.sectionSpacing.level.RowPadding==4)
			assert(original==a.Flags.amount and original.value==57 and a.Flags.enabled.value)
			report.choices+=1
			local id="Layout "..i
			a.SaveManager:save(id)
			assert(b.SaveManager:import(a.SaveManager:export(id))==id)
			b.SaveManager:load(id)
			assert(b.plainSections==a.plainSections)
			assert(b.design.NavigationStyle==d and b.styleMode==a.styleMode and b.dock==a.dock,name.." layout")
			assert(a.header.subtabType==b.header.subtabType and b.header.tabDisplay==a.header.tabDisplay and b.header.subtabs==a.header.subtabs and b.header.format==a.header.format and b.header.separator==a.header.separator)
			for _,key in ipairs({"tabAlign","markAlign","titlePlacement","headerLine","railLine","sidebarLine","rowLines","showBadge","showIndent","selectionFade","showCategories","showProfileName","showFooter"}) do
				assert(a.header[key]==b.header[key],name.." "..key)
			end
			assert(b.font==a.font and b.Theme.PrimaryColor==a.Theme.PrimaryColor and b.Flags.amount.value==57,name.." appearance")
			for key,n in pairs(a.spacing) do assert(b.spacing[key]==n,name.." "..key) end
			report.restores+=1
			b:selectTab(1)
			for _,size in ipairs({{375,740},{810,330},{1300,840}}) do
				b.viewport.Size=UDim2.fromOffset(size[1],size[2])
				frame()
				local root,row=b.root,b.Flags.amount.root
				local card=b.Flags.amount.owner
				assert(card.displayType==nil or card.displayType==1,name.." title decoration")
				assert(card.title.TextXAlignment==Enum.TextXAlignment.Left and not card.root:FindFirstChild("Band") and not card.root:FindFirstChild("Number"))
				for j,entry in ipairs(b.nav) do
					local text=entry.label and entry.label.Visible
					assert(text or entry.active.Visible or entry.inactive.Visible,name.." blank tab "..j)
					if b.railPitch or b.wideRail then assert(text and entry.label.Text==entry.name,name.." label") end
				end
				local delta=row.AbsolutePosition-root.AbsolutePosition
				assert(row.Visible and row.AbsoluteSize.X>0 and delta.X>=-1 and delta.X+row.AbsoluteSize.X<=root.AbsoluteSize.X+1,name.." row")
				assert(root.AbsoluteSize.X<=size[1]+1 and root.AbsoluteSize.Y<=size[2]+1,name.." bounds")
				if b.layoutPolicy.railRatio and size[1]==1300 then
					local dock=b.dockUI
					assert(b.sideToolbar and dock.surface.Position.Y.Offset==0 and card.root:FindFirstChild("Card"),name.." sidebar")
					assert(dock.accountRow.Visible==b.header.showFooter and dock.monogram.Parent.Visible==b.header.showBadge,name.." chrome")
					assert(dock.subtabType==b.header.subtabType,name.." navigation")
					assert(b.rail.AbsoluteSize.X>0 and b.rail.AbsoluteSize.Y>0,name.." rail")
					assert(card.root.Card.Position.Y.Offset==25 and not card.root:FindFirstChild("Accent"),name.." heading")
					assert(b.nav[1].wash==nil or b.nav[1].wash.Enabled==b.header.selectionFade,name.." fade")
					report.fullHeight+=1
				end
				report.sizes+=1
			end
		end
		assert(report.fullHeight==5,"Expected all five full-height sidebars")
		assert(a:openSettings("Header"))
		a:setLayoutPreset("Onyx")
		a:setHeader({configs=true})
		a:selectTab(1)
		frame()
		local ui=a.dockUI
		assert(a.sideToolbar and a.rail.Position.Y.Offset==58 and ui.surface.Position.Y.Offset==0 and ui.accountRow.Visible)
		assert(ui.selector.Visible and ui.selectorBorder.Enabled and ui.tabs.Position.Y.Offset<20)
		assert(a.profileButton.Size.X.Offset==134 and a.profileCaption.Visible)
		assert(original.owner.root.Card and original.owner.title.Text=="LEVEL")
		assert(original.owner.root.Card.Position.Y.Offset>=24 and original.owner.root.BackgroundTransparency==1)
		assert(ui.selector.Size.Y.Offset<=ui.tabs.Size.Y.Offset-4,"clipped selector edge")
		a.SaveManager:save("Workspace")
		assert(a.profileCaption.Text=="Workspace")
		a.SaveManager:rename("Workspace","Project")
		assert(a.profileCaption.Text=="Project")
		a.SaveManager:remove("Project")
		assert(a.profileCaption.Text=="Unsaved")
		a:filterPage("Intensity")
		assert(not ui.tabs.Visible and a.pageFilterHost.Bar.Visible)
		a:clearPageFilter()
		assert(ui.tabs.Visible)
		assert(a:openSubtabSelector())
		a.tabRows[2].select()
		assert(a.headerPage.item=="Two" and not a.selectorPanel)
		a:setHeader({configs=false,headerLine=false,sidebarLine=false})
		assert(not a.profileButton.Visible and not ui.accountRule.Visible and not a.root.HeaderLine.Visible)
		a:setHeader({subtabs="Dock"})
		assert(not a.sideToolbar and not ui.accountRow.Visible and not a.profileCaption.Visible)
		a:openSettings("Layout & style")
		report.onyx=true
		a.Flags["appearance.reset"]:press()
		frame()
		assert(a.styleMode=="Classic" and a.design.NavigationStyle=="Sidebar" and a.header.subtabs=="Dock" and not next(a.spacing))
		assert(a.header.titlePlacement=="Top bar" and a.header.rowLines and a.header.railLine and a.header.sidebarLine and a.header.headerLine)
		assert(not a.sideToolbar and not a.railSearch and a.root.TitleBar.SearchSlot.Visible)
		assert(a.title.Parent==a.root.TitleBar and a.header.subtabType==1 and a.Theme.Page==Color3.fromHex("1B1E22") and a.Theme.PrimaryColor==Color3.fromHex("87ABFF"),"Classic")
		assert(not a.header.showBadge and a.title.Position.X.Offset==12,"Classic logo gap")
		a:setHeader({sidebarHeight="Full height",showBadge=true,monogram="XX"})
		assert(a.title.Position.X.Offset==52 and ui.monogram.Parent.Visible and a.railSearch,"Optional mark")
		a:setHeader({showBadge=false})
		assert(not ui.monogram.Parent.Visible and a.title.Position.X.Offset==12)
		a:setLayoutPreset("Classic")
		assert(a.design.RowHeight==40 and a.header.tabDisplay=="Icons" and a.header.format=="Breadcrumb","Classic geometry")
		assert(a.Theme.Rail==Color3.fromHex("20252B") and a.Theme.Sidebar==Color3.fromHex("1A1D21"),"Classic navigation colors")
		report.classicRestored=true
		a:setDockLocked(true)
		local edge,sub,font=a.dock,a.header.subtabs,a.font
		a:setAppearanceOptions({keepFont=true,motionSpeed="Off"})
		a:setLayoutPreset("Inspector")
		assert(a.dock==edge and a.header.subtabs==sub and a.font==font and a.UI.Motion.disabled)
		assert(not pcall(function() a:setLayoutPreset("Missing") end) and a.styleMode=="Graphite")
		report.locked=true
	end
	local ok,err=pcall(run)
	for _,w in ipairs(windows) do w:destroy() end
	assert(ok,err)
	return report
end
