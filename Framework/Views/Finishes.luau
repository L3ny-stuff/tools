-- These ten treatments reuse a family's existing geometry, hit targets and
-- value logic. Preserve the public ID for profiles and animation selection.
local Finishes={}
local sizes={Segments=6,IconStrip=6,Curve=6,ItemGrid=6,BarChart=6,BindTable=6,Checkbox=12,Switch=10,Slider=12,Dropdown=12,Button=12,Input=12,Progress=8,Section=20,Divider=6,ColorPicker=10,RangeSlider=12}
function Finishes.base(kind,id)
	local count=sizes[kind]
	if not id or id<=count then return id end
	return 1+(id-count-1)%count
end

-- Draw on a non-interactive layer. A field can own an independent focus stroke.
function Finishes.apply(ui,box,kind,id)
	local count=sizes[kind]
	if not id or id<=count then return end
	local n=id-count
	local plate=ui:box(box,"Finish",0,0,0,0)
	plate.Size=UDim2.fromScale(1,1)
	local radius=box:FindFirstChildOfClass("UICorner")
	local corner=radius and radius.CornerRadius or UDim.new(0,0)
	if radius then ui:make("UICorner",plate,{CornerRadius=corner}) end
	local function edge(color,width,alpha)
		local line=ui:outline(plate,color)
		line.Thickness,line.Transparency=width,alpha
		return line
	end
	local function tint(key,amount)
		ui.Theme:bind(plate,{BackgroundColor3=key})
		plate.BackgroundTransparency=1-amount
	end
	local function fade(target,angle,a,b)
		ui:make("UIGradient",target,{Rotation=angle,Transparency=NumberSequence.new(a,b)})
	end
	local small=kind=="Slider" or kind=="RangeSlider" or kind=="Progress"
	local compact=small or kind=="Checkbox" or kind=="Switch" or kind=="ColorPicker"
	if n==1 then
		edge("PrimaryTextColor",1,.52)
	elseif n==2 then
		tint("PrimaryTextColor",.22)
		fade(plate,90,0,1)
		edge("PrimaryTextColor",1,.72)
	elseif n==3 then
		edge("PrimaryColor",1.5,.08)
		local ring=ui:box(plate,"Halo",0,0,0,0)
		ring.Size=UDim2.fromScale(1,1)
		ui:make("UICorner",ring,{CornerRadius=corner})
		local rim=ui:outline(ring,"PrimaryColor")
		rim.Thickness,rim.Transparency=3,.8
	elseif n==4 then
		edge("PrimaryColor",1,.2)
		local rim=ui:box(plate,"Rim",0,0,0,0)
		rim.Position,rim.Size=UDim2.fromOffset(-2,-2),UDim2.new(1,4,1,4)
		ui:make("UICorner",rim,{CornerRadius=UDim.new(corner.Scale,corner.Offset+2)})
		ui:outline(rim,"PrimaryColor").Transparency=.64
	elseif n==5 then
		tint("Shadow",.27)
		fade(plate,90,1,0)
		fade(edge("PrimaryTextColor",1,.42),90,0,1)
	elseif n==6 then
		tint("PrimaryColor",.16)
		edge("PrimaryColor",1,.63)
	elseif n==7 then
		local d=small and 1 or compact and 2 or 3
		plate.Position,plate.Size=UDim2.fromOffset(d,d),UDim2.new(1,-2*d,1,-2*d)
		edge("PrimaryTextColor",1,.64)
	elseif n==8 then
		-- The accent travels diagonally across the outline.
		ui:make("UIGradient",edge("PrimaryColor",1.5,.06),{Rotation=28,Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.5,.92),NumberSequenceKeypoint.new(1,0)})})
	elseif n==9 then
		edge("Muted",1,.72)
		for _,right in ipairs({false,true}) do
			local size=compact and 4 or 12
			local tick=ui:box(plate,"Tick",0,0,size,2,"PrimaryColor",2)
			local distance=kind=="Section" and math.max(4,corner.Offset) or 4
			tick.Position=UDim2.new(right and 1 or 0,right and -size-distance or distance,right and 1 or 0,right and -2 or 0)
		end
	elseif n==10 then
		tint("PrimaryColor",.18)
		fade(plate,25,0,1)
		fade(edge("PrimaryColor",1.5,.19),160,0,1)
	end
end
return table.freeze(Finishes)
