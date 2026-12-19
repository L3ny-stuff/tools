local View={}
local icon=require(script.Parent.Parent.Modules.Icons)
function View.field(ui,parent,name,x,y,width,height,variant)
	local h=height or 20
	local box=ui:box(parent,name,x,y,width,h,"Control",0,"TextButton","dropdowns")
	ui:outline(box,"Line")
	ui:gradient(box,Color3.new(1,1,1),Color3.new(.67,.67,.67),90)
	if variant then require(script.Parent.Finishes).apply(ui,box,"Dropdown",variant) end
	local label=ui:caption(box,"Selection","",6,0,ui:span(26),h,nil,false,box,"Values")
	local arrow=icon(ui,box,"arrow","SecondaryTextColor")
	arrow.Position=UDim2.new(1,-12,.5,0)
	ui:hover(box,box)
	return box,label,arrow
end

function View.option(theme,entry,on,duration)
	local label=entry.text
	entry.normal=entry.normal or label.FontFace
	entry.bold=entry.bold or Font.new(entry.normal.Family,Enum.FontWeight.Bold,entry.normal.Style)
	label.FontFace=on and entry.bold or entry.normal
	theme:bind(label,{TextColor3=on and "PrimaryColor" or entry.hover and "PrimaryTextColor" or "Muted"},duration)
end

function View.menu(w,box,arrow,depth,values,selected,choose,names,stay,animation,theme,maxRows,rail)
	local Popup=require(script.Parent.Parent.Components.Popup)
	local ui=w.UI
	theme=theme or w.Theme
	local width=math.max(1,math.round(box.AbsoluteSize.X/w.scale.Scale))
	local rows=maxRows or 6
	local height=math.clamp(#values,1,rows)*20+4
	local panel=Popup.open(w,box,width,height,depth,"Control","List",0)
	panel:SetAttribute("Animation",animation or 0)
	local layer=panel.Parent
	ui:gradient(panel,Color3.new(1,1,1),Color3.new(.72,.72,.72),90)
	local list=ui:box(panel,"List",0,2,width,height-4,nil,nil,"ScrollingFrame")
	list.ClipsDescendants=true
	list.CanvasSize=UDim2.fromOffset(0,#values*20)
	list.ScrollBarThickness=#values>rows and 2 or 0
	theme:bind(list,{ScrollBarImageColor3="Muted"})
	local entries={}
	local function paint()
		local value=type(selected)=="function" and selected() or selected
		for i,key in ipairs(values) do
			local on=value==key or (type(value)=="table" and table.find(value,key)~=nil)
			local entry=entries[i]
			if entry and entry.active~=on then
				View.option(theme,entry,on,entry.active==nil and 0 or .1)
				entry.active=on
				if entry.rail then entry.rail.Visible=on end
			end
		end
	end
	for i,key in ipairs(values) do
		local button=ui:box(list,key,0,(i-1)*20,width,20,nil,nil,"TextButton")
		local entry={text=ui:caption(button,"TextLabel",names and names[key] or key,7,0,width-14,20,nil,false,button,"Menu items")}
		if rail then entry.rail=ui:box(button,"Selection",1,3,2,14,"PrimaryColor") end
		entries[i]=entry
		local function hover(on)
			entry.hover=on
			View.option(theme,entry,entry.active,.08)
		end
		button.MouseEnter:Connect(function() hover(true) end)
		button.MouseLeave:Connect(function() hover(false) end)
		button.Activated:Connect(function()
			if w.overlays[depth]~=layer then return end
			choose(key)
			if not stay and w.overlays[depth]==layer then Popup.close(w,depth) end
		end)
	end
	paint()
	local seconds=animation==0 and 0 or .14
	ui.Motion:play(arrow,seconds,{Rotation=180})
	w.menuArrows=w.menuArrows or {}
	w.menuArrows[depth]={icon=arrow,seconds=seconds}
	if ui.Motion:duration(seconds)>0 then
		panel:SetAttribute("Fold",true)
		panel.ClipsDescendants=true
		panel.Size=UDim2.fromOffset(width,0)
		ui.Motion:play(panel,seconds,{Size=UDim2.fromOffset(width,height)},Enum.EasingStyle.Quart)
	end
	return panel,paint
end

return View
