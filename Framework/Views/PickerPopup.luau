-- The trigger, color editor and surrounding menu have independent lifetimes.
-- Compute the unscaled panel bounds first so Popup.open can fit and animate it.
local View={}
View.names=table.freeze({"Classic","Split","Compare","Quick palette","Tone ladder","Harmony","Hue ring","Channels","Vertical opacity","Compact","Text preview","Joined editor","Segmented editor"})
View.default=1
local offset=UDim2.fromOffset

function View.read(id,strict)
	if type(id)=="number" and View.names[id] then return id end
	assert(not strict or id==nil,"Expected an available numeric color picker popup type")
end

-- Preserve the order of all movable blocks. Dedicated columns keep their own
-- controls, and small viewports can stack the wide designs without changing IDs.
function View.plan(w,id,height)
	local h=height+182
	local a={id=id,width=234,height=h,x=12,y=38,editorX=12,headX=12,headY=9,copyX=138}
	local room=w.viewport.AbsoluteSize/w.scale.Scale
	local stack=room.X<425 and room.Y>room.X
	-- popup 2
	if id==2 then
		a.split=true
		if stack then
			a.y=100 a.height=h+62 a.stripX,a.stripY=12,38 a.split=false
		else
			a.width=468 a.x=246 a.copyX=372
			a.height=44+math.max(height+32,169)
			a.stripX,a.stripY=246,38 a.y=a.height-112
		end
	end
	-- end popup
	-- popup 3
	if id==3 then
		a.width=254 a.copyX=158 a.y=111 a.height=h+73 a.x=22 a.editorX=22
	end
	-- end popup
	-- popup 4
	if id==4 then a.height=h+88 a.paletteY=h+1 end
	-- end popup
	-- popup 5
	if id==5 then a.width=300 a.copyX=204 a.x=78 a.editorX=78 end
	-- end popup
	-- popup 6
	if id==6 then a.width=246 a.copyX=150 a.x=18 a.editorX=18 a.y=106 a.height=h+68 end
	-- end popup
	-- popup 7
	if id==7 then
		if stack then a.wheelX,a.wheelY=117,127 a.y=224 a.height=h+186
		else a.width=434 a.copyX=338 a.x=212 a.editorX=212 a.wheelX,a.wheelY=106,math.floor((h+33)/2) end
	end
	-- end popup
	-- popup 8
	if id==8 then
		if stack then a.mixX,a.mixY=12,38 a.y=182 a.height=h+144
		else a.width=466 a.copyX=370 a.mixX,a.mixY=244,math.floor((h-104)/2) end
	end
	-- end popup
	-- popup 9
	if id==9 then a.width=278 a.copyX=182 a.vertical=true a.height=h-20 end
	-- end popup
	-- popup 10
	if id==10 then
		a.compact=true
		if stack then
			a.y=32 a.headY=5 a.height=h-6
		else
			a.split=true a.width=458 a.editorX=236 a.editorY=12
			a.height=math.max(160,height+48) a.y=math.max(38,math.floor((a.height-103)/2)+16)
		end
	end
	-- end popup
	-- popup 11
	if id==11 then a.width=250 a.x=20 a.editorX=20 a.copyX=154 a.y=114 a.height=h+76 end
	-- end popup
	-- popup 12
	if id==12 then a.tabStyle=1 a.y+=37 a.height+=37 end
	-- end popup
	-- popup 13
	if id==13 then a.tabStyle=2 a.y+=37 a.height+=37 end
	-- end popup
	return a
end

