-- A permutation keeps every control reachable. Individual pickers may
-- specify their own order. Otherwise the active window arrangement is used.
local Picker={popup=require(script.Parent.Parent.Views.PickerPopup)}
local names={"Standard","Code first","Actions first","Preview first","Compact tools"}
local recipes={
	{"Editor","Transparency","Code","Preview","Actions"},
	{"Code","Editor","Transparency","Preview","Actions"},
	{"Actions","Preview","Editor","Transparency","Code"},
	{"Preview","Editor","Code","Transparency","Actions"},
	{"Code","Transparency","Editor","Actions","Preview"},
}
Picker.names=table.freeze(names)
function Picker.read(v,strict)
	if type(v)=="string" then v=recipes[table.find(names,v)] end
	if type(v)=="number" then v=recipes[v] end
	if type(v)=="table" and #v==5 then
		local result={}
		for _,name in ipairs(recipes[1]) do
			local index=table.find(v,name)
			if index then result[index]=name else break end
		end
		if #result==5 and result[1] and result[2] and result[3] and result[4] then return result end
	end
	assert(not strict,"Expected a picker preset or all five blocks once")
end
function Picker.sync(w)
	local order=w.pickerOrder
	if w.pickerDescription then
		local label="Custom"
		for i,recipe in ipairs(recipes) do
			if table.concat(recipe," / ")==table.concat(order," / ") then label=names[i] end
		end
		w.pickerDescription:set(table.concat(order,"  ›  "))
		w.pickerSelect:set(label,true)
	end
end
function Picker.set(w,value)
	local order=Picker.read(value,true)
	w.pickerOrder,w.savePicker=order,true
	Picker.sync(w)
	if w.SaveManager then w.SaveManager:changed() end
end
-- Place all five blocks in their chosen order. Split layouts pin the editor
-- to a separate column. The other four blocks follow the user's order there.
function Picker.place(panel,order,height,old,groups,plan)
	local x,y=plan.x,plan.y
	local spans={Editor=height+32,Transparency=20,Code=29,Preview=29,Actions=29}
	local editorY=plan.editorY or 38
	for _,part in ipairs(order) do
		if part=="Editor" then
			if not plan.split then editorY=y y+=spans.Editor end
			local move=UDim2.fromOffset(plan.editorX-12,editorY-38)
			if plan.editorX~=12 or editorY~=38 then
				for _,obj in ipairs(panel:GetChildren()) do
					if not old[obj] and obj:IsA("GuiObject") then obj.Position+=move end
				end
			end
		elseif part=="Transparency" and plan.vertical then
			local bar=groups.Transparency[1]
			bar.Position=UDim2.fromOffset(243,44)
			bar.Size=UDim2.fromOffset(14,plan.height-87)
		else
			for _,obj in ipairs(groups[part]) do obj.Position=UDim2.fromOffset(x-12+obj.Position.X.Offset,y) end
			y+=spans[part]
		end
	end
	return editorY
end
function Picker.setPopup(w,id,restore)
	local nextId=Picker.popup.read(id,true) or w.defaultPickerPopup
	if w.pickerPopupType==nextId then return end
	w.pickerPopupType=nextId
	if w.popupTypePicker then w.popupTypePicker:set(Picker.popup.names[nextId],true) end
	if not restore and w.SaveManager then w.SaveManager:changed() end
end
function Picker.editor(w,tab)
	tab:createSubTab({text="Color picker",group="Appearance",build=function(page)
		local choose=page:createSection({text="Popup menu",id="picker.popup"})
		local available=Picker.popup.names
		if available[1] and available[2] then
			w.popupTypePicker=choose:createDropdown({text="Popup design",id="picker.popupType",list=available,
				default=available[w.pickerPopupType],save=false,callback=function(name)
					Picker.setPopup(w,table.find(available,name))
				end})
		end
		choose:createPicker({text="Try popup",id="picker.preview",motion=true,default=Color3.fromHex("89A8FA"),save=false})
		choose:createParagraph({text="Choose a menu, then open a swatch. Split menus keep the editor in its own column."})
		local order=page:createSection({text="Block order",id="picker.layout"})
		local list=table.clone(names)
		table.insert(list,"Custom")
		w.pickerSelect=order:createDropdown({id="picker.recipe",text="Arrangement",list=list,save=false,callback=function(v)
			if v~="Custom" then Picker.set(w,v) else Picker.sync(w) end
		end})
		local part=order:createDropdown({id="picker.part",text="Move block",list=recipes[1],default="Editor",save=false})
		local function move(delta)
			local data=table.clone(w.pickerOrder)
			local i=table.find(data,part.value)
			local j=math.clamp(i+delta,1,#data)
			data[i],data[j]=data[j],data[i]
			Picker.set(w,data)
		end
		order:createButtons({id="picker.move",buttons={
			{text="Move up",id="picker.up",callback=function() move(-1) end},
			{text="Move down",id="picker.down",callback=function() move(1) end},
		}})
		w.pickerDescription=order:createParagraph({text="Editor"})
		order:createButton({text="Reset order",id="picker.reset",callback=function() Picker.set(w,"Standard") end})
		Picker.sync(w)
		local preview=page:createSection({text="Test an editor",position="Right",id="picker.samples"})
		local catalog=require(script.Parent.Variants).catalog.ColorPicker
		local ids={}
		for id in pairs(catalog) do table.insert(ids,id) end
		table.sort(ids)
		for _,id in ipairs(ids) do
			preview:createPicker({text=id.."   "..catalog[id],id="picker.test."..id,type=id,default=Color3.fromHSV((id/12)%1,.55,.96),save=false})
		end
		if #ids==0 then preview:createPicker({text="Color",save=false}) end
	end})
end
return Picker
