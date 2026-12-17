local Effects = require(script.Parent.Parent.Modules.Effects)
-- Small decorations stay in the view. The original row still owns all input.
local Skins = {}
local icon = require(script.Parent.Parent.Modules.Icons)
local offset = UDim2.fromOffset
function Skins.radius(box, value)
	local corner = box:FindFirstChildOfClass("UICorner")
	if corner then corner.CornerRadius = UDim.new(0,value) end
end
local function clear(ui,box)
	ui.Theme:unbind(box,"BackgroundTransparency")
	box.BackgroundTransparency=1
end

function Skins.field(ui,box,n,h,menu)
	local inset = 6
	if not n then return inset end
	Skins.radius(box,ui.design.ControlRadius or ({4,5,18,0,3,5,5,4,2,12,4,6})[n])
	if n==2 then
		ui:outline(box,"Inactive")
	elseif n==3 then
		inset=12
		ui.Theme:bind(box,{BackgroundColor3="Selected"})
	elseif n==4 then
		clear(ui,box)
		ui:box(box,"Baseline",0,h-2,ui:span(),2,"PrimaryColor",1)
	elseif n==5 then
		ui:box(box,"Rail",0,3,3,h-6,"PrimaryColor",1)
		inset=10
	elseif n==6 then
		if menu then
			ui:box(box,"Split",ui:span(26),4,1,h-8,"Divider")
		else
			ui:text(box,"Prompt",">",3,0,16,h,"PrimaryColor",true)
			inset=21
		end
	elseif n==7 and not menu then
		icon(ui,box,"search","Muted").Position=offset(14,h/2)
		inset=28
	elseif n==8 then
		if menu then
			ui:box(box,"Tag",8,math.floor(h/2)-3,7,7,"PrimaryColor",6)
			inset=21
		else
			ui:box(box,"Bevel",3,1,ui:span(6),2,"Line",1)
		end
	elseif n==9 then
		for _,x in ipairs({0,ui:span(2)}) do ui:box(box,"Edge",x,2,2,h-4,"PrimaryColor",1) end
		inset=9
	elseif n==10 then
		local dot=ui:box(box,"Dot",9,math.floor(h/2)-3,6,6,"PrimaryColor",6)
		ui:outline(dot,"Selected").Thickness=2
		inset=22
	elseif n==11 and not menu then
		for _,y in ipairs({1,h-3}) do ui:box(box,"Corner",1,y,7,2,"PrimaryColor",1) end
		ui:box(box,"Bracket",1,2,2,h-4,"PrimaryColor",1)
		inset=11
	elseif n==12 then
		local pin=ui:box(box,"Pin",8,math.floor(h/2)-4,8,8,"PrimaryColor",2)
		pin.Rotation=45
		inset=23
	end
	return inset
end

function Skins.button(ui,handle,options,n)
	local Finishes=require(script.Parent.Finishes)
	local id=n
	n=Finishes.base("Button",n)
	local h = handle.height
	local solid = n==2 or n==5 or n==6 or n==7
	local box = ui:box(handle.root,"Background",0,0,ui:span(),h,
		solid and "PrimaryColor" or n==9 and "TabOnColor" or "Control",4,"TextButton","buttons")
	Skins.radius(box,ui.design.ButtonRadius or (n==5 and 22 or n==7 and 3 or ui.design.ControlRadius or ui.design.CornerRadius or 4))
	local label = ui:caption(box,"Text",options.text,6,0,ui:span(12),h,
		solid and "Window" or (n==8 or n==9 or n==3) and "PrimaryColor" or "SecondaryTextColor",true,nil,"Buttons")
	if n==3 or n==4 or n==8 then clear(ui,box) end
	if n==3 then ui:outline(box,"PrimaryColor")
	elseif n==6 then ui:gradient(box,Color3.new(1,1,1),Color3.new(0.74,0.67,1),20)
	elseif n==7 then
		local edge=ui:box(box,"Bevel",0,h-4,ui:span(),4,"Line",2)
		edge.BackgroundTransparency=0.48
		label.Parent.Position=offset(6,-1)
	elseif n==8 then
		local line = ui:box(box,"Underline",0,h-3,0,1,"PrimaryColor")
		line.Position=UDim2.new(0.5,0,1,-3)
		line.Size=UDim2.new(0.5,0,0,1)
		line.AnchorPoint=Vector2.new(0.5,0)
	elseif n==10 then ui:box(box,"Rail",0,3,3,h-6,"PrimaryColor",2)
	elseif n==11 then
		ui:box(box,"Start",2,4,3,h-8,"PrimaryColor",2)
		ui:box(box,"End",ui:span(5),4,3,h-8,"PrimaryColor",2)
	elseif n==12 then
		Skins.radius(box,14)
		ui:outline(box,"Divider")
		ui:box(box,"Line",9,h-3,ui:span(18),1,"PrimaryColor",1)
	end
	if n==4 or n==8 then
		ui.Theme:bind(box,{BackgroundColor3="Selected"})
		box.MouseEnter:Connect(function() ui.Motion:play(box,0.1,{BackgroundTransparency=0.45}) end)
		box.MouseLeave:Connect(function() ui.Motion:play(box,0.12,{BackgroundTransparency=1}) end)
	else
		ui:hover(box,box)
	end
	if handle.animation then
		local feedback=Effects.attach(ui,label.Parent,handle.animation)
		box.Activated:Connect(function() feedback(false) end)
	end
	Finishes.apply(ui,box,"Button",id)
	return box
