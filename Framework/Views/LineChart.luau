local center=Vector2.new(.5,.5)
local pos=UDim2.fromScale
return function(w,row,o)
	local ui=w.UI
	local title=ui:text(row.root,"Caption",o.text,0,0,ui:span(),22,"PrimaryTextColor",false,12)
	local plot=ui:box(row.root,"Plot",6,29,ui:span(12),132,"Control",7)
	for i=1,3 do ui:box(plot,"Tick",0,33*i,ui:span(),1,"Divider") end
	local head=ui:box(plot,"Marker",0,0,1,132,"PrimaryTextColor") head.ZIndex=4
	local pool,labels,series={},{},{}
	local colors={Color3.fromHex("60CBA0"),Color3.fromHex("E7AB51"),Color3.fromHex("BC93EC")}
	local function draw(data)
		series=data
		local low,high=math.huge,-math.huge
		for _,line in ipairs(data) do
			for _,v in ipairs(line.values) do low=math.min(low,v) high=math.max(high,v) end
		end
		local function y(v) return high==low and .5 or .95-.90*(v-low)/(high-low) end
		local ratio=math.max(1,plot.AbsoluteSize.Y)/math.max(1,plot.AbsoluteSize.X)
		local total=0
		for i,line in ipairs(data) do
			local color=line.color or colors[i-1]
			local label=labels[i] or ui:text(row.root,"Line"..i,"",0,0,0,22,"PrimaryColor",false,11,nil,"Values",true)
			label.Position=UDim2.new((i-1)%2*.5,3,0,166+23*math.floor((i-1)/2))
			label.Size=UDim2.new(.5,-6,0,22) label.Visible=true labels[i]=label
			if color then ui.Theme:unbind(label,"TextColor3") label.TextColor3=color else ui.Theme:bind(label,{TextColor3="PrimaryColor"}) end
			local v=line.values
			local dx=1/(#v-1)
			for j=2,#v do
				total+=1
				local a,b=y(v[j-1]),y(v[j])
				local dy=(b-a)*ratio
				local l=pool[total] or ui:box(plot,"Trace",0,0,0,2,"PrimaryColor")
				l.Visible=true l.AnchorPoint=center l.ZIndex=2
				if l:GetAttribute("Series")~=i or l:GetAttribute("Tint")~=color then
					if color then ui.Theme:unbind(l,"BackgroundColor3") l.BackgroundColor3=color else ui.Theme:bind(l,{BackgroundColor3="PrimaryColor"}) end
					l:SetAttribute("Series",i) l:SetAttribute("Tint",color)
				end
				l.Position=pos((j-1.5)*dx,(a+b)/2)
				l.Size=UDim2.new(math.sqrt(dx*dx+dy*dy),1,0,2)
				l.Rotation=math.deg(math.atan2(dy,dx)) pool[total]=l
			end
		end
		for i=total+1,#pool do pool[i].Visible=false end
		for i=#data+1,#labels do labels[i].Visible=false end
	end
	local function marker(x,values)
		head.Position=pos(x,0)
		title.Text=string.format("%s   ·   %.1f%%",o.text,x*100)
		for i,v in ipairs(values) do labels[i].Text=string.format("%s   %.4g%s",series[i].name,v,o.suffix or "") end
	end
	ui:drag(w,plot,function(p)
		local x=ui:ratio(plot,p)
		row:set(x)
	end)
	plot:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if plot.Parent and #series>0 then draw(series) end end)
	return draw,marker
end
