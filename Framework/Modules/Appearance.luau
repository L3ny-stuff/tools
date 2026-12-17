-- Visual styles affect surfaces and typography. Navigation is chosen independently.
local Policy=require(script.Parent.LayoutPolicy)
local Presets=require(script.Parent.Parent.Themes.Presets)
local Validate=require(script.Parent.Validate)
local Variants=require(script.Parent.Variants)
local Fonts=require(script.Parent.Fonts)
local Spacing=require(script.Parent.Spacing)
local LayoutPresets=require(script.Parent.LayoutPresets)
local Appearance={presets=LayoutPresets.names}
-- The built-in Settings page uses one paired list. Keep the full API catalogs
-- and numeric IDs stable for existing scripts and saved profiles.
local menuPresets={"Classic","Onyx","Fluent","Studio","Inspector","Ribbon","Material","Reader","Toolbar","Palette"}
local menuLayouts,menuStyles={},{}
for i,name in ipairs(menuPresets) do
	local recipe=LayoutPresets.recipes[name]
	menuLayouts[i],menuStyles[i]=recipe.layout,recipe.style
end
Appearance.choices=table.freeze({
	presets=table.freeze(menuPresets),layouts=table.freeze(menuLayouts),styles=table.freeze(menuStyles),
})
local layouts={"Sidebar","Console","Horizontal","Floating","Minimal","Dashboard","Inspector","Workbench","Reader","Frost","Ribbon","Crossbar","Shelf","Bookends","Navigator","Onyx","Cobalt","Jade","Slate","Dusk"}
-- Stable order: name, palette, section, radius, row height,
-- card gap, extra space between rows, shadow, base, accent, surface.
local recipes={
	{"Classic","Default",1,12,40,12,0,true,"20252B","87ABFF","1A1D21"},
	{"Console","Midnight",9,13,37,12,0,true,"10131A","4C98FF","12161D"},
	{"Terminal","Terminal",8,1,33,8,0,false,"0C1715","77EBA2","152A21"},
	{"Blueprint","Blueprint",11,3,36,14,1,false,"101C32","79A0FF","212A40"},
	{"Soft glass","Iris",14,18,44,15,3,true,"241B38","B999FF","382B58"},
	{"Paper","Parchment",4,3,46,20,3,false,"F3ECD8","89532A","FFFBF0"},
	{"Graphite","Graphite",3,6,35,9,0,false,"171A1F","AFBCCD","282C34"},
	{"Pill","Porcelain",7,20,44,16,4,true,"ECE8FF","765DC5","FAF9FF"},
	{"Ember","Ember",12,7,39,11,1,true,"271813","FF9960","35221A"},
	{"Porcelain","Porcelain",15,14,45,16,3,false,"E6EAF0","385983","FFFFFF"},
	{"Orchid","Orchid",2,14,41,13,2,true,"261932","D095FC","352348"},
	{"Signal","Electric",10,5,38,10,1,false,"131828","51E4F3","212A40"},
	{"Ledger","Blueprint paper",6,4,34,9,0,false,"E1E9F8","294F9C","F7FBFF"},
	{"Meadow","Forest",16,16,43,14,2,true,"11251E","7CDEAC","213B2D"},
	{"Editorial","Inkstone",13,0,48,18,4,false,"181C26","A4BEDD","292F3D"},
	{"Coral","Sorbet",1,18,42,14,3,true,"FAE6DF","AD442B","FFFBF0"},
	{"Frost","Midnight",1,11,34,10,0,true,"111418","88DBCD","22262D"},
	{"Studio ink","Graphite",4,4,35,9,1,false,"121821","FFBA69","222936"},
	{"Lagoon","Forest",3,15,42,14,2,true,"0E2531","59DEDD","183946"},
	{"Notebook","Parchment",6,7,46,18,4,false,"FCF6EE","94603B","FFFDF9"},
	{"Ribbon","Blueprint paper",18,7,37,10,1,false,"E8EFF9","2E5892","FCFEFF"},
	{"Crossbar","Terminal",17,4,34,13,0,false,"101B20","81DCCC","19282C"},
	{"Shelf","Orchid",19,16,43,12,3,true,"1E1830","DBACFA","31274A"},
	{"Bookends","Parchment",20,5,40,9,1,true,"F4EDDF","8B4A35","FFFDF6"},
	{"Daylight","Light",1,7,40,10,0,false,"F4F6FA","0067C0","FFFFFF"},
	{"Marine","Deep sea",1,8,38,12,1,false,"131B2B","67D6D0","1A2436"},
	{"Linen","Parchment",1,6,46,18,2,false,"FAF9F6","386459","FFFFFF"},
	{"Carbon ink","Carbon",1,5,34,9,0,false,"17191B","F7C778","1E2125"},
	{"Cloud","Snow",1,9,40,12,1,true,"F7F7F8","2358AE","FFFFFF"},
	{"Violet ink","Iris",1,12,38,14,2,true,"211F2C","C3AEFF","282636"},
	{"Onyx","Carbon",1,15,39,10,0,false,"0C0D13","537EFF","111219"},
	{"Cobalt","Midnight",1,8,34,8,0,false,"0D1117","6AA4FF","141A23"},
	{"Jade","Carbon",1,12,40,14,0,false,"0D1315","62D8BA","141F21"},
	{"Slate","Carbon",1,8,36,10,0,false,"141517","AEC6FA","1D1F22"},
	{"Dusk","Carbon",1,14,42,12,2,false,"111017","B69AFF","1A1923"},
}
-- Family, size, heading weight, optional heading face and numeric face.
local fonts={
	Onyx={"Roboto",15,"Medium"},
	Cobalt={"Roboto",14,"Medium",nil,"Roboto Mono"},
	Jade={"Builder Sans",16,"Bold","Builder Sans"},
	Slate={"Source Sans",17,"Bold","Source Sans","Roboto Mono"},
	Dusk={"Montserrat",15,"Bold","Montserrat"},
	Daylight={"Builder Sans",16,"Bold"}, Marine={"Roboto",15,"Bold","Builder Sans"},
	Linen={"Source Sans",17,"Medium"}, ["Carbon ink"]={"Roboto",14,"Medium",nil,"Roboto Mono"},
	Cloud={"Builder Sans",16,"Bold"}, ["Violet ink"]={"Montserrat",15,"Medium",nil,"Roboto Mono"},
	Ribbon={"Source Sans",16,"Bold","Builder Sans"}, Crossbar={"Roboto",14,"Medium","Roboto Mono","Roboto Mono"},
	Shelf={"Montserrat",16,"Bold"}, Bookends={"Builder Sans",16,"Bold italic","Source Sans"},
	Console={"Roboto",15,"Medium"}, Terminal={"Roboto Mono",14,"Bold"},
	Blueprint={"Roboto",15,"Bold","Roboto Mono","Roboto Mono"},
	["Soft glass"]={"Montserrat",15,"Medium"}, Paper={"Source Sans",17,"Bold italic"},
	Graphite={"Builder Sans",15,"Bold"}, Pill={"Montserrat",15,"Bold"},
	Ember={"Roboto",16,"Bold","Montserrat"}, Porcelain={"Source Sans",17,"Medium"},
	Orchid={"Montserrat",15,"Medium"}, Signal={"Roboto",15,"Bold","Roboto Mono"},
	Ledger={"Roboto Mono",14,"Medium","Roboto"}, Meadow={"Builder Sans",16,"Medium","Montserrat"},
	Editorial={"Source Sans",17,"Bold italic","Montserrat"}, Coral={"Montserrat",15,"Medium"},
	Frost={"Builder Sans",14,"Medium"}, ["Studio ink"]={"Roboto",15,"Bold","Builder Sans","Roboto Mono"},
	Lagoon={"Montserrat",15,"Medium","Roboto"}, Notebook={"Source Sans",17,"Italic","Source Sans","Roboto Mono"},
}
local feedback={"By variant","Instant","Ease","Spring","Pop","Bounce","Sweep","Turn"}
local choices={presetScope={"Full preset","Layout only"},presetButtons={"Rows","Column"},headingPlacement={"Auto","Inside","Above"},feedback=feedback,popupMotion=feedback,density={"Default","Compact","Comfortable","Spacious"},corners={"Default","Square","Soft","Round"},
	motionSpeed={"Normal","Quick","Relaxed","Off"}}
