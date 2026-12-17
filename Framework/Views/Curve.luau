-- Interpolate normalized coordinates. Relative geometry follows column resizes
-- without rebuilding lines on every frame or subscribing to RenderStepped.
local Effects=require(script.Parent.Parent.Modules.Effects)
local Validate=require(script.Parent.Parent.Modules.Validate)
local pos=UDim2.fromScale
local center=Vector2.new(.5,.5)
return function(window,row,o,count)
	local ui=window.UI
	local graph=ui:box(row.root,"Graph",12,40,ui:span(24),126,"Control",7)
	local plot=ui:box(graph,"Plot",8,8,ui:span(16),110)
	for i=0,4 do
		local line=ui:box(plot,"Guide",0,0,ui:span(),1,"Divider")
		line.Position=pos(0,i/4)
		line.BackgroundTransparency=.3
	end
	local labels=o.labels or {"0","25%","50%","75%","100%"}
	for i,label in ipairs(labels) do
		local t=ui:text(graph,"Tick",label,0,130,53,19,"Muted",true,11,nil,"Values",true)
		t.AnchorPoint=Vector2.new((i-1)/(#labels-1),0)
		t.Position=UDim2.new(t.AnchorPoint.X,0,1,4)
	end
	local dots,lines,shades={},{},{}
	local steps=o.type==4 and 32 or math.max(60,(count-1)*9)
	for i=1,steps do
		local f=ui:box(plot,"Area",0,0,0,0,"PrimaryColor")
		ui:make("UIGradient",f,{Rotation=90,Transparency=NumberSequence.new(.68,1)})
		f.Visible=o.type~=2 and o.type~=3 and o.type~=5 and o.type~=6
		shades[i]=f
		local l=ui:box(plot,"Segment",0,0,1,2,"PrimaryColor")
		l.AnchorPoint,l.ZIndex=center,2
		l.Visible=o.type~=4
		lines[i]=l
	end
	local function sample(v,x)
		local p=x*(count-1)
		local i=math.min(count-1,math.floor(p)+1)
		local t=p-i+1
		local a,b=v[i],v[i+1]
		if o.type==2 then return a+(b-a)*t end
		local m,n=(b-(v[i-1] or a))*.5,((v[i+2] or b)-a)*.5
		local z=a+t*(m+t*(3*(b-a)-2*m-n+t*(2*(a-b)+m+n)))
		return math.clamp(z,o.min,o.max)
	end
	function row:sample(x)
		return sample(self.value,math.clamp(Validate.number(x,self.id),0,1))
	end
	function row:setPoint(i,y,silent)
		assert(self.value[i]~=nil,"Unknown curve point")
		local data=self:getValue()
		data[i]=math.clamp(Validate.number(y,self.id),o.min,o.max)
		self:set(data,silent)
	end
	for i=1,count do
		local hit=ui:box(plot,"Point"..i,0,0,18,18,nil,nil,"TextButton")
		hit.AnchorPoint,hit.ZIndex=center,3
		local dot=ui:box(hit,"Dot",4,4,10,10,"Control",8)
		if o.type==5 then dot.UICorner.CornerRadius=UDim.new(0,2) dot.Rotation=45 end
		local edge=ui:outline(dot,"PrimaryColor")
		edge.Thickness=2
		if i==1 or i==count then
			ui.Theme:unbind(edge,"Color")
			edge.Color=Color3.fromHex(i==1 and "F6C664" or "51D4AB")
		end
		local pulse=Effects.attach(ui,dot,row.animation or 1)
		ui:drag(window,hit,function(p)
			local _,y=ui:ratio(plot,p)
			row:setPoint(i,o.max-y*(o.max-o.min))
			row.header.Text=string.format("%s    ·    %d    %.4g%s",row.text,i,row.value[i],o.suffix or "")
		end,nil,function() row.header.Text=row.text pulse(false) end)
		dots[i]=hit
	end
	local function render(values)
		local function y(v) return (o.max-v)/(o.max-o.min) end
		local ratio=math.max(plot.AbsoluteSize.X,1)/math.max(plot.AbsoluteSize.Y,1)
		local prev=y(values[1])
		for i,n in ipairs(values) do dots[i].Position=pos((i-1)/(count-1),y(n)) end
		for i=1,steps do
			local nextY=y(sample(values,i/steps))
			local mid=(prev+nextY)/2
			local dy=(nextY-prev)/ratio
			local line=lines[i]
			line.Position=pos((i-.5)/steps,mid)
			line.Size=UDim2.new(math.sqrt(1/steps^2+dy^2),1,0,2)
			line.Rotation=math.deg(math.atan2(dy,1/steps))
			if o.type==6 then
				line.Size=UDim2.new(line.Size.X.Scale,2,0,6)
				line.BackgroundTransparency=.21
				if not line:FindFirstChildOfClass("UICorner") then ui:make("UICorner",line,{CornerRadius=UDim.new(1,0)}) end
			end
			if o.type==3 then line.Size=UDim2.fromOffset(2,2) line.Rotation=0 end
			shades[i].Position=pos((i-1)/steps,mid)
			shades[i].Size=UDim2.new(1/steps,o.type==4 and -2 or 0,1-mid,0)
			prev=nextY
		end
	end
	-- Tween a single scalar for the entire graph. An interrupted transition
	-- resumes at the last rendered shape and never changes the stored values.
	local alpha=ui:make("NumberValue",plot,{Name="Blend"})
	local shown,start,target,tween
	alpha.Changed:Connect(function()
		if not start or not plot.Parent then return end
		for i=1,count do shown[i]=start[i]+(target[i]-start[i])*alpha.Value end
		render(shown)
	end)
	plot:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if shown and plot.Parent then render(shown) end
	end)
	return function(values,silent)
		-- Restore still commits the value and calls dependents. Only a settled,
		-- identical graph can skip its geometry pass. Size changes redraw separately.
		if window.restoring and shown and not start and #shown == #values then
			local equal = true
			for i, v in ipairs(values) do
				if shown[i] ~= v then equal = false break end
			end
			if equal then return end
		end
		if tween then tween:Cancel() end
		local immediate=silent or not shown or window.drag or window.restoring
		local duration=immediate and 0 or Effects.time(ui,row.animation)
		if duration==0 then
			start=nil
			shown=table.clone(values)
			render(shown)
		else
			start,target=table.clone(shown),table.clone(values)
			alpha.Value=0
			tween=ui.Motion:play(alpha,duration,{Value=1},Effects.curve(row.animation,true))
		end
	end
end
