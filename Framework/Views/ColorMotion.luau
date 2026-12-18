-- One popup per editor. Its temporary controls never enter a profile.
local Motion=require(script.Parent.Parent.Modules.ColorMotion)
local View={}
function View.open(window,control,anchor,depth,Section,Popup)
	local ui=window.UI
	local panel=Popup.open(window,anchor,266,302,depth,"Section",nil,control.animation)
	local group=setmetatable({window=window,root=panel,width=242,rows={},depth=depth+1,
		id="ColorMotion/"..tostring(depth)},Section)
	local top=42
	local function add(method,options,unplaced)
		options.save=false
		options.renderer=false
		local row=method(group,options)
		window.Flags[row.id]=nil
		if not unplaced then top=group:placePopupRow(row,top) end
		return row
	end
	local function button(parent,name,text,x,y,width)
		local target=ui:box(parent,name,x,y,width,25,"Control",6,"TextButton")
		ui:text(target,"Caption",text,0,0,width,25,"SecondaryTextColor",true,12,nil,"Buttons",true)
		ui:hover(target,target)
		return target
	end
	ui:caption(panel,"Title","Color animation",12,10,166,21,"PrimaryTextColor",false,nil,"Section titles")
	local reset=button(panel,"Reset","Reset",192,8,62)
	local state=control:getMotion()
	local enabled=add(group.createCheckbox,{text="Enabled",state=state.enabled,callback=function(v)
		control:setMotion({enabled=v})
	end})
	local mode=add(group.createDropdown,{text="Mode",list=Motion.modes,default=state.mode,callback=function(v)
		control:setMotion({mode=v})
	end})
	local speed=add(group.createSlider,{text="Speed",min=.1,max=3,step=.1,default=state.speed,suffix="x",callback=function(v)
		control:setMotion({speed=v})
	end})
	local ribbon=ui:box(panel,"Gradient",12,top+1,242,14,"Handle",6)
	ribbon.BackgroundTransparency=0
	local gradient=ui:make("UIGradient",ribbon)
	top+=25
	ui:caption(panel,"Heading","Keyframes",12,top,151,25,"PrimaryTextColor")
	local minus=button(panel,"Remove","−",191,top,29)
	local plus=button(panel,"Add","+",225,top,29)
	top+=32
	local strip=ui:box(panel,"Keyframes",12,top,242,28)
	local selected=1
	local redraw
	local key=add(group.createPicker,{text="Edit keyframe",id=group.id.."/Color",default=state.keyframes[1].color,
		callback=function(value,handle)
			control:setKeyframe(selected,value,handle:getTransparency())
			redraw()
		end},true)
	key.root.Visible=false
	redraw=function()
		strip:ClearAllChildren()
		local config=control:getMotion()
		local frames=config.keyframes
		local colors,alpha={},{}
		local width=(242-5*(#frames-1))/#frames
		plus.Interactable=#frames<8
		minus.Interactable=#frames>2
		plus.Caption.TextTransparency=plus.Interactable and 0 or .65
		minus.Caption.TextTransparency=minus.Interactable and 0 or .65
		for i,frame in ipairs(frames) do
			local t=(i-1)/(#frames-1)
			colors[i]=ColorSequenceKeypoint.new(t,frame.color)
			alpha[i]=NumberSequenceKeypoint.new(t,frame.transparency)
			local chip=ui:box(strip,"Key"..i,(i-1)*(width+5),0,width,26,nil,5,"TextButton")
			chip.BackgroundColor3=frame.color
			chip.BackgroundTransparency=frame.transparency
			ui:outline(chip,i==selected and "PrimaryColor" or "Line")
			chip.Activated:Connect(function()
				selected=i
				key:set(frame.color,frame.transparency,true)
				key:open(chip)
			end)
		end
		gradient.Color=ColorSequence.new(colors)
		gradient.Transparency=NumberSequence.new(alpha)
	end
	plus.Activated:Connect(function()
		local frames=control:getMotion().keyframes
		if #frames==8 then return end
		selected=math.min(selected,#frames-1)+1
		local a,b=frames[selected-1],frames[selected]
		table.insert(frames,selected,{color=a.color:Lerp(b.color,.5),transparency=(a.transparency+b.transparency)/2})
		control:setMotion({keyframes=frames})
		redraw()
	end)
	minus.Activated:Connect(function()
		local frames=control:getMotion().keyframes
		if #frames<=2 then return end
		table.remove(frames,selected)
		selected=math.min(selected,#frames)
		control:setMotion({keyframes=frames})
		redraw()
	end)
	reset.Activated:Connect(function()
		control:resetMotion()
		local defaults=control:getMotion()
		enabled:set(defaults.enabled,true)
		mode:set(defaults.mode,true)
		speed:set(defaults.speed,true)
		selected=1
		redraw()
	end)
	redraw()
	ui:caption(panel,"Hint","Select a swatch to edit its color.",12,top+32,242,20,"Muted")
	Popup.place(window,panel,anchor,266,top+62)
	return panel
end
return View
