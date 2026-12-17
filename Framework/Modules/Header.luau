-- Display labels are separate from page keys, profile IDs and search terms.
local Header={styles=require(script.Parent.PageTabs).names}
local Policy=require(script.Parent.LayoutPolicy)
local orders={"Title / Search / Configs","Title / Configs / Search","Search / Title / Configs",
	"Search / Configs / Title","Configs / Title / Search","Configs / Search / Title"}
local align={"Left","Center","Right"}
local formats={"Breadcrumb","Page only","Tab only","Hidden"}
local separators={"/","›","·","—"}
-- Outer margins, holder dimensions and the space inside the row are independent.
local metrics={
	tabLeft={0,48,8},tabRight={0,48,8},tabTop={0,48,6},tabBottom={0,48,12},tabRadius={0,22,10},
	tabWidthPercent={50,100,100},tabHeight={36,84,40},tabPaddingX={0,32,5},tabPaddingY={0,20,5},tabGap={0,24,6},
	tabIconGap={0,20,5},subtabIconGap={0,20,4},subtabDotGap={0,20,6},
}
local margins={"tabLeft","tabRight","tabTop","tabBottom","tabRadius"}
local icons={"tabIconGap","subtabIconGap"}
local holder={"tabWidthPercent","tabHeight","tabPaddingX","tabPaddingY","tabGap","subtabDotGap"}
local choices={markAlign=align,sidebarHeight={"Auto","Standard","Full height"},tabAlign={"Auto","Left","Center","Right"},titlePlacement={"Top bar","Tab holder"},tabDisplay={"Icons","Text","Icons and text","Grouped"},subtabs={"Dock","Page","Page header"},order=orders,titleAlign=align,pageAlign=align,format=formats,separator=separators}
Header.orders=table.freeze(orders)
local sidebarSwitches={showTopBar=true,showBadge=true,showCategories=true,showIndent=true,selectionFade=true,showFooter=true,showFooterIcon=true,showFooterText=true,showProfileName=true}
local function valid(s,limit)
	return type(s)=="string" and #s<=limit and utf8.len(s)~=nil and not s:find("[%c]")
