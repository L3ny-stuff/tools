-- Every editor feeds the same draft. Apply, live preview, transparency,
-- theme samples and cancel belong to the parent color picker.
local View = {}
local Skins = require(script.Parent.Skins)
local icon = require(script.Parent.Parent.Modules.Icons)
local white,black = Color3.new(1,1,1),Color3.new(0,0,0)
local offset = UDim2.fromOffset
local heights = {116,150,158,128,164,134,130,168,156,148}
function View.height(n) return heights[n] or 172 end

function View.swatch(ui,box,n)
	if not n then return end
	local w = ({22,18,34,17,18,36,26,36,22,18})[n]
	local h = ({14,18,16,17,18,18,14,14,18,18})[n]
	box.Size,box.Position = offset(w,h), UDim2.new(1,-w,0,(20-h)/2)
	Skins.radius(box,({4,10,10,1,10,5,2,7,3,10})[n])
	if n==5 then
		local hole = ui:box(box,"Center",4,4,10,10,"Section",6)
		Skins.radius(hole,6)
	elseif n==6 then
		icon(ui,box,"pipette","Window")
	end
end

function View.create(window,panel,n,original,marker,onChange,pick)
	local ui=window.UI
	local height=View.height(n)
	local rainbow={}
	for i=0,6 do rainbow[i+1]=ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1)) end
	local spectrum = ColorSequence.new(rainbow)
	local function solid(name,x,y,w,h,color)
		local box=ui:box(panel,name,x,y,w,h,nil,4)
		box.BackgroundColor3,box.BackgroundTransparency=color,0
		return box
	end
	if n==4 then
		local points,values,gradients={},{},{}
		local current=original
		local preview=solid("Preview",12,38,210,32,original)
		local function change(i,fraction)
			local rgb={current.R,current.G,current.B}
			rgb[i]=fraction
			pick(Color3.new(table.unpack(rgb)))
		end
		for i,label in ipairs({"R","G","B"}) do
			local y=78+34*(i-1)
			ui:text(panel,label,label,12,y,14,20,"SecondaryTextColor",true)
			local bar=solid(label.."Channel",35,y+4,148,12,white)
			gradients[i]=ui:gradient(bar,black,white)
			points[i]=marker(bar)
			values[i]=ui:text(panel,label.."Value","",188,y,34,20,"PrimaryTextColor",true,nil,nil,"Values",true)
			ui:drag(window,bar,function(p) change(i,ui:ratio(bar,p)) end)
		end
		return function(color)
			current=color
			preview.BackgroundColor3=color
			local rgb={color.R,color.G,color.B}
			for i=1,3 do
				local f=rgb[i]
				values[i].Text=tostring(math.round(255*f))
				points[i].Position=UDim2.fromScale(f,0.5)
				rgb[i]=0
				local a=Color3.new(table.unpack(rgb))
				rgb[i]=1
				gradients[i].Color=ColorSequence.new(a,Color3.new(table.unpack(rgb)))
				rgb[i]=f
			end
		end
	end
	if n==7 then
		local points,labels,gradients={},{},{}
		local chip=solid("Preview",12,38,210,27,original)
		for i,name in ipairs({"H","S","V"}) do
			local y=76+(i-1)*32
			ui:text(panel,name,name,12,y,18,22,"PrimaryTextColor",true)
			local strip=solid(name.."Channel",35,y+4,140,14,white)
			gradients[i]=ui:make("UIGradient",strip,{Color=spectrum})
			labels[i]=ui:text(panel,name.."Value","",180,y,42,22,"SecondaryTextColor",true,11,nil,"Values",true)
			points[i]=marker(strip)
			ui:drag(window,strip,function(p)
				local x=ui:ratio(strip,p)
				onChange(i==1 and x or nil,i==2 and x or nil,i==3 and x or nil)
			end)
		end
		return function(color,h,s,v)
			chip.BackgroundColor3=color
			gradients[2].Color=ColorSequence.new(white,Color3.fromHSV(h,1,1))
			gradients[3].Color=ColorSequence.new(black,Color3.fromHSV(h,s,1))
			for i,f in ipairs({h,s,v}) do
				labels[i].Text=tostring(math.round(f*(i==1 and 360 or 100)))..(i==1 and "°" or "%")
				points[i].Position=UDim2.fromScale(f,.5)
			end
		end
	end
	if n==9 then
		local cells={}
		local preview=solid("Preview",12,38,210,26,original)
		for i=1,48 do
			local col,level=(i-1)%8,math.floor((i-1)/8)
			local color=col==7 and Color3.fromHSV(0,0,1-level/5) or Color3.fromHSV(col/7,math.min(1,.22+level*.21),1-math.max(0,level-2)*.19)
			local cell=ui:box(panel,"Palette"..i,12+col*27,72+level*24,21,19,nil,4,"TextButton")
			cell.BackgroundColor3,cell.BackgroundTransparency=color,0
			local border=ui:outline(cell,"Handle")
			table.insert(cells,{color,border})
			ui:hover(cell,cell)
			cell.Activated:Connect(function() ui.Motion:pulse(cell,.83) pick(color) end)
		end
		return function(color)
			preview.BackgroundColor3=color
			for _,entry in ipairs(cells) do entry[2].Enabled=entry[1]:ToHex()==color:ToHex() end
		end
	end
	local y=38
	local tones={}
	if n==8 then
		for i=1,7 do
			local tone=ui:box(panel,"Tone"..i,12+(i-1)*30,38,27,25,nil,5,"TextButton")
			tone.BackgroundTransparency=0
			tone.Activated:Connect(function() ui.Motion:pulse(tone,.84) pick(tone.BackgroundColor3) end)
			tones[i]=tone
		end
		y+=34
	end
	local preview
	if n==3 then
		local colors={"F7556C","FF8846","FFCB54","70DD89","41D2C1","71B7FF","8984FE","DC7EF0","FBA6C5",
			"FFFFFF","B8C4D6","273143"}
		for i,hex in ipairs(colors) do
			local item=ui:box(panel,"Preset"..i,12+(i-1)%6*36,38+math.floor((i-1)/6)*24,30,20,nil,4,"TextButton")
			local color=Color3.fromHex(hex)
			item.BackgroundTransparency,item.BackgroundColor3=0,color
			ui:hover(item,item)
			item.Activated:Connect(function() pick(color) end)
		end
		y+=52
	elseif n==5 then
		solid("Original",12,38,103,32,original)
		preview=solid("Preview",119,38,103,32,original)
		y+=40
	end
	local vertical=n==2 or n==10
	local w=vertical and 184 or 210
	local h=height-(y-38)+(vertical and 20 or 0)
	local radius=n and 4 or 9
	local field=ui:box(panel,"SaturationValue",n==10 and 38 or 12,y,w,h,"Handle",radius)
	local tint=ui:gradient(field,white,white)
	local shade=ui:box(field,"Shade",0,0,w,h,"Handle",radius)
	local darken=ui:gradient(shade,black,black,90,true)
	local hue=ui:box(panel,"Hue",n==2 and 210 or 12,vertical and y or height+50,
		vertical and 12 or 210,vertical and h or 8,"Handle",6)
	-- Gradients multiply the backing color. A theme's thumb tint must not
	-- alter the actual RGB values shown by the plane or hue strip.
	for _,node in ipairs({field,shade,hue}) do
		window.Theme:unbind(node,"BackgroundColor3")
		node.BackgroundColor3=white
	end
	local gradient=ui:make("UIGradient",hue,{Color=spectrum,Rotation=vertical and 90 or 0})
	local target,hueMark=marker(field),marker(hue)
	if n==6 then
		tint.Color=spectrum
		darken.Color=ColorSequence.new(white)
		gradient.Color=ColorSequence.new(black,original)
	end
	ui:drag(window,field,function(p)
		local x,yPos=ui:ratio(field,p)
		if n==6 then onChange(x,1-yPos,nil) else onChange(nil,x,1-yPos) end
	end)
	ui:drag(window,hue,function(p)
		local x,yPos=ui:ratio(hue,p)
		if n==6 then onChange(nil,nil,x) else onChange(vertical and yPos or x,nil,nil) end
	end)
	return function(color,hueValue,sat,val)
		if preview then preview.BackgroundColor3=color end
		for i,tone in ipairs(tones) do
			tone.BackgroundColor3=Color3.fromHSV(hueValue,math.min(1,.1+i*.18),math.min(1,1.55-i*.17))
		end
		if n==6 then
			gradient.Color=ColorSequence.new(black,Color3.fromHSV(hueValue,sat,1))
			target.Position=UDim2.fromScale(hueValue,1-sat)
			hueMark.Position=UDim2.fromScale(val,0.5)
		else
			tint.Color=ColorSequence.new(white,Color3.fromHSV(hueValue,1,1))
			target.Position=UDim2.fromScale(sat,1-val)
			hueMark.Position=vertical and UDim2.fromScale(0.5,hueValue) or UDim2.fromScale(hueValue,0.5)
		end
	end
end
return View
