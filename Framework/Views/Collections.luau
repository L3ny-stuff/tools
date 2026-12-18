local Modules=script.Parent.Parent.Modules
local icon=require(Modules.Icons)
local Effects=require(Modules.Effects)
local Validate=require(Modules.Validate)
local C={}
local at,pos=UDim2.fromOffset,UDim2.fromScale
local center=Vector2.new(.5,.5)

local function caption(ui,row,item,detail)
	row.header.Text=row.text.."    ·    "..item.text..(detail and "    "..detail or "")
end

function C.Segments(window,row,o,items)
	local ui=window.UI
	local icons=row.kind=="IconStrip"
	local bar=ui:box(row.root,"Choices",0,25,ui:span(),icons and 36 or 30,"Control",7)
	local w=1/#items
	local marker=ui:box(bar,"Active",2,2,1,icons and 32 or 26,"TabOnColor",6)
	marker.Size=UDim2.new(w,-4,1,-4)
	local edge=ui:outline(marker,"PrimaryColor")
	edge.Transparency=icons and .2 or .64
	if row.geometry==2 then
		marker.Size=UDim2.new(w,-10,0,2)
		marker.BackgroundColor3=window.Theme.PrimaryColor
		ui.Theme:bind(marker,{BackgroundColor3="PrimaryColor"})
		edge.Enabled=false
	elseif row.geometry==3 then
		bar.BackgroundTransparency=1
		marker.UICorner.CornerRadius=UDim.new(1,0)
		if icons then marker.Size=UDim2.fromOffset(31,31) end
	elseif row.geometry==5 then
		marker.BackgroundTransparency=1
		edge.Thickness,edge.Transparency=1.5,0
		marker.UICorner.CornerRadius=UDim.new(0,3)
	elseif row.geometry==6 then
		edge.Enabled=false
		marker.Size=UDim2.new(w,-12,0,3)
		ui.Theme:bind(marker,{BackgroundColor3="PrimaryColor"})
	elseif row.geometry==4 then
		edge.Enabled=false
		ui.Theme:bind(marker,{BackgroundColor3="PrimaryColor"})
	end
	local entries={}
	for i,v in ipairs(items) do
		local hit=ui:box(bar,v.id,0,0,1,1,nil,6,"TextButton")
		hit.Size,hit.Position=UDim2.new(w,-4,1,-4),UDim2.new((i-1)*w,2,0,2)
		local entry={x=hit.Position}
		if row.geometry==2 then entry.x=UDim2.new((i-1)*w,5,1,-3)
		elseif row.geometry==6 then entry.x=UDim2.new((i-1)*w,6,0,0)
		elseif icons and row.geometry==3 then entry.x=UDim2.new((i-.5)*w,-15,0,2) end
		if icons then
			local name=v.icon or v.id
			entry.on=icon(ui,hit,name,row.geometry==4 and "Window" or "PrimaryColor")
			entry.off=icon(ui,hit,name,"Muted")
			ui:hover(hit,hit)
		else
			entry.text=ui:text(hit,"Label",v.text,1,0,ui:span(2),26,"SecondaryTextColor",true,12,nil,"Controls",true)
		end
		entry.pulse=Effects.attach(ui,entry.on or entry.text,row.animation)
		entries[v.id]=entry
		hit.Activated:Connect(function() row:set(v.id) end)
	end
	local tween
	return function(value,silent)
		if window.restoring and row.value==value then return end
		if tween then tween:Cancel() end
		local t=silent and 0 or Effects.time(ui,row.animation)
		tween=ui.Motion:play(marker,t,{Position=entries[value].x},Effects.curve(row.animation,true))
		for _,v in ipairs(items) do
			local entry=entries[v.id]
			local on=v.id==value
			if on then entry.pulse(silent) end
			if icons then
				entry.on.Visible,entry.off.Visible=on,not on
				if on then caption(ui,row,v) end
			else
				window.Theme:bind(entry.text,{TextColor3=on and (row.geometry==4 and "Window" or "PrimaryTextColor") or "Muted"},t)
			end
		end
	end
end
C.IconStrip=C.Segments