-- Only allocate the controls and paint function for this open panel.
function View.mount(w,panel,a,original,originalAlpha,editor,selectColor,change)
	local ui=w.UI
	local id=a.id
	if id==1 then return end
	local function box(name,x,y,width,height,color,rad,button)
		return ui:box(panel,name,x,y,width,height,color,rad,button and "TextButton" or nil,false)
	end
	local function label(name,str,x,y,width)
		return ui:text(panel,name,str,x,y,width,17,"SecondaryTextColor",true,11,nil,"Values",true)
	end
	local function chip(name,x,y,width,height,radius)
		local o=box(name,x,y,width,height,nil,radius,true)
		o.BackgroundTransparency=0
		ui:hover(o,o)
		o.Activated:Connect(function()
			selectColor(o.BackgroundColor3)
		end)
		return o
	end
	local function colorBlock(name,x,y,width,height)
		local obj=box(name,x,y,width,height,nil,6)
		obj.BackgroundTransparency=0
		return obj
	end
	local function sample(current,color,alpha)
		current.BackgroundColor3=color
		current.BackgroundTransparency=alpha
	end
	panel.Title.Position=offset(a.headX,a.headY+1)
	panel["Copy code"].Position=offset(a.copyX,a.headY)
	local apply=panel["Apply Color"]
	w.Theme:bind(apply,{BackgroundColor3="PrimaryColor"})
	w.Theme:bind(apply.TextLabel,{TextColor3="Window"})
	w.Theme:unbind(apply,"BackgroundTransparency")
	apply.BackgroundTransparency=0
	-- popup 2
	if id==2 then
		if a.split then box("ColumnRule",233,38,1,a.height-52,"Divider") end
		local cell=colorBlock("CurrentColor",a.stripX,a.stripY,210,a.y-a.stripY-12)
		return function(color,h,s,v,alpha) sample(cell,color,alpha) end
	end
	-- end popup
	-- popup 3
	if id==3 then
		local before=box("Before",22,39,101,41,nil,6,true)
		sample(before,original,originalAlpha)
		ui:hover(before,before)
		before.Activated:Connect(function() selectColor(original,originalAlpha) end)
		local after=colorBlock("After",131,39,101,41)
		label("BeforeLabel","Original",22,83,101)
		label("AfterLabel","New",131,83,101)
		return function(color,h,s,v,alpha) sample(after,color,alpha) end
	end
	-- end popup
	-- popup 4
	if id==4 then
		box("PaletteRule",12,a.paletteY,210,1,"Divider")
		for i,hex in ipairs({"E46575","F59557","ECC347","57C386","42C4C2","6097F5","9279F2","D075C8",
			"81293A","AB5333","8B6D37","20775C","187C87","3558AB","6C4BBB","913B88",
			"FFFFFF","E0E6F0","B5BFD0","8994AA","5D687C","393E50","202433","06080D"}) do
			local item=chip("Quick"..i,12+(i-1)%8*27,a.paletteY+8+math.floor((i-1)/8)*24,21,20,6)
			item.BackgroundColor3=Color3.fromHex(hex)
		end
		return
	end
	-- end popup
	-- popup 5
	if id==5 then
		local steps={}
		local step=(a.height-48)/8
		for i=1,8 do steps[i]=chip("Shade"..i,12,38+math.floor((i-1)*step),52,math.floor(step)-3,4) end
		local lastH,lastS
		return function(color,h,s)
			if h==lastH and s==lastS then return end
			lastH,lastS=h,s
			for i,o in ipairs(steps) do
				o.BackgroundColor3=Color3.fromHSV(h,math.min(1,i/4)*s,1-math.max(0,i-4)*.2)
			end
		end
	end
	-- end popup
	-- popup 6
	if id==6 then
		local cells={}
		for i=1,5 do cells[i]=chip("Harmony"..i,18+(i-1)*43,40,38,36,9) end
		label("HarmonyHint","Analogous  ·  Opposite  ·  Triad",18,79,210)
		local shifts={-1/12,1/12,.5,1/3,2/3}
		return function(color,h,s,v)
			for i,o in ipairs(cells) do o.BackgroundColor3=Color3.fromHSV((h+shifts[i])%1,s,v) end
		end
	end
	-- end popup
	-- popup 7
	if id==7 then
		local x,y=a.wheelX,a.wheelY
		local core=box("HueCore",x-50,y-50,100,100,nil,50)
		core.UICorner.CornerRadius=UDim.new(.5,0)
		local markers={}
		for i=0,23 do
			local theta=i*math.pi/12-math.pi/2
			local button=box("HueStep"..i,x+math.cos(theta)*74-9,y+math.sin(theta)*74-9,18,18,nil,9,true)
			button.UICorner.CornerRadius=UDim.new(.5,0)
			button.BackgroundColor3=Color3.fromHSV(i/24,.87,1)
			button.BackgroundTransparency=0
			markers[i]=ui:outline(button,"PrimaryTextColor")
			markers[i].Enabled=false
			button.Activated:Connect(function() change(i/24,nil,nil,true) end)
		end
		local selected
		return function(color,h,s,v,alpha)
			sample(core,color,alpha)
			local i=math.round(h*24)%24
			if selected~=i then
				if selected then markers[selected].Enabled=false end
				markers[i].Enabled=true selected=i
			end
		end
	end
	-- end popup
	-- popup 8
	if id==8 then
		local x,y=a.mixX,a.mixY
		local current=colorBlock("MixerPreview",x,y,210,28)
		local useHSV=editor==4
		local keys=useHSV and {"H","S","V"} or {"R","G","B"}
		local values,fill={},{}
		local active=original
		for i,key in ipairs(keys) do
			local top=y+34+(i-1)*34
			label("Channel"..i,key,x,top+3,16)
			values[i]=label("Readout"..i,"",x+172,top+3,38)
			local bar=box("Mixer"..i,x+23,top+4,141,14,"Control",6)
			fill[i]=ui:box(bar,"Amount",0,0,1,14,"PrimaryColor",6)
			if not useHSV then
				w.Theme:unbind(fill[i],"BackgroundColor3")
				fill[i].BackgroundColor3=Color3.fromHex(({"EA7074","51BF89","618FED"})[i])
			end
			ui:drag(w,bar,function(p)
				local f=ui:ratio(bar,p)
				if useHSV then change(i==1 and f or nil,i==2 and f or nil,i==3 and f or nil)
				else
					local rgb={active.R,active.G,active.B}
					rgb[i]=f
					selectColor(Color3.new(table.unpack(rgb)))
				end
			end)
		end
		return function(color,h,s,v)
			active=color current.BackgroundColor3=color
			local channels=useHSV and {h,s,v} or {color.R,color.G,color.B}
			for i,f in ipairs(channels) do
				fill[i].Size=UDim2.fromScale(f,1)
				values[i].Text=tostring(math.round(f*(useHSV and (i==1 and 360 or 100) or 255)))
			end
		end
	end
	-- end popup
	-- popup 9
	if id==9 then
		local readout=label("Opacity","",227,a.height-32,47)
		return function(_,h,s,v,alpha) readout.Text=tostring(math.round((1-alpha)*100)).."%" end
	end
	-- end popup
	-- popup 10
	if id==10 then
		if a.split then box("ToolRule",228,12,1,a.height-24,"Divider") end
		for _,name in ipairs({"Apply Color","Reset Color","Copy code"}) do
			panel[name].UICorner.CornerRadius=UDim.new(0,3)
		end
		panel.UICorner.CornerRadius=UDim.new(0,6)
		return
	end
	-- end popup
	-- popup 11
	if id==11 then
		local samples={}
		for i,c in ipairs({Color3.fromHex("FAFAFB"),Color3.fromHex("161821")}) do
			local back=colorBlock("TextSurface"..i,20+(i-1)*109,39,101,62)
			back.BackgroundColor3=c
			local glyph=ui:text(back,"SampleText","Aa",0,0,101,62,"PrimaryTextColor",true,30,nil,"Section titles",true)
			w.Theme:unbind(glyph,"TextColor3")
			w.Theme:unbind(glyph,"TextTransparency")
			samples[i]=glyph
		end
		return function(color,h,s,v,alpha)
			for _,glyph in ipairs(samples) do glyph.TextColor3=color glyph.TextTransparency=alpha end
		end
	end
	-- end popup
end
return table.freeze(View)
