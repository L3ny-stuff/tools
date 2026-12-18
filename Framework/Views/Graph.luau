-- Draw in the actual plot aspect ratio. Reuse nodes and line segments on drag.
local off=UDim2.fromOffset
local pos=UDim2.fromScale
local center=Vector2.new(.5,.5)
return function(w,row,options)
	local ui=w.UI
	local root=row.root
	local title=ui:text(root,"Caption",options.text,0,0,ui:span(28),22,"SecondaryTextColor",false,12,nil,"Controls",true)
	local expand=ui:text(root,"Expand","+",ui:span(24),0,24,22,"PrimaryColor",true,15,"TextButton")
	local plot=ui:box(root,"Graph",10,31,ui:span(20),120,"Control",7)
	local cursor=ui:box(plot,"Cursor",0,0,1,120,"Muted")
	cursor.Visible=false cursor.ZIndex=3
	for i=1,3 do
		local x=ui:box(plot,"Vertical",0,0,1,1,"Divider")
		x.Position=pos(i/4,0) x.Size=UDim2.new(0,1,1,0)
		local y=ui:box(plot,"Horizontal",0,0,ui:span(),1,"Divider")
		y.Position=pos(0,i/4)
	end
	local lines,dots={},{}
	local tools=ui:box(root,"Tools",0,162,ui:span(),65)
	local function action(name,text,col,count,y,handler)
		local b=ui:text(tools,name,text,0,y,0,26,"PrimaryTextColor",true,12,"TextButton","Buttons",true)
		b.Position=UDim2.new(col/count,2,0,y) b.Size=UDim2.new(1/count,-4,0,26)
		ui.Theme:bind(b,{BackgroundColor3="Control"}) b.BackgroundTransparency=0
		ui:make("UICorner",b,{CornerRadius=UDim.new(0,5)})
		b.Activated:Connect(handler)
		return b
	end
	local points,draw
	local function insert()
		if #points==16 then return end
		local i=math.min(row.index,#points-1)
		if points[i+1].x-points[i].x<.0002 then return end
		row:addPoint((points[i].x+points[i+1].x)/2)
	end
	local style=action("Easing","Linear",0,3,0,function()
		local i=math.min(row.index,#points-1)
		row:setEasing(i,row.styles[table.find(row.styles,points[i].style)%#row.styles+1])
	end)
	local function field(axis,col)
		local box=ui:text(tools,axis,"",0,0,0,26,"PrimaryTextColor",true,12,"TextBox","Values",true)
		box.Position=UDim2.new(col/3,3,0,0) box.Size=UDim2.new(1/3,-6,0,26)
		ui:outline(box,"Divider") ui:make("UICorner",box,{CornerRadius=UDim.new(0,5)})
		box.Focused:Connect(function() box.Text=tostring(points[row.index][axis]) end)
		box.FocusLost:Connect(function()
			local v=tonumber(box.Text)
			local p=points[row.index]
			if v then
				local ok=pcall(row.setPoint,row,row.index,axis=="x" and v or p.x,axis=="y" and v or p.y)
				if ok then return end
			end
			draw(points)
		end)
		return box
	end
	local xBox,yBox=field("x",1),field("y",2)
	local add=action("Add","+",0,4,32,insert)
	local remove=action("RemovePoint","−",1,4,32,function()
		if row.index>1 and row.index<#points then row:removePoint(row.index) end
	end)
	action("Undo","Undo",2,4,32,function() row:undo() end)
	action("Redo","Redo",3,4,32,function() row:redo() end)
	expand.Activated:Connect(function() row:setExpanded(not row.expanded) end)
	local function pointer(p)
		local x,y=ui:ratio(plot,p)
		cursor.Visible=true cursor.Position=pos(x,0)
		title.Text=string.format("%s   %.3g • %.4g%s",options.text,x,row:sample(x),options.suffix or "")
		return x,row.max-y*(row.max-row.min)
	end
	plot.MouseMoved:Connect(function(x,y) pointer(Vector2.new(x,y)) end)
	plot.MouseLeave:Connect(function() cursor.Visible=false title.Text=options.text end)
	local function point(i)
		local hit=ui:box(plot,"Point"..i,0,0,21,21,nil,nil,"TextButton")
		hit.AnchorPoint=center hit.ZIndex=4
		local dot=ui:box(hit,"Dot",5,5,11,11,"Control",10)
		ui:outline(dot,"PrimaryColor").Thickness=2
		local origin
		ui:drag(w,hit,function(p,start)
			if not origin then origin=start row:beginGesture(i) end
			if (p-origin).Magnitude<2 then return end
			local x,y=pointer(p)
			if i==1 then x=0 elseif i==#points then x=1
			else
				local left,right=points[i-1].x+.0001,points[i+1].x-.0001
				x=if left>right then points[i].x else math.clamp(x,left,right)
			end
			row:setPoint(i,x,y)
		end,nil,function(release)
			origin=nil row:endGesture(release~=nil and release~=false)
			cursor.Visible=false title.Text=options.text
		end)
		return hit
	end
	draw=function(data)
		points=data
		local h=row.expanded and 238 or 120
		plot.Size=UDim2.new(1,-20,0,h) tools.Position=off(0,h+42)
		expand.Text=row.expanded and "−" or "+" cursor.Size=off(1,h)
		local selected=data[row.index]
		style.Text=data[math.min(#data-1,row.index)].style
		if not xBox:IsFocused() then xBox.Text=string.format("X %.4g",selected.x) end
		if not yBox:IsFocused() then yBox.Text=string.format("Y %.4g",selected.y) end
		remove.TextTransparency=(row.index==1 or row.index==#data) and .65 or 0
		add.TextTransparency=#data==16 and .65 or 0
		local function y(v) return (row.max-v)/(row.max-row.min) end
		local ratio=math.max(plot.AbsoluteSize.Y,1)/math.max(plot.AbsoluteSize.X,1)
		local n=0
		for i,p in ipairs(data) do
			local hit=dots[i] or point(i) dots[i]=hit
			hit.Visible=true hit.Position=pos(p.x,y(p.y))
			hit.Dot.BackgroundTransparency=i==row.index and 0 or .4
			hit.Dot.UIStroke.Thickness=i==row.index and 3 or 1.5
			if i==1 then continue end
			local a=data[i-1]
			local count=if a.style=="Linear" then 1 elseif a.style=="Step" then 2 else math.max(5,math.ceil((p.x-a.x)*80))
			local x0,y0=a.x,y(a.y)
			for j=1,count do
				local x=if a.style=="Step" or j==count then p.x else a.x+(p.x-a.x)*j/count
				local ny=if a.style=="Step" and j==1 then y0 else y(row:sample(x))
				n+=1
				local l=lines[n] or ui:box(plot,"Segment",0,0,1,2,"PrimaryColor")
				lines[n]=l l.Visible=true l.AnchorPoint=center l.ZIndex=2
				local dx,dy=x-x0,(ny-y0)*ratio
				l.Position=pos((x0+x)/2,(y0+ny)/2)
				l.Size=UDim2.new(math.sqrt(dx*dx+dy*dy),1,0,2) l.Rotation=math.deg(math.atan2(dy,dx))
				x0,y0=x,ny
			end
		end
		for i=n+1,#lines do lines[i].Visible=false end
		for i=#data+1,#dots do dots[i].Visible=false end
	end
	plot:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if plot.Parent and points then draw(points) end end)
	return draw
end