local function options(w,opts,strict)
	local patch={}
	for key,value in pairs(opts) do
		if (key=="density" or key=="corners") and value=="Preset" then value="Default" end
		if (choices[key] and table.find(choices[key],value)) or ((key=="keepFont" or key=="plainSections") and type(value)=="boolean") then patch[key]=value
		elseif strict then error("Invalid appearance setting "..tostring(key),2) end
	end
	for k,v in pairs(patch) do w[k]=v end
	local motion=w.UI.Motion
	motion.speedFactor=({Normal=1,Quick=.66,Relaxed=1.32,Off=1})[w.motionSpeed]
	motion.disabled=w.motionSpeed=="Off"
	if motion.disabled then motion:stopTabReveals() end
	local function index(name) local i=table.find(feedback,name) return i and i>1 and i-2 or nil end
	motion.feedback,motion.popup=index(w.feedback),index(w.popupMotion)
	w.Theme._motion=motion
end
Appearance.externalTitles=table.freeze({Onyx=true,Cobalt=true,Jade=true,Slate=true,Dusk=true})
local function typography(w,r)
	if w.keepFont then return end
	local t=fonts[r[1]]
	if not t then Fonts.apply(w,w.defaultFont,w.defaultStyle,w.baseFonts) return end
	local frost=r[1]=="Frost" or Appearance.externalTitles[r[1]]
	Fonts.apply(w,t[1],"Regular",{
		["All labels"]={size=t[2]},["Window title"]={font=t[4],fontStyle="Bold",size=math.min(17,t[2]+1)},
		["Section titles"]={font=t[4],fontStyle=t[3],size=frost and 11 or math.min(17,t[2]+1)},
		["Tab groups"]={font=t[4],size=frost and 11 or 13},Values={font=t[5],size=math.max(12,t[2]-2)},
	})
