-- UI units, before UIScale. One set of limits is shared by the live editor,
-- programmatic overrides and the untrusted profile reader.
local Spacing={}
local Variants=require(script.Parent.Variants)
local fields={
	{"PagePadding","Page margins",4,30,11},
	{"SectionGap","Card gap",0,36,12},
	{"SectionPadding","Card padding",6,20,12},
	{"ComponentSpacing","Row gap",0,20,0},
	{"RowPadding","Row padding",2,12,6},
	{"RowHeight","Minimum row height",24,64,40},
}
local limits={}
for i,field in ipairs(fields) do
	field.section=i>2
	limits[field[1]]=field
end
function Spacing.read(raw,section,strict)
	local output={}
	if type(raw)~="table" then
		assert(not strict or raw==nil,"Expected a spacing table")
		return output
	end
	for k,v in pairs(raw) do
		local field=limits[k]
		if field and (not section or field.section) and type(v)=="number" and v%1==0 and v>=field[3] and v<=field[4] then
			output[k]=v
		elseif strict then
			error("Invalid spacing setting "..tostring(k).." (check scope and pixel range)",2)
		end
	end
	return output
end
function Spacing.sections(raw,strict)
	local result={}
	if type(raw)=="table" then
		for id,s in pairs(raw) do
			if type(id)=="string" and #id<=512 then
				local clean=Spacing.read(s,true,strict)
				if next(clean) then result[id]=clean end
			elseif strict then error("Invalid section ID") end
		end
	end
	return result
