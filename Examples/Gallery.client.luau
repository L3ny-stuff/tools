-- Standalone client gallery. Each displayed number is the type used on that row.
local UI = require(script:FindFirstChild("Leny") or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))
local active
-- Reuse one in-memory store across layout changes. It expires when Play ends.
local memory
local session={read=function() return memory end,write=function(json) memory=json return true end}
local layouts={"Sidebar","Horizontal","Floating","Minimal","Dashboard","Inspector","Workbench","Reader","Console","Frost","Ribbon","Crossbar","Shelf","Bookends","Custom"}
local custom = {
	base="Horizontal", gap=16, margin=14, threshold=414,
	columns=function(width) return width>=660 and 0.57 or 0.5 end,
	place=function(_,side) return side end,
}
local function show(layout, previous)
	local window = UI.new({
		name="LenyGallery", title="Element gallery", settingsTab=false, sizeX=824, sizeY=618,
		types={Checkbox=1,Switch=1,Slider=1,RangeSlider=1,Dropdown=1,Button=1,
			Input=1,Progress=1,Section=1,Divider=1,Keybind=1,ColorPicker=1},
		layout=layout=="Custom" and custom or layout,
		tokens={LabelSize=14,HeadingSize=15,ButtonSize=14,SectionRadius=8,ControlRadius=5,
			RowHeight=34,RowPadding=5,FieldHeight=26,ButtonHeight=28,ButtonGap=8},
		theme={PrimaryColor=Color3.fromHex("AFE0FF"),Window=Color3.fromHex("101319"),
			Page=Color3.fromHex("101217"),Section=Color3.fromHex("191C23"),Control=Color3.fromHex("242832"),
			Sidebar=Color3.fromHex("171A20"),Rail=Color3.fromHex("13161B"),TabOnColor=Color3.fromHex("2A394C"),
			Muted=Color3.fromHex("9099AC"),SectionTransparency=0,PageTransparency=0},
		profileStore=session, saveDesign=false, -- Include the design on export when needed.
	})
	active=window
	local tab=window:createTab({text="Components",icon="grid"})
	local function page(name,group) return tab:createSubTab({text=name,group=group}) end
	local function card(p,text,side,kind)
		return p:createSection({text=text,position=side,type=kind or 1})
	end
	local function caption(f,n) return string.format("%02d    %s",n,UI.types[f][n]) end
	local choices={"Studio","Daylight","Twilight","Night"}
	local palette={"AFE0FF","B7A1FF","FFA579","85DEB4","FF8FAB","FBD371"}
	local function notice(text) window:notify({title="Button pressed", text=text,duration=1.5}) end
	local first=page("Overview","Explore")
	local input=card(first,"Checkboxes")
	local chosen={}
	for i=1,6 do
		chosen[i]=input:createCheckbox({text=caption("Checkbox",i),id="overview."..i,type=i,state=i%2==1})
	end
	local actions=card(first,"Quick actions")
	actions:createButtons({
		{text="Check all",type=2,callback=function() for _,b in ipairs(chosen) do b:set(true) end end},
		{text="Clear",type=3,callback=function() for _,b in ipairs(chosen) do b:set(false) end end},
	})
	actions:createSlider({text="Preview level",type=1,default=63,suffix="%"})
	actions:createDivider({type=2})
	actions:createDropdown({text="Environment",type=1,list=choices,default=choices[1]})
	local right=card(first,"Color pickers","Right")
	for i=1,#UI.types.ColorPicker do
		right:createPicker({text=caption("ColorPicker",i),type=i,default=Color3.fromHex(palette[(i-1)%#palette+1])})
	end
	local fine=card(first,"Appearance","Right")
	fine:createPicker({text="Accent",key="PrimaryColor",type=1})
	fine:createSwitch({text="Live preview",type=1,state=window.livePreview,callback=function(on) window:setLivePreview(on) end})
	fine:createDropdown({text="Window layout",type=1,save=false,list=layouts,default=layout,search=true,callback=function(nextLayout)
		if nextLayout==layout then return end
		task.defer(function()
			if active~=window then return end
			local snapshot=window.SaveManager:getSavedData("Preview")
			-- Keep controls and theme while replacing the layout policy.
			local layoutData=snapshot.layout
			snapshot.layout={colorTransparency=layoutData.colorTransparency}
			window:destroy()
			show(nextLayout,snapshot)
		end)
	end})
	fine:createThemePicker({text="Palette",type=1})
	-- This example requires the full catalog. A focused library can have gaps between IDs.
	-- Stable row IDs preserve choices even if the display captions are edited.
	window:bindKey({id="gallery.preview",text="Preview",default="B"})
	local motionFamilies = {}
	local function split(f,title,group,build)
		-- Reuse the real controls on each motion page. Decorative rows have no activation effect.
		if f ~= "Divider" then
			table.insert(motionFamilies, {key = f, title = title, create = build})
		end
		local p=page(title,group)
		local count=#UI.types[f]
		for side=1,2 do
			local start=1+(side-1)*count/2
			local last=start+count/2-1
			local c=card(p,string.format("Types %02d – %02d",start,last),side==2 and "Right" or "Left")
			for i=start,last do
				build(c,{text=caption(f,i),type=i,id="gallery."..f.."."..i},i)
			end
		end
	end
	split("Checkbox","Checkboxes","Controls",function(c,o,i) o.state=true c:createCheckbox(o) end)
	split("Switch","Switches","Controls",function(c,o,i) o.state=i%2==1 c:createSwitch(o) end)
	split("Slider","Sliders","Controls",function(c,o,i) o.default=20+(i*7)%70 o.suffix="%" c:createSlider(o) end)
	split("RangeSlider","Ranges","Controls",function(c,o,i) o.default={i*2,70+i} c:createRangeSlider(o) end)
	split("Keybind","Keybinds","Controls",function(c,o)
		-- Recycled motion pages only rebuild the row. The shortcut stays registered.
		o.binding=window.Flags[o.id]
		c:createKeybind(o)
	end)
	local panels=page("Panel tabs","Explore")
	for id=31,34 do
		local panel=panels:createSection({text=UI.types.Section[id],type=id,position=id%2==0 and "Right" or "Left",tabs={"Color","Motion"}})
		panel:tab("Color"):createPicker({text="Accent",id="gallery.strip.color."..id,popupType=id%2==1 and 12 or 13,motion=true})
		panel:tab("Motion"):createSlider({text="Speed",id="gallery.strip.speed."..id,default=40})
	end
	split("Dropdown","Dropdowns","Controls",function(c,o,i)
		o.list=choices
		o.search=i%2==0
		o.multi=i==2 or i==5 or i==8
		o.default=o.multi and {"Studio","Twilight"} or "Studio"
		c:createDropdown(o)
	end)
	split("ColorPicker","Color pickers","Controls",function(c,o,i)
		o.default=Color3.fromHex(palette[(i-1)%#palette+1])
		c:createPicker(o)
	end)
	local popups=page("Picker popups","Controls")
	local left=card(popups,"Popup menus")
	local right=card(popups,"More menus","Right")
	for id,name in ipairs(UI.pickerPopupTypes) do
		local group=id<=6 and left or right
		group:createPicker({text=string.format("%02d   %s",id,name),id="gallery.popup."..id,
			popupType=id,motion=id>=12,type=1,default=Color3.fromHex("8BADFF")})
	end
	right:createParagraph({text="Every swatch here opens a different menu. Apply saves the color. Click outside to discard the draft."})
	split("Button","Buttons","Controls",function(c,o)
		o.callback=function() notice(o.text) end
		c:createButton(o)
	end)
	split("Input","Inputs","Controls",function(c,o) o.placeholder="Type here" c:createInput(o) end)
	split("Progress","Progress","Details",function(c,o,i)
		c:createLabel({text=o.text})
		o.default=20+(5*i)%75
		local progress=c:createProgress(o)
		c:createSlider({text="Value",id=o.id..".edit",type=1,animation=o.animation,default=o.default,callback=function(value) progress:set(value) end})
	end)
	split("Divider","Dividers","Details",function(c,o) c:createLabel({text=o.text}) c:createDivider(o) end)
	local headers=page("Sections","Details")
	for i=1,#UI.types.Section do
		local c=card(headers,i==6 and UI.types.Section[i] or caption("Section",i),i>#UI.types.Section/2 and "Right" or "Left",i)
		c:createSwitch({text="Enabled",type=1,state=i%2==0})
	end
	local effects=page("Animations","Details")
	for i=0,6 do
		local c=card(effects,string.format("%02d    %s",i,UI.animations[i]),i>3 and "Right" or "Left",3)
		local check=c:createCheckbox({text="Motion test",type=1,animation=i,state=true})
		local level=c:createProgress({text="Level",type=1,animation=i,default=75})
		c:createButton({text="Replay",type=9,animation=i,callback=function()
			check:set(false,true) check:set(true)
			level:set(10,true) level:set(75)
		end})
	end
	-- Build the larger comparisons on the first visit to their page.
	local function addComparison(family,title,make)
		table.insert(motionFamilies,{key=family,title=title,create=make})
		tab:createSubTab({text=title,group="Interactive designs",build=function(target)
			for i,design in ipairs(UI.types[family]) do
				local group=target:createSection({text=i.."   "..design,position=i<=math.ceil(#UI.types[family]/2) and "Left" or "Right"})
				make(group,{id="gallery."..family.."."..i,text=title,type=i})
			end
		end})
	end
	addComparison("Segments","Segment selectors",function(card,spec)
		spec.items={"Near","Mid","Far"}
		return card:createSegments(spec)
	end)
	addComparison("IconStrip","Icon strips",function(card,spec)
		spec.items={"grid","eye","sun","camera"}
		return card:createIconStrip(spec)
	end)
	addComparison("Curve","Curve editors",function(card,spec)
		return card:createCurve(spec)
	end)
	addComparison("ItemGrid","Item grids",function(card,spec)
		spec.items={{id="Mint",group="Cool",color=Color3.fromHex("69D8B8")},{id="Ice",group="Cool",color=Color3.fromHex("80AFFF")},{id="Rose",group="Warm",color=Color3.fromHex("F18FA3")},{id="Honey",group="Warm",color=Color3.fromHex("F6C887")},"Slate","Pearl","Ocean"}
		return card:createItemGrid(spec)
	end)
	addComparison("BarChart","Bar charts",function(card,spec)
		spec.items={{id="A",value=31},{id="B",value=62},{id="C",value=40},{id="D",value=85}}
		return card:createBarChart(spec)
	end)
	addComparison("BindTable","Shortcut tables",function(card,spec)
		return card:createBindTable(spec)
	end)

	-- Each animation page is built on first visit. Per-page IDs keep profile edits independent.
	for number = 0, 6 do
		local name = number .. "   " .. UI.animations[number]
		tab:createSubTab({text = name, group = "Test motion", recycleMotion = true, build = function(target)
			for ordinal, family in ipairs(motionFamilies) do
				local side = ordinal % 2 == 1 and "Left" or "Right"
				local prefix = "motion." .. number .. "." .. family.key .. "."
				local group = target:createSection({id = prefix .. "card", text = family.title, position = side})
				for id in ipairs(UI.types[family.key]) do
					local options = {text = caption(family.key, id), id = prefix .. id, type = id, animation = number}
					family.create(group, options, id)
				end
				-- Sliders track direct drags immediately. Replay uses their animated setters.
				local key = family.key
				if key == "Checkbox" or key == "Switch" or key == "Slider" or key == "RangeSlider" or key == "Progress" or table.find({"Segments","IconStrip","ItemGrid","Curve","BarChart"},key) then
					group:createButton({text = "Replay all", id = prefix .. "replay", animation = 0, callback = function()
						for id in ipairs(UI.types[key]) do
							local row = window.Flags[prefix .. id]
							if key == "Checkbox" then
								row:set(false, true)
								row:set(true)
							elseif key == "Switch" then
								row:set(not row.value)
							elseif key == "RangeSlider" then
								row:set(row.value[1] < 25 and {30, 70} or {5, 95})
							elseif key=="Curve" then
								row:set(row.value[1] > .5 and {.1,.18,.24,.47,.67,1} or {1,.7,.48,.15,.02,.08})
							elseif key=="Segments" or key=="IconStrip" or key=="ItemGrid" then
								row:set(row.items[1].id == row.value and row.items[2].id or row.items[1].id)
							elseif key=="BarChart" then
								row:setValues(row.items[1].value > 50 and {31,62,40,85} or {83,28,65,32})
							elseif key == "Progress" then
								local slider = window.Flags[prefix .. id .. ".edit"]
								slider:set(slider.value > 50 and 15 or 85)
							else
								row:set(row.value > 50 and 15 or 85)
							end
						end
					end})
				end
			end
		end})
	end

	-- Profile actions need every editable row to exist before the first restore.
	local manager=window:createProfiles()
	window:mount()
	if previous then
		local key="__preview"
		local old=manager.profiles[key]
		manager.profiles[key]=previous
		manager:load(key)
		manager.profiles[key],manager.active=old,nil
	end
	return window
end
show("Sidebar")