end
local byName,names={},{}
for i,r in ipairs(recipes) do
	r.id=i
	byName[r[1]],names[i]=r,r[1]
	table.freeze(r)
end
Appearance.names,Appearance.layouts=table.freeze(names),table.freeze(layouts)
local function get(name)
	local r=type(name)=="number" and recipes[name] or byName[name]
	assert(r,"Unknown style "..tostring(name))
	return r
end
function Appearance.valid(name) return byName[name]~=nil end
function Appearance.layoutValid(name) return table.find(layouts,name)~=nil end
function Appearance.section(w)
	-- Presets use plain inherited cards. Explicit section variants still render.
	if w.plainSections or w.headingPlacement=="Above" then return nil end
	local r=byName[w.styleMode]
	if not r or r.id==1 or next(Variants.projectDefaults) then return nil end
	-- A section title is not a button. Full bands and framed headings
	-- belong to explicit variants, never to an inherited appearance.
	if r[3]==2 or r[3]==5 or r[3]==7 or r[3]==10 or r[3]==18 or r[3]==20 then return nil end
	return Variants.catalog.Section[r[3]] and r[3] or nil
end

local function sync(w)
	if w.styleSelector then w.styleSelector:set(w.styleMode,true) end
	if w.layoutSelector then w.layoutSelector:set(w.design.NavigationStyle,true) end
	Spacing.sync(w)
	for key,picker in pairs(w.appearancePickers or {}) do
		if picker.value~=w[key] then picker:set(w[key],true) end
	end
	if w.appearanceChanged then w.appearanceChanged() end
end

