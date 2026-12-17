local Variants=require(script.Parent.Parent.Modules.Variants)
local Divider={}
function Divider.create(window,section,options)
	options=options or {}
	local spec=table.clone(options)
	spec.text="Divider "..(#section.rows+1)
	options=Variants.restore(section,spec,"Divider")
	local n=Variants.get(window,options,"Divider")
	local row=section:row({id=options.id or options.flag,text="Divider "..(#section.rows+1),save=false},n and 9 or 1,"Divider")
	local ui=window.UI
	row.type=n
	if n and n>6 then
		local function mark(x,dx,w,h,color,dy)
			local part=ui:box(row.root,"Mark",0,0,1,h,color or "PrimaryColor",math.ceil(h/2))
			part.AnchorPoint=Vector2.new(.5,.5)
			part.Position=UDim2.new(x,dx,0,dy or 4)
			part.Size=UDim2.new(typeof(w)=="number" and UDim.new(0,w) or w,UDim.new(0,h))
			return part
		end
		local function sides(gap)
			for _,dir in ipairs({-1,1}) do mark(.5+.25*dir,gap*.5*dir,UDim.new(.5,-gap),1,"Divider") end
		end
		if n==7 then
			mark(.5,0,UDim.new(1,-10),1,"Divider")
			mark(0,3,6,6) mark(1,-3,6,6)
		elseif n==8 then
			sides(17)
			for i=-1,1 do mark(.5,i*8,4,4,i==0 and "PrimaryColor" or "Muted") end
		elseif n==9 then
			for i=0,19 do mark((i+.5)/20,0,UDim.new(.03,0),1,"Muted") end
		elseif n==10 then
			sides(9)
		elseif n==11 then
			sides(18)
			for i=-2,2 do mark(.5,i*5,2,9-math.abs(i)*3) end
		elseif n==12 then
			sides(12)
			mark(.5,0,9,1) mark(.5,0,1,9)
		elseif n==13 then
			mark(.5,0,UDim.new(.76,0),2,"Muted")
		elseif n==14 then
			local line=mark(.5,0,UDim.new(1,0),3)
			ui:make("UIGradient",line,{Transparency=NumberSequence.new({
				NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.5,1),NumberSequenceKeypoint.new(1,0)})})
		elseif n==15 then
			sides(12)
			for _,x in ipairs({-3,3}) do
				local dot=mark(.5,x,7,7,"Section")
				ui:outline(dot,"PrimaryColor")
			end
		elseif n==16 then
			for _,y in ipairs({2,6}) do
				local line=mark(.5,0,UDim.new(1,0),1)
				line.Position=UDim2.new(.5,0,0,y)
				ui:make("UIGradient",line,{Rotation=y==2 and 0 or 180,Transparency=NumberSequence.new(0,1)})
			end
		end
		return row
	end
	if n==4 or n==6 then
		for i=0,15 do
			local mark=ui:box(row.root,"Mark",0,3,n==6 and 3 or 7,n==6 and 3 or 2,n==6 and "Muted" or "Divider",2)
			mark.Position=UDim2.new(i/16,0,0,3)
		end
		return row
	end
	local rule=ui:box(row.root,"Rule",0,n and 4 or 0,ui:span(),n==1 and 2 or 1,(n==1 or n==2) and "PrimaryColor" or "Divider")
	if n==2 then
		ui:make("UIGradient",rule,{Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.5,0),NumberSequenceKeypoint.new(1,1)})})
	elseif n==3 then
		rule.Position=UDim2.fromOffset(0,2)
		ui:box(row.root,"Second",0,6,ui:span(),1,"Divider")
	elseif n==5 then
		local mark=ui:box(row.root,"Diamond",0,0,6,6,"PrimaryColor",1)
		mark.Position,mark.Rotation=UDim2.new(0.5,-3,0,1),45
	end
	return row
end
return Divider