end

function Skins.section(ui,root,title,pad,n,ordinal,tabs)
	if not n or n==1 then return end
	local clip=title.Parent
	local radius=root.UICorner.CornerRadius.Offset
	local inset=math.max(4,math.ceil(radius*.38))
	if n==2 then
		-- A straight edge across a rounded card leaves two floating tips.
		if radius<=1 then ui:box(root,"Accent",1,0,ui:span(2),2,"PrimaryColor",1) end
		if not tabs then
			local mark=ui:box(root,"Diamond",pad+3,14,10,10,"PrimaryColor",2)
			mark.Rotation=45
			ui:box(mark,"Cutout",3,3,4,4,"Section",1)
			clip.Position=offset(pad+25,9)
			clip.Size=UDim2.new(1,-2*pad-25,0,20)
		end
	elseif n==3 then
		ui:box(root,"Rail",math.max(1,inset-3),8,3,18,"PrimaryColor",1)
		ui.Theme:bind(title,{TextColor3="PrimaryColor"})
	elseif n==4 then ui:box(root,"Rule",pad,tabs and 35 or 30,ui:span(2*pad),1,"PrimaryColor")
	elseif n==5 then
		local tint=ui:box(root,"Tint",3,3,ui:span(6),tabs and 33 or 28,"TabOnColor",5)
		Skins.radius(tint,math.max(0,radius-3))
		tint.ZIndex=0
	elseif n==6 and not tabs then
		local badge=ui:box(root,"Number",pad,7,24,20,"PrimaryColor",4)
		ui:text(badge,"Index",string.format("%02d",ordinal),0,0,24,20,"Window",true,nil,nil,"Values",true)
		clip.Position,clip.Size=offset(pad+31,7),UDim2.new(1,-2*pad-31,0,20)
	elseif n==7 and not tabs then
		local band=ui:box(root,"Band",pad,5,ui:span(2*pad),24,"Selected",14)
		band.ZIndex=0
		title.TextXAlignment=Enum.TextXAlignment.Center
	elseif n==8 then
		for _,right in ipairs({false,true}) do
			local x=right and ui:span(inset+8) or inset
			ui:box(root,"Bracket",x,inset,8,2,"PrimaryColor")
			ui:box(root,"Bracket",right and ui:span(inset+2) or inset,inset,2,8,"PrimaryColor")
		end
	elseif n==9 then
		clear(ui,root)
		ui.Theme:bind(title,{TextColor3="PrimaryColor"})
	elseif n==10 then
		local fill=ui:box(root,"Banner",2,2,ui:span(4),tabs and 33 or 30,"PrimaryColor",6)
		Skins.radius(fill,math.max(0,radius-2))
		fill.ZIndex=0
		ui.Theme:bind(title,{TextColor3="Window"})
		title.TextXAlignment=Enum.TextXAlignment.Center
	elseif n==11 then
		for _,right in ipairs({false,true}) do
			for _,bottom in ipairs({false,true}) do
				local x=right and -17 or 1
				local a=ui:box(root,"CornerH",0,0,16,2,"PrimaryColor")
				local b=ui:box(root,"CornerV",0,0,2,16,"PrimaryColor")
				a.Position=UDim2.new(right and 1 or 0,x,bottom and 1 or 0,bottom and -3 or 1)
				b.Position=UDim2.new(right and 1 or 0,right and -3 or 1,bottom and 1 or 0,bottom and -17 or 1)
			end
		end
		Skins.radius(root,1)
	elseif n==12 then
		local edge=ui:box(root,"Spine",1,math.max(4,radius),3,0,"PrimaryColor",2)
		edge.Size=UDim2.new(0,3,1,-2*math.max(4,radius))
		ui.Theme:bind(root,{BackgroundColor3="Sidebar"})
		ui.Theme:bind(title,{TextColor3="PrimaryColor"})
	elseif n==13 then
		for i=0,15 do
			local dash=ui:box(root,"Dash",0,0,0,1,"Muted")
			dash.Position=UDim2.new(i/16,pad*(1-i/8),0,tabs and 35 or 31)
			dash.Size=UDim2.new(1/16,-pad/8-3,0,1)
		end
	elseif n==14 then
		local color=ui:box(root,"Tint",1,1,ui:span(2),0,"PrimaryColor",8)
		Skins.radius(color,math.max(0,radius-1))
		color.Size=UDim2.new(1,-2,1,-2)
		color.ZIndex=0
		ui:make("UIGradient",color,{Rotation=65,Transparency=NumberSequence.new(0.79,1)})
		ui.Theme:bind(title,{TextColor3="PrimaryTextColor"})
	elseif n==15 then
		local inner=ui:box(root,"Inset",4,4,ui:span(8),0,nil,6)
		Skins.radius(inner,math.max(0,radius-4))
		inner.Size=UDim2.new(1,-8,1,-8)
		inner.ZIndex=0
		ui:outline(inner,"Divider")
		ui:box(root,"Rule",pad,tabs and 35 or 31,ui:span(2*pad),1,"Divider")
	elseif n==16 then
		if not tabs then
			local dot=ui:box(root,"Dot",pad,13,8,8,"PrimaryColor",8)
			ui:outline(dot,"Selected").Thickness=3
			clip.Position,clip.Size=offset(pad+17,7),UDim2.new(1,-2*pad-17,0,20)
		end
		ui:outline(root,"PrimaryColor").Transparency=0.52
	elseif n==17 then
		ui:box(root,"Stripe",math.max(0,inset-3),8,4,19,"PrimaryColor",2)
		if not tabs then
			local serial=ui:text(root,"Index",string.format("%02d",ordinal),ui:span(pad+26),7,26,20,"PrimaryColor",true,12,nil,"Values",true)
			clip.Size=UDim2.new(1,-2*pad-30,0,20)
		end
	elseif n==18 then
		local span=math.max(pad,radius)
		for _,y in ipairs({2,30}) do ui:box(root,"Rule",span,y,ui:span(2*span),1,"PrimaryColor") end
		title.TextXAlignment=Enum.TextXAlignment.Center
	elseif n==19 then
		if not tabs then
			for j=0,5 do ui:box(root,"Dot",pad+j%3*5,13+math.floor(j/3)*6,3,3,"PrimaryColor",2) end
			clip.Position,clip.Size=offset(pad+21,7),UDim2.new(1,-2*pad-21,0,20)
		end
	elseif n==20 then
		local reach=math.max(22,radius+12)
		ui:box(root,"Flag",ui:span(reach),1,12,21,"PrimaryColor",2)
		local cut=ui:box(root,"Cut",ui:span(reach-2),18,8,8,"Section")
		cut.Rotation=45
		if not tabs then clip.Size=UDim2.new(1,-2*pad-reach,0,20) end
	end
end

-- Masks sit between the fill and thumb without intercepting gestures.
function Skins.segments(ui,track,count,width,tilt,key)
	for i=1,count-1 do
		local mark=ui:box(track,"Break",0,0,width,1,key or "Section")
		mark.Position=UDim2.fromScale(i/count,0.5)
		mark.AnchorPoint=Vector2.new(0.5,0.5)
		mark.Size=UDim2.new(0,width,1,0)
		mark.Rotation=tilt or 0
	end
end
return Skins