local function apply(w,r,policy,layout,keepPalette,moveDock,presetColors)
	local base=w.originalDesign
	local d=table.clone(base)
	d.NavigationStyle=layout
	if r.id~=1 then
		d.WindowRadius,d.SectionRadius,d.RowHeight=r[4],r[4],r[5]
		d.SectionGap,d.ComponentSpacing=r[6],r[7]
	end
	if r[1]=="Frost" then d.RowPadding=4 d.SectionPadding=10 end
	local size=({Compact=30,Comfortable=40,Spacious=50})[w.density]
	if size then d.RowHeight=size d.RowPadding=math.floor(size/5)-3 d.ComponentSpacing=math.max(0,(size-30)/5) end
	local radius=({Square=0,Soft=8,Round=18})[w.corners]
	if radius then d.WindowRadius,d.SectionRadius=radius,radius end
	for key,value in pairs(w.spacing) do d[key]=value end
	w.design=table.freeze(d)
	w.UI.design,w.tokens,w.layoutPolicy,w.styleMode=w.design,w.design,policy,r[1]
	w.inlineLayout=layout=="Custom" and w.wasInline
	w.UI.surfaces:setClassic(r.id==1 and not next(Variants.projectDefaults))
	if not keepPalette then
		-- Only deliberate switches animate. Loading or constructing a window is immediate.
		if w.mounted and w.animation~=0 then w.Theme._blend=.19*w.UI.Motion.speedFactor end
		Presets.apply(w,r[2])
		local theme=w.Theme
		local color={}
		for _,key in ipairs({"WindowTransparency","SectionTransparency","ControlTransparency","RailTransparency","PageTransparency","SidebarTransparency","ShadowTransparency","Shadows"}) do color[key]=w.defaults[key] end
		if r.id~=1 then
			color.Shadows=r[8]
			color.SectionTransparency=r[1]=="Soft glass" and .37 or .04
			color.WindowTransparency=r[1]=="Soft glass" and .23 or .025
			color.PrimaryColor=Color3.fromHex(r[10])
			color.Window=Color3.fromHex(r[9])
			color.Section=Color3.fromHex(r[11])
		end
		if Appearance.externalTitles[r[1]] and r[1]~="Onyx" then
			for k,v in pairs(LayoutPresets.recipes[r[1]].colors) do color[k]=v end
		elseif r[1]=="Onyx" then
			for k,code in pairs({Rail="08090E",Sidebar="101118",Page="0C0D13",Control="191A23",TabOnColor="282931",Divider="1C1D25",Line="1C1D25",PrimaryTextColor="F1F1F5",SecondaryTextColor="CFD0D8",Muted="868997",Selected="1B1D28"}) do color[k]=Color3.fromHex(code) end
		end
		if r[1]=="Console" then
			for k,code in pairs({Rail="10131A",Sidebar="141821",Page="0D1016",Control="1B2029",TabOnColor="1C324E",Divider="282F3A",Line="222831",Muted="8694A9"}) do color[k]=Color3.fromHex(code) end
		end
		if r[1]=="Frost" then
			for k,code in pairs({Rail="15191F",Sidebar="14181D",Page="111418",Control="353B44",TabOnColor="323940",Divider="3C434D",Line="191D22",Muted="959DAA",PrimaryTextColor="F5F7FB",SecondaryTextColor="D4D9E1",Selected="334B4B"}) do color[k]=Color3.fromHex(code) end
			color.SectionTransparency,color.WindowTransparency,color.ControlTransparency=.20,.105,.12
		end
		if presetColors then for k,v in pairs(presetColors) do color[k]=v end end
		theme:apply(color)
		theme._blend=nil
		typography(w,r)
	end
	if w.root then
		local corner=w.root:FindFirstChildOfClass("UICorner")
		if corner then corner.CornerRadius=UDim.new(0,d.WindowRadius or d.CornerRadius or 12) end
		local vertical=w.presetButtons=="Column"
		for _,row in ipairs(w.presetGroups or {}) do
			if row.vertical~=vertical then
				row.vertical=vertical
				row:layoutButtons()
				row.owner.layoutHeight=nil
			end
		end
		for section in pairs(w.designSections) do
			if section.root.Parent and section.paintStyle then section:paintStyle() end
		end
		if not moveDock or not w:setDock(policy.dock) then w.refreshDock() end
		sync(w)
		if w.SaveManager then w.SaveManager:changed() end
	end
end
function Appearance.init(w,o)
	w.originalDesign,w.originalPolicy,w.wasInline=w.design,w.layoutPolicy,w.inlineLayout
	w.styleMode="Classic"
	w.UI.surfaces:setClassic(not next(Variants.projectDefaults))
	w.plainSections=false
	w.presetButtons,w.headingPlacement,w.presetScope="Rows","Auto","Full preset"
	w.baseFonts=Fonts.copy(w.labelFonts)
	w.allowAppearance=o.styleMode~=nil or o.spacing~=nil or o.sectionSpacing~=nil or o.appearanceOptions~=nil
	w.initialControlPadding=Spacing.controls(o.controlPadding,true)
	w.controlPadding=Spacing.controls(w.initialControlPadding)
	w.spacing,w.sectionSpacing=Spacing.read(o.spacing,false,true),Spacing.sections(o.sectionSpacing,true)
	w.density,w.corners,w.motionSpeed,w.keepFont,w.feedback,w.popupMotion="Default","Default","Normal",false,"By variant","By variant"
	options(w,o.appearanceOptions or {},true)
	if w.allowAppearance and not o.styleMode then
		apply(w,get(1),w.layoutPolicy,w.design.NavigationStyle,true,false)
	end
	if o.styleMode then Appearance.style(w,o.styleMode) end