end
function Header.read(source,strict)
	local patch={}
	if type(source)~="table" then
		assert(not strict or source==nil,"Expected header settings")
		return patch
	end
	for k,v in pairs(source) do
		if k=="order" and type(v)=="number" then v=orders[v] end
		if k=="order" and type(v)=="table" and #v==3 then
			for i=1,3 do if type(v[i])~="string" then v={} break end end
			v=table.concat(v," / ")
		end
		if k=="pages" and type(v)=="table" then
			local pages={}
			for id,title in pairs(v) do
				if valid(id,512) and valid(title,320) and title~="" then pages[id]=title
				elseif strict then error("Invalid page title") end
			end
			patch.pages=pages
		elseif (choices[k] and table.find(choices[k],v)) or ((k=="title" or k=="footerTitle" or k=="footerSubtitle" or k=="subtitle" or k=="monogram") and valid(v,320))
			or ((sidebarSwitches[k] or k=="search" or k=="configs" or k=="alignSubtabs" or k=="autoExpandGroups" or k=="headerLine" or k=="railLine" or k=="sidebarLine" or k=="rowLines") and type(v)=="boolean")
			or (metrics[k] and type(v)=="number" and v%1==0 and v>=metrics[k][1] and v<=metrics[k][2])
			or (k=="logo" and type(v)=="string" and #v<=36 and (v=="" or v:match("^%d+$") or v:match("^rbxassetid://%d+$")))
			or (k=="subtabType" and type(v)=="number" and Header.styles[v]~=nil)
			or (k=="sidebarWidth" and type(v)=="number" and v%1==0 and (v==0 or (v>=140 and v<=224)))
			or (k=="gap" and type(v)=="number" and v%1==0 and v>=0 and v<=24) then
			patch[k]=v
		elseif strict then error("Invalid header option "..tostring(k),2) end
	end
	-- Preserve intentional custom widths. Earlier profiles stored 8/8/100
	-- unconditionally, even when the user had never touched the holder.
	if patch.alignSubtabs==nil and (patch.tabLeft or patch.tabRight or patch.tabWidthPercent) then
		local inherited=not strict and patch.tabLeft==8 and patch.tabRight==8 and patch.tabWidthPercent==100
		patch.alignSubtabs=inherited
	end
	return patch
end

local function followSections(w)
	local h=w.header
	if not h.alignSubtabs then return end
	local left,right=Policy.sectionInsets(w)
	if h.tabLeft==left and h.tabRight==right and h.tabWidthPercent==100 then return end
	local function sync(key,value)
		h[key]=value
		local control=w.headerControls and w.headerControls[key]
		if control and control.value~=value then control:set(value,true) end
	end
	sync("tabLeft",left)
	sync("tabRight",right)
	sync("tabWidthPercent",100)
end
function Header.caption(w)
	local h,page=w.header,w.headerPage
	if not page then return end
	local parts={page.tab}
	if page.group and page.item then table.insert(parts,page.group) end
	if page.item then table.insert(parts,page.item) end
	local text=h.pages[page.id]
	if not text then
		if h.format=="Page only" then text=page.item or page.tab
		elseif h.format=="Tab only" then text=page.tab
		else text=table.concat(parts,"  "..h.separator.."  ") end
	end
	w.breadcrumb.Text=text
	w.breadcrumb.TextXAlignment=Enum.TextXAlignment[h.pageAlign]
end
function Header.place(w,width)
	followSections(w)
	local h,bar=w.header,w.root.TitleBar
	bar.Visible=true
	bar.Position,bar.Size=UDim2.fromOffset(0,0),UDim2.new(1,0,0,38)
	w.root.HeaderLine.Visible=h.showTopBar and h.headerLine
	local slot=bar.SearchSlot
	local search=h.search
	local button=w.profileButton
	local configs=h.configs and button~=nil
	local room=math.max(1,width-24)
	local gap=math.min(h.gap,math.floor(room/10))
	local cw=configs and 30 or 0
	local sw=search and 30 or 0
	local sizes={Title=math.max(1,room-cw-sw-gap*((configs and 1 or 0)+(search and 1 or 0))),Search=sw,Configs=cw}
	local x=12
	for _,key in ipairs(string.split(h.order," / ")) do
		local size=sizes[key]
		if size==0 then continue end
		local obj=key=="Title" and w.title or key=="Search" and slot or button
		obj.Position=UDim2.fromOffset(x,key=="Title" and 0 or 5)
		obj.Size=UDim2.fromOffset(size,key=="Title" and 37 or 26)
		x+=size+gap
	end
	w.title.Text,w.title.TextXAlignment=h.title,Enum.TextXAlignment[h.titleAlign]
	if button then button.Visible=configs end
	slot.Visible=search
end
-- Reuse the widgets and their connections. The transparent host occupies
-- just the active icons at the end of the page row in compact mode.
function Header.compact(w,ui,x,y,width)
	local h,bar=w.header,w.root.TitleBar
	w.title.Visible=h.showTopBar or w.title.Parent~=bar
	w.root.MoveWindow.Visible=not h.showTopBar
	if h.showTopBar then return 0 end
	local gap=math.clamp(h.gap,4,10)
	local count=0
	for _,key in ipairs(string.split(h.order," / ")) do
		local button=key=="Search" and bar.SearchSlot or key=="Configs" and w.profileButton
		if button and button.Visible then
			button.Position=UDim2.fromOffset(count*(30+gap),5)
			button.Size=UDim2.fromOffset(30,26)
			count+=1
		end
	end
	if ui.accountRow then
		ui.profileArrow.Visible=false
		ui.profileRule.Visible=false
		w.profileCaption.Visible=false
		w.profileButton.Icon.Position=UDim2.fromScale(.5,.5)
	end
	local span=math.max(0,count*(30+gap)-gap)
	bar.Visible=count>0
	bar.Size=UDim2.fromOffset(span,37)
	bar.Position=UDim2.fromOffset(x+width-12-span,y)
	return count>0 and span+gap or 0
end

-- The title moves between the two drag surfaces bound in Resize.attach.
-- Search and configuration buttons stay in the top bar.
function Header.positionTitle(w,ui,horizontal,stack)
	local rail,tabs,list=w.rail,ui.tabs,w.sidebar
	local holder=ui.dockTitle
	local title=w.title
	local top=w.root.TitleBar
	local moved=false
	local offset=UDim2.fromOffset
	if w.header.titlePlacement=="Tab holder" and w.header.title~="" then
		if horizontal and rail.Size.X.Offset>=178 then
			local reserve=math.min(math.clamp((utf8.len(w.header.title) or 8)*8+26,104,186),rail.Size.X.Offset-76)
			holder.Position=rail.Position-ui.surface.Position
			holder.Size=offset(reserve,rail.Size.Y.Offset)
			rail.Position+=offset(reserve,0)
			rail.Size-=offset(reserve,0)
			moved=true
		elseif not horizontal and rail.Size.X.Offset>=48 and ui.surface.Size.Y.Offset>=220 then
			-- The surface can include a second list or even the entire page.
			-- Keep the title inside the primary rail, including right-hand rails.
			local height=38
			if w.groupedRail then
				height=w.header.showBadge and 58 or (w.header.subtitle~="" and 46 or 36)
			end
			local gap=offset(0,height)
			holder.Position=rail.Position-ui.surface.Position
			holder.Size=offset(rail.Size.X.Offset,height)
			rail.Position+=gap
			if not stack then rail.Size-=gap end
			-- Only a stacked list shares vertical space with the primary buttons.
			if stack then
				ui.railLine.Position+=gap
				tabs.Position+=gap
				tabs.Size-=gap
				list.Size=offset(list.Size.X.Offset,math.max(1,list.Size.Y.Offset-height))
				if w.account then w.account.Position-=gap end
			end
			moved=true
		end
	end
	holder.Visible=moved
	local narrow=moved and holder.Size.X.Offset<96
	-- Fit short two-line titles on an icon rail without reducing the desktop font.
	if narrow and not ui.titleLimit then
		ui.titleLimit=w.UI:make("UITextSizeConstraint",title,{MinTextSize=10,MaxTextSize=12})
	end
	if ui.titleLimit then ui.titleLimit.Parent=narrow and title or nil end
	title.TextScaled=narrow
	title.TextWrapped=narrow
	local branded=moved and w.groupedRail
	if branded and not ui.monogram then
		local draw=w.UI
		local tile=draw:box(holder,"Badge",11,13,32,32,"Control",8)
		ui.monogram=draw:text(tile,"Initials","",4,0,24,32,"PrimaryColor",true,14,nil,"Window title",true)
		ui.tagline=draw:text(holder,"Subtitle","",52,30,draw:span(60),13,"Muted",false,11,nil,"Tab groups",true)
	end
	if ui.monogram then
		local classic=w.styleMode=="Classic"
		if ui.classicMark~=classic then
			ui.classicMark=classic
			w.Theme:bind(ui.monogram.Parent,{BackgroundColor3=classic and "PrimaryTextColor" or "Control"})
			w.Theme:bind(ui.monogram,{TextColor3=classic and "Rail" or "PrimaryColor"})
		end
		ui.monogram.Parent.Visible=branded==true and w.header.showBadge
		local id=w.header.logo or ""
		local image=branded and w.header.showBadge and id~=""
		if image and not ui.logo then
			ui.logo=w.UI:make("ImageLabel",holder,{Name="Logo",Size=offset(32,32),Position=offset(11,13),
				ScaleType=Enum.ScaleType.Fit,BackgroundTransparency=1})
		end
		if ui.logo then
			ui.logo.Visible=image==true
			ui.logo.Image=image and ("rbxassetid://"..id:match("%d+$")) or ""
		end
		if image then ui.monogram.Parent.Visible=false end
		ui.tagline.Visible=branded==true and w.header.subtitle~=""
	end
	if moved then
		title.Parent=holder
		local inset=narrow and 4 or 11
		title.Size=UDim2.new(1,-2*inset,1,0)
		title.Position=offset(inset,0)
		if narrow then title.TextXAlignment=Enum.TextXAlignment.Center end
		if branded then
			local first=utf8.offset(w.header.title,2)
			ui.monogram.Text=w.header.monogram~="" and w.header.monogram or string.upper(string.sub(w.header.title,1,(first or (#w.header.title+1))-1))
			ui.tagline.Text=w.header.subtitle
			local x=w.header.showBadge and 52 or 12
			local height=holder.Size.Y.Offset
			local y=math.floor((height-(ui.tagline.Visible and 36 or 21))/2)
			title.Position=offset(x,y)
			title.Size=UDim2.new(1,-x-8,0,21)
			ui.tagline.Position=offset(x,y+19)
			ui.tagline.Size=UDim2.new(1,-x-8,0,13)
		end
	elseif title.Parent~=top then title.Parent=top end
end
-- Selecting full height brings the existing title, tabs and filter into one
-- compatible arrangement. Explicit choices and a pinned dock take precedence.
local function sidebarOptions(patch,locked)
	if patch.sidebarHeight=="Full height" then
		patch.tabDisplay=patch.tabDisplay or "Grouped"
		patch.titlePlacement=patch.titlePlacement or "Tab holder"
		patch.format=patch.format or "Hidden"
		if not locked then patch.subtabs=patch.subtabs or "Page header" end
	end
	return patch
end

function Header.init(w,o)
	local defaults={logo="",sidebarHeight="Auto",sidebarWidth=0,footerTitle="",footerSubtitle="",subtitle=o.railSubtitle or "",monogram=o.monogram or "",titlePlacement="Top bar",headerLine=true,railLine=true,sidebarLine=true,rowLines=true,
		subtabType=1,markAlign="Left",tabAlign="Auto",autoExpandGroups=true,tabDisplay="Icons",title=w.title.Text,order=orders[1],titleAlign="Left",pageAlign="Left",format="Breadcrumb",subtabs="Dock",alignSubtabs=true,
		search=true,configs=o.quickProfiles==true,gap=8,separator="/",pages={}}
	for k in pairs(sidebarSwitches) do defaults[k]=true end
	for k,range in pairs(metrics) do defaults[k]=range[3] end
	-- Explicit sidebar logos opt into a grouped title. Plain windows open
	-- with their title in the top bar and the original docked navigation.
	if o.header and o.header.logo and o.header.logo~="" then
		defaults.tabDisplay,defaults.titlePlacement="Grouped","Tab holder"
	end
	for k,v in pairs(sidebarOptions(Header.read(o.header,true),o.dockLocked)) do defaults[k]=v end
	if defaults.logo~="" and o.header.showBadge==nil then defaults.showBadge=true end
	w.defaultHeader=defaults
	w.header=Header.read(defaults)
	w.saveHeader=w.saveHeader or w.appearanceSettings or o.header~=nil or o.quickProfiles==true
end
local function update(w)
	local h=w.header
	w.saveHeader=true
	if not h.search then w.closeSearch() w:clearPageFilter() end
	w.refreshDock() -- Places the header, follows section edges and lays out the page once.
	Header.caption(w)
	if w.headerControls then
		for key,control in pairs(w.headerControls) do
			if control.value~=h[key] then control:set(h[key],true) end
		end
		local picker=w.subtabDesignPicker
		if picker and picker.value~=Header.styles[h.subtabType] then picker:set(Header.styles[h.subtabType],true) end
		local edit=w.pageTitleEditor
		if edit then edit:set(h.pages[w.titleTarget.value] or "",true) end
	end
	w.SaveManager:changed()
end
function Header.set(w,patch)
	local changes=sidebarOptions(Header.read(patch,true),w.dockLocked)
	if w.dockLocked then changes.subtabs=nil end
	if changes.logo and changes.showBadge==nil then changes.showBadge=changes.logo~="" end
	for k,v in pairs(changes) do w.header[k]=v end
	if changes.sidebarHeight=="Full height" and w.dock~="Left" and not w.dockLocked then w:setDock("Left") end
	update(w)
end
function Header.setPage(w,title,id)
	id=id or (w.headerPage and w.headerPage.id)
	assert(valid(id,512) and (title==nil or valid(title,320)),"Expected a page key and a single line of text")
	w.header.pages[id]=title~="" and title or nil
	update(w)
end
function Header.restore(w,raw)
	if not raw then return end
	-- A placement-only profile should never overwrite titles, margins or toolbar choices.
	local first=next(raw)
	-- A direct library user can enable these preferences at runtime without
	-- constructing a Settings editor. Restore an explicitly saved header too.
	local hasGroupOptions=raw.autoExpandGroups~=nil or raw.subtabDotGap~=nil
	if (not w.saveHeader and not hasGroupOptions) or (first=="subtabs" and not next(raw,first)) then
		local placement=raw.subtabs
		if not w.dockEnforced and placement~=w.header.subtabs and table.find(choices.subtabs,placement) then
			Header.set(w,{subtabs=placement})
		end
		return
	end
	local placement=w.header.subtabs
	w.header=Header.read(w.defaultHeader)
	for k,v in pairs(Header.read(raw)) do w.header[k]=v end
	if w.dockEnforced then w.header.subtabs=placement end
	update(w)
end
function Header.editor(w,tab,pages)
	local ids={}
	for _,page in ipairs(pages) do
		if not page.groups then table.insert(ids,page.name)
		else for _,group in ipairs(page.groups) do
			for _,item in ipairs(group.items) do table.insert(ids,page.name.."/"..item) end
		end end
	end
	table.insert(ids,"Settings/Header")
	tab:createSubTab({text="Header",group="Appearance",build=function(page)
		local bar=page:createSection({text="Top bar",id="header.bar"})
		local label=page:createSection({text="Page title",position="Right",id="header.label"})
		local controls={}
		w.headerControls=controls
		local function add(parent,kind,key,text,opts)
			opts=opts or {}
			opts.text,opts.id,opts.save=text,"header."..key,false
			if kind=="Switch" then opts.state=w.header[key] else opts.default=w.header[key] end
			opts.list=choices[key]
			opts.callback=opts.callback or function(v) Header.set(w,{[key]=v}) end
			controls[key]=parent["create"..kind](parent,opts)
		end
		add(bar,"Switch","showTopBar","Show top bar")
		add(bar,"Input","title","Window title",{maxLength=80})
		add(bar,"Dropdown","titlePlacement","Title position")
		add(bar,"Dropdown","order","Item order")
		add(bar,"Dropdown","titleAlign","Alignment")
		add(bar,"Slider","gap","Item gap",{min=0,max=24,step=1,suffix=" px",type=require(script.Parent.Variants).primary(w,"Slider")})
		add(bar,"Switch","search","Show search")
		bar:createParagraph({text="Drag the window title, page title or empty top bar to move the window. With the top bar hidden, you can also drag the bottom center grip."})
		local rail=page:createSection({text="Grouped sidebar",id="header.grouped"})
		add(rail,"Dropdown","sidebarHeight","Sidebar height")
		add(rail,"Dropdown","tabDisplay","Tab labels")
		local preferred=w.header.sidebarWidth
		w.sidebarWidthEditor=rail:createSlider({text="Sidebar width",id="header.sidebarWidth",min=140,max=224,step=1,
			type=require(script.Parent.Variants).primary(w,"Slider"),suffix=" px",save=false,
			default=preferred~=0 and preferred or w.groupedRail and w.wideRail or 170,
			callback=function(v) Header.set(w,{sidebarWidth=v}) end})
		rail:createButton({text="Automatic sidebar width",id="header.autoWidth",callback=function() Header.set(w,{sidebarWidth=0}) end})
		add(rail,"Switch","showCategories","Category headings")
		add(rail,"Switch","showIndent","Indent nested tabs")
		add(rail,"Switch","selectionFade","Fade selection")
		add(rail,"Switch","showBadge","Show title icon")
		add(rail,"Input","logo","Logo asset ID",{maxLength=36,callback=function(value)
			local id=value:match("^%d+$") or value:match("^rbxassetid://(%d+)$")
			if value~="" and not id then
				controls.logo:set(w.header.logo,true)
				w:notify({title="Logo",text="Enter a numeric image asset ID."})
				return
			end
			Header.set(w,{logo=id or "",showBadge=id~=nil})
		end})
		add(rail,"Input","monogram","Sidebar initials",{maxLength=3})
		add(rail,"Input","subtitle","Sidebar subtitle",{maxLength=60})
		rail:createParagraph({text="Full height moves the title to the left rail and subtabs into the header. Compact windows use the standard bar. Width applies to Grouped tabs."})
		local profiles=page:createSection({text="Profile shortcuts",id="header.profiles",position="Right"})
		add(profiles,"Switch","configs","Show config icon")
		add(profiles,"Switch","showProfileName","Active profile name")
		add(profiles,"Switch","showFooter","Show user row")
		add(profiles,"Switch","showFooterIcon","Show user icon")
		add(profiles,"Switch","showFooterText","Show user labels")
		add(profiles,"Input","footerTitle","Footer title",{maxLength=80})
		add(profiles,"Input","footerSubtitle","Footer subtitle",{maxLength=80})
		profiles:createParagraph({text="The user row sits at the bottom of a full-height sidebar. Hide the row to free its space. Clear either field to restore its original label."})
		add(label,"Dropdown","subtabs","Subtabs")
		controls.subtabs:setDockReadOnly(w.dockLocked)
		local lines=page:createSection({text="Divider lines",id="header.lines",position="Right"})
		add(lines,"Switch","headerLine","Below top bar")
		add(lines,"Switch","railLine","Between tabs and subtabs")
		add(lines,"Switch","sidebarLine","Beside page")
		add(lines,"Switch","rowLines","Between controls")
		local primary=require(script.Parent.Variants).primary(w,"Slider")
		local function sliders(card,keys,labels,reset)
			for index,key in ipairs(keys) do
				local range=metrics[key]
				add(card,"Slider",key,labels[index],{min=range[1],max=range[2],step=1,
					suffix=key=="tabWidthPercent" and "%" or " px",type=primary})
			end
			card:createButton({text=reset,id=keys==icons and "header.icons.reset" or keys==holder and "header.holder.reset" or "header.padding.reset",callback=function()
				local values={alignSubtabs=keys==margins or w.header.alignSubtabs}
				if keys==holder then values.tabAlign="Auto" values.markAlign="Left" values.autoExpandGroups=true end
				for _,key in ipairs(keys) do values[key]=metrics[key][3] end
				Header.set(w,values)
			end})
		end
		local gaps=page:createSection({text="Icon spacing",id="header.icons"})
		sliders(gaps,icons,{"Tab icon gap","Subtab icon gap"},"Reset icon spacing")
		gaps:createParagraph({text="Space between an icon and its label. Text-only items keep their existing alignment."})
		local padding=page:createSection({text="Page subtab padding",id="header.padding"})
		add(padding,"Switch","alignSubtabs","Align to sections")
		sliders(padding,margins,{"Left","Right","Top","Bottom","Corner radius"},"Reset padding")
		padding:createParagraph({text="Drag the six dots between the page and the main tabs. Editing left, right or width switches to manual sizing."})
		local box=page:createSection({text="Subtab holder",position="Right",id="header.holder"})
		w.subtabDesignPicker=box:createDropdown({text="Page style",id="header.subtabType",list=Header.styles,
			default=Header.styles[w.header.subtabType],save=false,callback=function(value)
				Header.set(w,{subtabType=table.find(Header.styles,value)})
			end})
		add(box,"Switch","autoExpandGroups","Expand groups when they fit")
		add(box,"Dropdown","tabAlign","Page alignment")
		add(box,"Dropdown","markAlign","Indicator alignment")
		sliders(box,holder,{"Page width","Page height","Inner padding X","Inner padding Y","Tab gap","Indicator dot gap"},"Reset holder")
		box:createParagraph({text="Dot gap adjusts the space before the label or icon in the Dot style. Groups use menus on narrow rows. Dropdown always keeps a single selector."})
		local dock=page:createSection({text="Docked subtab size",id="header.dock"})
		local width,height=w:getDockSize()
		w.dockWidthSlider=dock:createSlider({text="Side width",id="header.dockWidth",min=100,max=280,step=1,suffix=" px",type=primary,
			default=width,save=false,callback=function(v) w:setDockSize(v,nil) end})
		w.dockHeightSlider=dock:createSlider({text="Top / bottom height",id="header.dockHeight",min=46,max=120,step=1,suffix=" px",type=primary,
			default=height,save=false,callback=function(v) w:setDockSize(nil,v) end})
		dock:createButton({text="Reset dock size",id="header.dock.reset",callback=function() w:resetDockSize() end})
		add(label,"Dropdown","format","Display")
		add(label,"Dropdown","separator","Separator")
		add(label,"Dropdown","pageAlign","Alignment")
		w.titleTarget=label:createDropdown({id="header.target",text="Page",list=ids,search=true,default=ids[1],save=false,
			callback=function(id) w.pageTitleEditor:set(w.header.pages[id] or "",true) end})
		w.pageTitleEditor=label:createInput({text="Custom page title",id="header.custom",placeholder="Use the original title",maxLength=80,
			save=false,default=w.header.pages[ids[1]] or "",callback=function(v) Header.setPage(w,v,w.titleTarget.value) end})
		label:createButton({text="Clear page override",id="header.clear",callback=function() Header.setPage(w,nil,w.titleTarget.value) end})
		bar:createButton({text="Reset header",id="header.reset",callback=function() Header.restore(w,w.defaultHeader) end})
	end})
end
return Header
