-- JSON contains data only. Application code recreates callbacks and registers
-- named layout hooks before constructing the window.
local Http = game:GetService("HttpService")
local Effects = require(script.Parent.Effects)
local Variants = require(script.Parent.Variants)
local Validate = require(script.Parent.Validate)
local Profile = {}

function Profile.read(options)
	if options.designProfile==nil then return options,{} end
	Validate.text(options.designProfile,"designProfile")
	local data=Http:JSONDecode(options.designProfile)
	if type(data)=="table" and data.format=="Leny/1" then data=data.design end
	Validate.expect(type(data)=="table" and data.format=="LenyDesign/1","designProfile","missing LenyDesign/1 data")
	Validate.expect(type(data.elements)=="table","designProfile","expected elements")
	local result=table.clone(options)
	for _,key in ipairs({"types","animation","layout","design","styleMode","spacing","sectionSpacing","controlPadding","appearanceOptions","surfaceEffects","header","pickerOrder","pickerPopupType","titleEffect","watermarkStyle","watermarkFields"}) do
		if result[key]==nil then result[key]=data[key] end
	end
	if data.needsHooks then
		Validate.expect(options.layout~=nil,"designProfile.layout","supply your inline layout hooks or use a registered name")
	end
	for id,entry in pairs(data.elements) do
		Validate.expect(type(id)=="string" and type(entry)=="table","designProfile.elements","invalid entry")
		Variants.check(entry.family,entry.type)
		if entry.family=="ColorPicker" then require(script.Parent.PickerLayout).popup.read(entry.popupType,true) end
		Effects.check(entry.animation)
	end
	return result,data.elements
end

-- Start with imported entries so controls on unopened pages survive another export.
-- The value profile is separate and can be loaded without reconstructing this geometry.
function Profile.snapshot(w)
	local design = table.clone(w.originalDesign or w.design)
	design.NavigationStyle=nil
	local data={format="LenyDesign/1",types=w.types,animation=w.animation,design=design,
		surfaceEffects=require(script.Parent.SurfaceEffects).snapshot(w),
		pickerPopupType=w.pickerPopupType,
		titleEffect=w.titleEffect,watermarkStyle=w.watermarkStyle,watermarkFields=table.clone(w.watermarkFields),
		pickerOrder=w.savePicker and table.clone(w.pickerOrder) or nil,
		header=w.saveHeader and require(script.Parent.Header).read(w.header) or nil,
		spacing=next(w.spacing) and table.clone(w.spacing) or nil,
		controlPadding=next(w.controlPadding) and require(script.Parent.Spacing).controls(w.controlPadding) or nil,
		sectionSpacing=next(w.sectionSpacing) and require(script.Parent.Spacing).sections(w.sectionSpacing) or nil,
		appearanceOptions=w.allowAppearance and {density=w.density,corners=w.corners,motionSpeed=w.motionSpeed,feedback=w.feedback,popupMotion=w.popupMotion,keepFont=w.keepFont,plainSections=w.plainSections,presetScope=w.presetScope,presetButtons=w.presetButtons,headingPlacement=w.headingPlacement} or nil,
		styleMode=w.styleMode~="Classic" and w.styleMode or nil,layout=w.design.NavigationStyle,elements=table.clone(w.designElements)}
	if w.inlineLayout then
		data.layout={}
		for key,value in pairs(w.layoutPolicy) do
			if type(value)=="function" then data.needsHooks=true else data.layout[key]=value end
		end
	end
	local function keep(id,family,n,animation)
		if n or animation~=nil then
			data.elements[id]={family=family,type=n,animation=animation}
		else data.elements[id]=nil end
	end
	local function recordControl(id, control)
		local family = control.kind=="Toggle" and control.style or control.kind=="Action" and "Button" or control.kind
		if Variants.catalog[family] then keep(id,family,control.type,control.animation) end
		if family=="ColorPicker" and control.popupType then
			local record=data.elements[id] or {family=family}
			record.popupType=control.popupType
			data.elements[id]=record
		end
	end
	for _, page in ipairs(w.previewPages or {}) do
		for _, column in ipairs(page.previewIndex or {}) do
			for _, section in ipairs(column) do
				keep("section/"..section.id, "Section", section.type, section.animation)
				for _, row in ipairs(section.rows) do recordControl(row.id, row) end
			end
		end
	end
	for id, control in pairs(w.Flags) do recordControl(id, control) end
	for section in pairs(w.designSections) do
		if section.id and section.root.Parent then keep("section/"..section.id,"Section",section.type,section.animation) end
	end
	return data
end
function Profile.export(w)
	return Http:JSONEncode(Profile.snapshot(w))
end
return table.freeze(Profile)