end
function Appearance.resetFont(w)
	local keep=w.keepFont
	w.keepFont=false
	typography(w,get(w.styleMode))
	w.keepFont=keep
	if w.SaveManager then w.SaveManager:changed() end
end
function Appearance.configure(w,opts)
	w.allowAppearance=true
	options(w,opts,true)
	apply(w,get(w.styleMode),w.layoutPolicy,w.design.NavigationStyle,true,false)
end
-- A style switch keeps the current dock, header, picker order and page motion.
function Appearance.style(w,name)
	local r=get(name)
	w.allowAppearance=true
	apply(w,r,w.layoutPolicy,w.design.NavigationStyle,false,false)
end
function Appearance.layout(w,name)
	local policy,title=Policy.resolve(name)
	w.allowAppearance=true
	w.wasInline=type(name)=="table"
	apply(w,get(w.styleMode),policy,title,true,true)
end
-- Apply a complete layout with one style pass. Keep application titles, tool
-- visibility, per-section overrides, user motion choices and locked navigation.
function Appearance.preset(w,name,scope)
	assert(scope==nil or table.find(choices.presetScope,scope),"Use Full preset or Layout only")
	local geometry=scope=="Layout only"
	local recipe=assert(LayoutPresets.recipes[name],"Unknown layout preset "..tostring(name))
	local policy,layout=Policy.resolve(recipe.layout)
	local header=table.clone(recipe.header)
	if w.dockLocked then header.subtabs=w.header.subtabs end
	w.allowAppearance,w.wasInline=true,false
	w.density="Default"
	if not geometry then w.corners=recipe.corners or "Default" end
	w.plainSections=name~="Classic"
	-- Layout-only mode takes the recipe's title position without changing
	-- the current theme, typefaces, corner preference or window effects.
	w.headingPlacement=geometry and (Appearance.externalTitles[recipe.style] and "Above" or "Inside") or "Auto"
	w.spacing=table.clone(recipe.spacing)
	w:setHeader(header)
	apply(w,get(geometry and w.styleMode or recipe.style),policy,layout,geometry,true,recipe.colors)
end

function Appearance.restore(w,saved)
	if not w.allowAppearance then return end
	local style=saved.styleMode
	local layout=saved.layoutMode
	if style and byName[style] and (Appearance.layoutValid(layout) or layout==w.design.NavigationStyle) then
		w.spacing,w.sectionSpacing=Spacing.read(saved.spacing),Spacing.sections(saved.sectionSpacing)
		w.density,w.corners,w.motionSpeed,w.keepFont,w.feedback,w.popupMotion="Default","Default","Normal",false,"By variant","By variant"
		w.plainSections=false
		w.presetButtons,w.headingPlacement,w.presetScope="Rows","Auto","Full preset"
		options(w,saved,false)
		local policy=layout==w.design.NavigationStyle and w.layoutPolicy or Policy.resolve(layout)
		apply(w,get(style),policy,layout,true,false)
	end
end

