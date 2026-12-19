local Effects = require(script.Parent.Parent.Modules.Effects)
-- Shape variants share the original toggle controller and hit targets.
local Marks = {}
local offset = UDim2.fromOffset
local function shape(ui, parent, name, x, y, w, h, key, radius, angle)
	local o = ui:box(parent,name,x,y,w,h,key,radius,nil,name=="Well" and "checkboxes" or false)
	if radius then o.UICorner.CornerRadius = UDim.new(0,radius) end
	o.AnchorPoint = Vector2.new(0.5,0.5)
	o.Rotation = angle or 0
	return o
end

function Marks.checkbox(window, button, control, theme, n)
	local ui,d = window.UI,window.design
	local radius = d.CheckboxRadius or 4
	local round = n==3 or n==4 or n==10
	local edge = if round then 8 elseif n==6 or n==12 then 1 else radius
	local well = shape(ui,button,"Well",d.CheckboxSize and d.CheckboxSize/2 or 8,11,16,16,"Control",edge)
	if d.CheckboxSize then ui:make("UIScale",well,{Scale=d.CheckboxSize/16}) end
	if n==6 then well.Rotation=45 well.Size=offset(12,12) end
	local hollow = n==2 or n==4 or n==5 or n==6 or n==10 or n==11
	local size = if n==6 then 10 else 14
	local fill = shape(ui,well,"Check",n==6 and 6 or 8,n==6 and 6 or 8,size,size,"PrimaryColor",edge)
	local mark = shape(ui,fill,"Tick",size/2,size/2,size,size)
	local feedback = Effects.attach(ui,mark,control.animation,control.animation==1 and 0.55 or nil)
	local ink = hollow and "PrimaryColor" or "Window"
	local function stroke(x,y,w,angle,h)
		local item = shape(ui,mark,"Stroke",x,y,w,h or 2,ink,n==12 and 0 or 1,angle)
		theme:bind(item,{BackgroundColor3=ink})
	end
	if n <= 3 then
		stroke(5,8,4.3,45)
		stroke(8.4,7,7,-46)
	elseif n<=6 or n==10 then
		local p = size/2
		local side = n==6 and 6 or n==10 and 5 or 8
		shape(ui,mark,"Core",p,p,side,side,ink,round and 8 or 1)
		if n==10 then ui:outline(shape(ui,mark,"Ring",7,7,10,10,nil,8),ink) end
	elseif n==7 or n==8 then
		stroke(7,7,10,n==7 and 45 or 0)
		stroke(7,7,10,n==7 and -45 or 90)
	elseif n==9 then stroke(7,7,9,0)
	elseif n==11 then
		stroke(4,7,10,90)
		stroke(8,5,7,0,5)
	else
		for _,p in ipairs({{3,7},{5,9},{7,7},{9,5},{11,3}}) do stroke(p[1],p[2],2,0) end
	end
	if control.type==23 then
		well.UICorner.CornerRadius=UDim.new()
		fill.UICorner.CornerRadius=UDim.new()
		ui:gradient(fill,Color3.new(1,1,1),Color3.new(.55,.55,.6),90)
	end
	local function paint(on,duration)
		theme:bind(fill,{BackgroundColor3=on and not hollow and "PrimaryColor" or "Control",
			BackgroundTransparency=on and not hollow and "AccentTransparency" or "ControlTransparency"},duration)
		mark.Visible=on and control.type~=23
		feedback(duration==0 or not on or control.value==on)
	end
	return paint,well,hollow
end

function Marks.switch(window,row,n)
	local ui = window.UI
	local h = ({20,6,16,18,20,20,12,20,18,6})[n]
	local radius = (n==3 or n==8) and 3 or 12
	local track = ui:box(row,"Background",ui:span(34),11-h/2,34,h,nil,radius)
	track.UICorner.CornerRadius=UDim.new(0,radius)
	local size = ({16,14,12,12,16,14,18,14,14,12})[n]
	local knob = shape(ui,track,"Circle",10,h/2,size,n==8 and 16 or size,"Handle",radius)
	if n==5 then
		ui:outline(shape(ui,knob,"Ring",8,9,8,8,nil,8),"Window")
		shape(ui,knob,"Stem",8,5,2,5,"Window",1)
	elseif n==6 then
		shape(ui,track,"On",9,10,2,7,"Window",1).ZIndex=1
		ui:outline(shape(ui,track,"Off",25,10,6,6,nil,6),"Muted")
		knob.ZIndex=2
	elseif n==8 then
		for i=-1,1 do shape(ui,knob,"Grip",7+3*i,8,1,8,"Window",0) end
	elseif n==9 then
		ui:outline(shape(ui,knob,"Ring",7,7,8,8,nil,7),"Window").Thickness=2
	elseif n==10 then
		knob.Rotation=45
		knob.UICorner.CornerRadius=UDim.new(0,2)
		ui:outline(knob,"PrimaryColor")
	end
	if n==2 or n==7 then ui.surfaces:attach(knob,"switches",3) end
	return track,knob
end
return Marks