end
function Spacing.update(w,values,id)
	local patch=Spacing.read(values,id~=nil,true)
	if id~=nil then assert(type(id)=="string" and #id>0 and #id<=512,"Provide a stable section ID") end
	local target=if id then w.sectionSpacing[id] or {} else w.spacing
	if values==nil then target={} else for k,v in pairs(patch) do target[k]=v end end
	if id then w.sectionSpacing[id]=next(target) and target or nil else w.spacing=target end
	w:setAppearanceOptions({})
end
function Spacing.sync(w)
	if not w.spacingSliders then return end
	for _,field in ipairs(fields) do
		local k=field[1]
		local value=w.design[k] or (k=="PagePadding" and w.layoutPolicy.margin) or (k=="SectionGap" and w.layoutPolicy.gap) or field[5]
		local slider=w.spacingSliders[k]
		if slider and slider.value~=value then slider:set(math.clamp(value,field[3],field[4]),true) end
	end
end
-- Padding belongs to a stable control ID. Keep the four requested values
-- intact when a narrow column temporarily has less horizontal space.
local edges={"left","right","top","bottom"}
local zero=table.freeze({left=0,right=0,top=0,bottom=0})
function Spacing.padding(raw,strict)
	if type(raw)~="table" then
		assert(not strict or raw==nil,"Expected a padding table")
		return {}
	end
	local clean={}
	for key,v in pairs(raw) do
		if zero[key] and type(v)=="number" and v%1==0 and v>=0 and v<=32 then clean[key]=v
		elseif strict then error("Expected left, right, top or bottom padding from 0 to 32 px",2) end
	end
	return clean
end

function Spacing.controls(raw,strict)
	local map={}
	if type(raw)=="table" then
		for id,value in pairs(raw) do
			if type(id)=="string" and #id>0 and #id<=512 then
				local clean=Spacing.padding(value,strict)
				if next(clean) then map[id]=clean end
			elseif strict then error("Expected a stable control ID") end
		end
	else assert(not strict or raw==nil,"Expected a controlPadding table") end
	return map
end

function Spacing.get(w,id)
	local control=w.Flags[id] or (w.previewFlags and w.previewFlags[id])
	local value=table.clone(zero)
	for key,n in pairs(control and control.defaultPadding or {}) do value[key]=n end
	for key,n in pairs(w.controlPadding[id] or {}) do value[key]=n end
	return value
end

function Spacing.edges(w,control,width,minimum)
	local p=w.controlPadding[control.id]
	local d=control.defaultPadding
	if not p and not d then return 0,0,0,0 end
	p,d=p or d,d or zero
	local left,right=p.left or d.left or 0,p.right or d.right or 0
	local room=math.max(0,math.floor(width-(minimum or 154)))
	if left+right>room then
		left=math.round(room*left/(left+right))
		right=room-left
	end
	return left,right,p.top or d.top or 0,p.bottom or d.bottom or 0
end

local function invalidate(w,id)
	local control=w.Flags[id]
	if not control or not control.owner then return end
	local owner=control.owner
	if owner.buttonGroup then owner=owner.buttonGroup.owner end
	owner.layoutHeight=nil
	return owner
end
function Spacing.restoreControls(w,saved)
	local previous=w.controlPadding
	w.controlPadding=Spacing.controls(saved or w.initialControlPadding)
	for id in pairs(previous) do invalidate(w,id) end
	for id in pairs(w.controlPadding) do invalidate(w,id) end
	if w.syncPadding then w.syncPadding() end
end
function Spacing.set(w,id,patch)
	assert(type(id)=="string" and #id>0 and #id<=512,"Provide a stable control ID")
	local clean=Spacing.padding(patch,true)
	local target=w.controlPadding[id] or {}
	if patch==nil then target=table.clone(w.initialControlPadding[id] or {})
	else for side,value in pairs(clean) do target[side]=value end end
	w.controlPadding[id]=next(target) and target or nil
	local owner=invalidate(w,id)
	if owner and w.mounted and not w.pageBuild then
		if owner.reflow then owner.reflow() else w:layout() end
	end
	if w.syncPadding then w.syncPadding() end
	if w.SaveManager then w.SaveManager:changed() end
end
function Spacing.setRow(control,patch)
	Spacing.set(control.owner.window,control.id,patch)
end

-- Reuse five results. A large gallery should never allocate a menu button
-- for every element just to edit one of them.
local function editor(w,page)
	local card=page:createSection({text="Individual padding",id="spacing.individual",position="Right"})
	local ui=w.UI
	local sliders,slots,results={},{},{}
	local selected,first="spacing.sample",1
	local search=card:createInput({text="Find element",placeholder="Name or ID",id="spacing.find",save=false,maxLength=512})
	local list=card:row({id="spacing.results",text="Matching elements",save=false},5*36,"Label")
	local function paint()
		for i,slot in ipairs(slots) do
			local entry=results[first+i-1]
			slot.id=entry and entry.id
			slot.button.Visible=entry~=nil
			if entry then
				slot.name.Text=entry.text
				slot.key.Text=entry.id
				slot.button.BackgroundTransparency=entry.id==selected and .06 or .74
			end
		end
	end
	local empty=ui:text(list.root,"Empty","No matches",6,0,ui:span(12),32,"Muted")
	local function find(query)
		local term=query:lower()
		table.clear(results)
		local function add(id, control)
			if control.owner and (control.retired or control.root and control.root.Parent) and control.owner~=card and control.text and type(id)=="string" then
				local context=control.owner.text or control.owner.buttonGroup and control.owner.buttonGroup.text or ""
				local label=control.text
				local title=label..(context~="" and " · "..context or "")
				if (title.." "..id.." "..tostring(control.style or control.kind or "")):lower():find(term,1,true) then
					table.insert(results,{id=id,text=title,exact=id:lower()==term})
				end
			end
		end
		for id,control in pairs(w.Flags) do add(id,control) end
		for id,control in pairs(w.previewFlags or {}) do add(id,control) end
		table.sort(results,function(a,b)
			if a.exact~=b.exact then return a.exact end
			if a.text==b.text then return a.id<b.id end
			return a.text<b.text
		end)
		first=1
		empty.Visible=#results==0
		paint()
	end
	for i=1,5 do
		local button=ui:box(list.root,"Match"..i,0,(i-1)*36,ui:span(),34,"Selected",5,"TextButton")
		local slot={button=button,name=ui:text(button,"Name","",8,0,ui:span(16),18,"PrimaryTextColor",false,13,nil,"Controls"),
			key=ui:text(button,"ID","",8,17,ui:span(16),16,"Muted",false,11,nil,"Values")}
		slot.name.TextTruncate,slot.key.TextTruncate=Enum.TextTruncate.AtEnd,Enum.TextTruncate.AtEnd
		slots[i]=slot
		button.Activated:Connect(function() if slot.id then w:selectPaddingControl(slot.id) end end)
	end
	search.input.Focused:Connect(function() find(search.value) end)
	search.input:GetPropertyChangedSignal("Text"):Connect(function() find(search.input.Text) end)
	card:createButtons({id="spacing.matches",buttons={
		{text="Previous",callback=function() first=math.max(1,first-5) paint() end},
		{text="Next",callback=function() if first+5<=#results then first+=5 paint() end end},
	}})
	local status=card:createLabel({text="Selected",id="spacing.selected"})
	for _,side in ipairs(edges) do
		local text=side:sub(1,1):upper()..side:sub(2)
		sliders[side]=card:createSlider({id="spacing.control."..side,text=text,min=0,max=32,default=0,step=1,
			type=Variants.primary(w,"Slider"),save=false,suffix=" px",callback=function(v) Spacing.set(w,selected,{[side]=v}) end})
	end
	card:createButton({text="Reset this element",id="spacing.control.reset",callback=function() Spacing.set(w,selected,nil) end})
	card:createParagraph({text="Search by name or ID. Open a deferred page first to list its controls. The preview starts on Intensity."})
	function w.syncPadding()
		local pad=Spacing.get(w,selected)
		for side,slider in pairs(sliders) do if slider.value~=pad[side] then slider:set(pad[side],true) end end
	end
	function w:selectPaddingControl(id)
		local control=assert(self.Flags[id] or (self.previewFlags and self.previewFlags[id]),"Open the control's page first")
		assert(control.owner and control.owner~=card,"Select an element outside this editor")
		selected=id
		status:set("Editing "..id)
		paint()
		w.syncPadding()
	end
	find("")
	w:selectPaddingControl(selected)
end

function Spacing.page(w,tab,options)
	assert(not w.hasSpacingPage,"One spacing page per window")
	w.hasSpacingPage,w.allowAppearance=true,true
	options=options or {}
	return tab:createSubTab({text=options.text or "Spacing",group=options.group,build=function(page)
		local controls=page:createSection({text="Window spacing",id="spacing.editor",spacing={SectionPadding=12,ComponentSpacing=0,RowPadding=6,RowHeight=40}})
		w.spacingSliders={}
		for _,field in ipairs(fields) do
			local k=field[1]
			w.spacingSliders[k]=controls:createSlider({type=Variants.primary(w,"Slider"),id="spacing."..k,text=field[2],min=field[3],max=field[4],step=1,
				default=field[5],save=false,suffix=" px",callback=function(n) w:setSpacing({[k]=n}) end})
		end
		controls:createButton({id="spacing.reset",text="Use preset spacing",callback=function() w:setSpacing(nil) end})
		local sample=page:createSection({text="Live preview",id="spacing.preview",position="Right"})
		sample:createSwitch({text="Enabled",id="spacing.toggle",state=true,save=false})
		sample:createSlider({type=Variants.primary(w,"Slider"),text="Intensity",id="spacing.sample",default=55,save=false})
		sample:createDropdown({text="Quality",id="spacing.quality",list={"Low","Medium","High"},save=false})
		editor(w,page)
		local note=page:createSection({text="Overrides",id="spacing.help"})
		note:createParagraph({text="Adjust window spacing in pixels. Changes apply to all pages. A section can override the row settings and card padding. Save a configuration to keep your changes."})
		note:createButton({text="Compact preview only",id="spacing.compact",callback=function()
			w:setSpacing({SectionPadding=8,ComponentSpacing=0,RowHeight=28,RowPadding=2},"spacing.preview")
		end})
		note:createButton({text="Inherit window spacing",id="spacing.inherit",callback=function() w:setSpacing(nil,"spacing.preview") end})
		Spacing.sync(w)
	end})
end
return table.freeze(Spacing)