function Appearance.page(w,tab,options)
	assert(not w.hasAppearancePage,"One appearance page per window")
	w.hasAppearancePage,w.allowAppearance=true,true
	options=options or {}
	return tab:createSubTab({text=options.text or "Layout & style",group=options.group,build=function(page)
		-- A focused library inherits its own design and omits the comparison gallery.
		if not next(Variants.projectDefaults) then
			w.presetGroups={}
			local gallery=page:createSection({text="Layout presets",id="appearance.presets",spacing={SectionPadding=16,RowPadding=6,ComponentSpacing=0}})
			w.appearancePickers=w.appearancePickers or {}
			w.appearancePickers.presetScope=gallery:createDropdown({text="Apply",id="appearance.presetScope",
				list=choices.presetScope,default=w.presetScope,save=false,callback=function(v)
					w.presetScope=v
					w.SaveManager:changed()
				end})
			for i=1,#menuPresets,2 do
				local pair={}
				for j=i,math.min(i+1,#menuPresets) do
					local name=menuPresets[j]
					table.insert(pair,{text=name,id="appearance.preset."..name,callback=function() w:setLayoutPreset(name,w.presetScope) end})
				end
				local spec={id="appearance.presets."..i,buttons=pair}
				local row=w.presetButtons=="Column" and gallery:createButtonColumn(spec) or gallery:createButtons(spec)
				row.gap,row.buttonHeight=8,32
				row:layoutButtons()
				table.insert(w.presetGroups,row)
			end
		end
		local second=page:createSection({text="Layout and style",id="appearance.custom"})
		-- A restored or custom choice may be outside the menu. Display it as the
		-- current value without making it an eleventh option.
		local Dropdown=require(script.Parent.Parent.Components.Dropdown)
		local function activeLayout() return w.design.NavigationStyle end
		local function activeStyle() return w.styleMode end
		w.layoutSelector=Dropdown.create(w,second,{id="appearance.layout",text="Layout",list=menuLayouts,save=false,
			default=activeLayout(),callback=function(value) w:setLayoutMode(value) end},activeLayout)
		w.styleSelector=Dropdown.create(w,second,{id="appearance.style",text="Style",list=menuStyles,search=true,save=false,
			default=activeStyle(),callback=function(value) w:setStyleMode(value) end},activeStyle)
		second:createButton({text="Reset layout and style",id="appearance.reset",callback=function()
			if next(Variants.projectDefaults) then
				w:setLayoutMode("Sidebar")
				w:setStyleMode("Classic")
			else
				w:setLayoutPreset("Classic")
			end
		end})
		second:createButton({text="Configurations",id="appearance.save",callback=function() w:openProfiles() end})
		if w.presetGroups then
			second:createParagraph({text="To keep your colors and fonts, choose Layout only before selecting a preset."})
		end
		second:createParagraph({text="Save a configuration to keep your changes."})
		local extra=page:createSection({text="Preferences",id="appearance.prefs",position="Right"})
		w.appearancePickers=w.appearancePickers or {}
		local fields={"density","corners","headingPlacement"}
		if w.presetGroups then table.insert(fields,"presetButtons") end
		if not w.appearanceSettings then table.insert(fields,"motionSpeed") end
		for _,k in ipairs(fields) do
			local label=({density="Density",corners="Corners",motionSpeed="Motion speed",headingPlacement="Section titles",presetButtons="Preset buttons"})[k]
			w.appearancePickers[k]=extra:createDropdown({id="appearance."..k,text=label,list=choices[k],save=false,
				default=w[k],callback=function(v) Appearance.configure(w,{[k]=v}) end})
		end
		w.appearancePickers.plainSections=extra:createSwitch({text="Plain section titles",id="appearance.plainSections",save=false,state=w.plainSections,
			callback=function(v) Appearance.configure(w,{plainSections=v}) end})
		w.appearancePickers.keepFont=extra:createSwitch({text="Keep current font",id="appearance.keepFont",save=false,state=w.keepFont,
			callback=function(v) Appearance.configure(w,{keepFont=v}) end})
		local preview=page:createSection({text="Live preview",id="appearance.preview",position="Right"})
		preview:createSwitch({text="Enabled",id="appearance.enabled",state=true,save=false})
		preview:createSlider({type=Variants.primary(w,"Slider"),text="Amount",id="appearance.amount",min=0,max=100,default=64,save=false})
		sync(w)
	end})
end
function Appearance.motionPage(w,tab)
	tab:createSubTab({text="Motion",group="Appearance",build=function(page)
		local style=page:createSection({text="Transitions",id="motion.preferences"})
		style:createAnimationPicker()
		style:createPageAnimationPicker()
		w.appearancePickers=w.appearancePickers or {}
		for _,key in ipairs({"motionSpeed","feedback","popupMotion"}) do
			local title=({motionSpeed="Speed",feedback="Control feedback",popupMotion="Popup effect"})[key]
			w.appearancePickers[key]=style:createDropdown({text=title,id="appearance."..key,default=w[key],list=choices[key],save=false,
				callback=function(v) Appearance.configure(w,{[key]=v}) end})
		end
		local sample=page:createSection({text="Try motion",id="motion.example",position="Right"})
		local level=sample:createSlider({text="Amount",default=57,suffix="%",save=false})
		local choice=sample:createSegments({text="Selection",items={"A","B","C"},save=false})
		sample:createPicker({text="Popup",save=false})
		sample:createButton({text="Replay",id="motion.try",callback=function()
			level:set(level.value>50 and 18 or 82)
			choice:set(choice.value=="C" and "A" or "C")
		end})
		sample:createParagraph({text="By variant uses each control’s effect. Off stops motion. The device’s reduced motion setting always takes priority."})
	end})
end
return Appearance