-- A bounded six-tile page. Filtering never clears a saved selection.
function C.ItemGrid(window,row,o,items,byId)
	local ui=window.UI
	local input=ui:text(row.root,"Filter","",0,26,ui:span(),28,"PrimaryTextColor",false,12,"TextBox")
	input.PlaceholderText="Search items"
	input.BackgroundTransparency=0
	window.Theme:bind(input,{BackgroundColor3="Control",PlaceholderColor3="Muted"})
	ui:make("UICorner",input,{CornerRadius=UDim.new(0,6)})
	ui:make("UIPadding",input,{PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)})
	local groups,known={"All"},{All=true}
	for _,v in ipairs(items) do
		if v.group and not known[v.group] then known[v.group]=true table.insert(groups,v.group) end
	end
	local cat=ui:text(row.root,"Category","All",0,59,ui:span(100),25,"PrimaryColor",false,12,"TextButton","Controls",true)
	local counter=ui:text(row.root,"Count","",ui:span(100),59,100,25,"Muted",true,12)
	local grid=ui:box(row.root,"Tiles",0,89,ui:span(),222)
	local page,group,filtered=1,1,{}
	local empty=ui:text(grid,"Empty","No matching items",0,65,ui:span(),42,"Muted",true,12)
	local tiles={}
	local function redraw(value)
		local pages=math.max(1,math.ceil(#filtered/6))
		page=math.clamp(page,1,pages)
		row.page,row.pageCount=page,pages
		counter.Text=page.." / "..pages
		empty.Visible=#filtered==0
		cat.Text=groups[group]..(#groups>1 and "   ›" or "")
		for i,t in ipairs(tiles) do
			local v=filtered[(page-1)*6+i]
			t.hit.Visible=v~=nil
			if v then
				if t.item~=v then
					t.holder:ClearAllChildren()
					t.label.Text=v.text
					local stripe=t.stripe
					stripe.BackgroundColor3=v.color or window.Theme.PrimaryColor
					if o.render then
						Validate.call(row.id..".render",o.render,t.holder,v,ui)
					elseif v.image then
						ui:make("ImageLabel",t.holder,{Name="Thumbnail",Image=v.image,Size=pos(1,1),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit})
					elseif v.icon then icon(ui,t.holder,v.icon,"PrimaryTextColor")
					else
						for j=-1,1 do
							local gem=ui:box(t.holder,"Facet",0,0,row.geometry==3 and 8 or 13,row.geometry==3 and 17 or j==0 and 36 or 25,nil,4)
							gem.AnchorPoint,gem.Position,gem.Rotation=center,UDim2.new(.5,j*11,.5,math.abs(j)*4),j*21
							gem.BackgroundColor3,gem.BackgroundTransparency=stripe.BackgroundColor3,0
							ui:gradient(gem,Color3.new(1,1,1),Color3.new(.38,.43,.55),70)
						end
					end
					t.item=v
				end
				local on=v.id==value
				if t.selected~=on then
					t.selected=on
					window.Theme:bind(t.edge,{Color=on and "PrimaryColor" or "Divider"})
					window.Theme:bind(t.hit,{BackgroundColor3=on and "TabOnColor" or "Control"})
				end
			end
		end
	end
	local function filter()
		row.filteredQuery = input.Text
		local term=input.Text:lower()
		filtered={}
		for _,v in ipairs(items) do
			if (group==1 or v.group==groups[group]) and v.text:lower():find(term,1,true) then table.insert(filtered,v) end
		end
		page=1
		row.matchCount=#filtered
		redraw(row.value)
	end
	for i=1,6 do
		local hit=ui:box(grid,"Tile"..i,0,0,0,0,"Control",7,"TextButton")
		hit.Size,hit.Position=UDim2.new(1/3,-6,.5,-6),UDim2.new(((i-1)%3)/3,3,math.floor((i-1)/3)/2,3)
		local holder=ui:box(hit,"Media",4,5,ui:span(8),68)
		local t={hit=hit,holder=holder,edge=ui:outline(hit,"Divider"),
			stripe=ui:box(hit,"Stripe",6,101,ui:span(12),2,"PrimaryColor"),
			label=ui:text(hit,"Name","",3,74,ui:span(6),23,"PrimaryTextColor",true,12,nil,"Controls",true)}
		ui.Theme:unbind(t.stripe,"BackgroundColor3")
		if row.geometry==2 then
			hit.Position,hit.Size=UDim2.new((i-1)%2/2,3,0,math.floor((i-1)/2)*74+2),UDim2.new(.5,-6,0,69)
			holder.Size=UDim2.new(1,-8,0,42)
			t.label.Position,t.label.Size=at(3,44),UDim2.new(1,-6,0,22)
			t.stripe.Position=at(6,66)
		elseif row.geometry==3 then
			hit.Position,hit.Size=at(2,(i-1)*37+2),UDim2.new(1,-4,0,32)
			holder.Position,holder.Size=at(8,2),at(38,28)
			t.label.Position,t.label.Size=at(49,1),UDim2.new(1,-56,0,30)
			t.label.TextXAlignment=Enum.TextXAlignment.Left
			t.stripe.Position,t.stripe.Size=at(1,4),at(3,24)
		elseif row.geometry==5 then
			hit.Position,hit.Size=at(2,(i-1)*37+2),UDim2.new(1,-4,0,32)
			holder.Visible=false
			t.stripe.Position,t.stripe.Size=at(7,6),at(32,20)
			ui:make("UICorner",t.stripe,{CornerRadius=UDim.new(0,5)})
			t.label.Position,t.label.Size=at(47,1),UDim2.new(1,-54,0,30)
			t.label.TextXAlignment=Enum.TextXAlignment.Left
		elseif row.geometry==6 then
			t.stripe.Position,t.stripe.Size=UDim2.new(.5,-23,0,14),at(46,46)
			t.stripe.ZIndex=0
			t.stripe.BackgroundTransparency=.55
			ui:make("UICorner",t.stripe,{CornerRadius=UDim.new(1,0)})
			hit.UICorner.CornerRadius=UDim.new(0,18)
			holder.ZIndex=2
		elseif row.geometry==4 then
			t.stripe.Position,t.stripe.Size=at(2,2),UDim2.new(1,-4,0,15)
			holder.Position,holder.Size=at(4,18),UDim2.new(1,-8,0,54)
		end
		t.pulse=Effects.attach(ui,row.geometry==5 and t.stripe or holder,row.animation)
		tiles[i]=t
		hit.Activated:Connect(function() if t.item then row:set(t.item.id) end end)
	end
	function row:setPage(n)
		page=math.floor(Validate.number(n,self.id))
		redraw(self.value)
	end
	function row:previewState() return {query=input.Text, group=groups[group], page=page} end
	function row:resumePreview(state)
		self:filter(state.query,state.group)
		self:setPage(state.page)
	end
	function row:filter(text,category)
		local index=table.find(groups,category or "All")
		assert(index and type(text)=="string","Unknown category or invalid query")
		group=index
		input.Text=text
		filter()
	end
	cat.Activated:Connect(function() group=group%#groups+1 filter() end)
	input:GetPropertyChangedSignal("Text"):Connect(function()
		-- A programmatic filter already refreshed this query synchronously.
		if input.Text ~= row.filteredQuery then filter() end
	end)
	for i,delta in ipairs({-1,1}) do
		local b=ui:text(row.root,i==1 and "Previous" or "Next",i==1 and "‹  Previous" or "Next  ›",0,315,0,28,"SecondaryTextColor",true,12,"TextButton")
		b.Size,b.Position=UDim2.new(.5,-4,0,28),UDim2.new((i-1)/2,2,0,315)
		ui:hover(b,b)
		b.Activated:Connect(function() row:setPage(page+delta) end)
	end
	filter()
	return function(value,silent)
		caption(ui,row,byId[value])
		local index=table.find(filtered,byId[value])
		if index then page=math.ceil(index/6) end
		redraw(value)
		if index then tiles[(index-1)%6+1].pulse(silent) end
	end
end

function C.BarChart(window,row,o,items,byId)
	local ui=window.UI
	local plot=ui:box(row.root,"Plot",0,30,ui:span(),136,"Control",7)
	local bars,tweens={},{}
	for i,v in ipairs(items) do
		local hit=ui:box(plot,"Bar"..i,0,0,0,0,nil,nil,"TextButton")
		hit.Position,hit.Size=UDim2.new((i-1)/#items,1,0,6),UDim2.new(1/#items,-2,1,-12)
		local bar=ui:box(hit,"Fill",0,0,ui:span(),2,"Inactive",3)
		bar.AnchorPoint,bar.Position=Vector2.new(0,1),pos(0,1)
		if row.geometry==2 then
			hit.Position,hit.Size=UDim2.new(0,5,(i-1)/#items,1),UDim2.new(1,-10,1/#items,-2)
		elseif row.geometry==3 then
			ui:gradient(bar,Color3.new(1,1,1),Color3.fromRGB(116,109,192),90)
		elseif row.geometry==5 then
			local cap=ui:box(bar,"Cap",0,-1,ui:span(),3,"PrimaryColor",2)
			cap.ZIndex=2
			bar.BackgroundTransparency=.65
		elseif row.geometry==6 then
			bar.AnchorPoint,bar.Position=center,pos(.5,.5)
			bar.UICorner.CornerRadius=UDim.new(1,0)
		elseif row.geometry==4 then
			bar.AnchorPoint,bar.Position=Vector2.new(.5,1),pos(.5,1)
			local dot=ui:box(bar,"Dot",0,0,8,8,"Handle",5)
			dot.AnchorPoint,dot.Position=center,pos(.5,0)
		end
		bars[v.id]=bar
		hit.Activated:Connect(function() row:set(v.id) end)
	end
	local function render(value,silent,updated)
		-- Data refreshes must resize bars even if the selected ID stays fixed.
		if not updated and window.restoring and row.value==value then return end
		local peak=0
		for _,item in ipairs(items) do peak=math.max(peak,item.value) end
		local t=silent and 0 or Effects.time(ui,row.animation)
		for _,v in ipairs(items) do
			local b=bars[v.id]
			window.Theme:bind(b,{BackgroundColor3=v.id==value and "PrimaryColor" or "Inactive"},t)
			local ratio=peak==0 and 0 or v.value/peak
			local size=row.geometry==2 and pos(ratio,1) or row.geometry==4 and UDim2.new(0,2,ratio,0) or pos(1,ratio)
			if tweens[v.id] then tweens[v.id]:Cancel() end
			tweens[v.id]=ui.Motion:play(b,t,{Size=size},Effects.curve(row.animation,true))
		end
		caption(ui,row,byId[value],tostring(byId[value].value))
	end
	-- Bar heights are data. Only the selected record belongs to the profile.
	function row:setValues(data,silent)
		assert(type(data)=="table" and #data==#items,"Expected one value per bar")
		for i=1,#items do assert(Validate.number(data[i],row.id)>=0,"Negative bar") end
		for i,v in ipairs(items) do v.value=data[i] end
		render(self.value,silent,true)
	end
	return render
end

return C
