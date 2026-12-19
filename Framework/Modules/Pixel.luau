-- Original compact display face. One bit per column, one integer per row.
-- Uppercase spans eight rows. Lowercase starts two rows down and descenders
-- can use two more. The same strokes supply regular and bold lettering.
local Pixel={}
local glyphs={
	A={30,33,33,33,63,33,33,33}, B={62,33,33,62,33,33,33,62},
	C={30,33,32,32,32,32,33,30}, D={62,33,33,33,33,33,33,62},
	E={31,16,16,30,16,16,16,31}, F={31,16,16,30,16,16,16,16},
	G={30,33,32,32,39,33,33,30}, H={33,33,33,63,33,33,33,33},
	I={7,2,2,2,2,2,2,7}, J={7,1,1,1,1,1,17,14},
	K={33,34,36,56,36,34,33,33}, L={16,16,16,16,16,16,16,31},
	M={65,99,85,73,65,65,65,65}, N={33,49,41,37,35,33,33,33},
	O={30,33,33,33,33,33,33,30}, P={62,33,33,33,62,32,32,32},
	Q={30,33,33,33,33,37,34,29}, R={62,33,33,33,62,36,34,33},
	S={30,33,32,30,1,1,33,30}, T={127,8,8,8,8,8,8,8},
	U={33,33,33,33,33,33,33,30}, V={65,65,65,34,34,20,20,8},
	W={65,65,65,65,73,73,85,34}, X={33,33,18,12,12,18,33,33},
	Y={65,65,34,20,8,8,8,8}, Z={63,1,2,4,8,16,32,63},
	a={0,0,14,1,15,17,17,15}, b={16,16,30,17,17,17,17,30},
	c={0,0,15,16,16,16,16,15}, d={1,1,15,17,17,17,17,15},
	e={0,0,14,17,31,16,16,15}, f={3,4,15,4,4,4,4,4},
	g={0,0,15,17,17,17,17,15,1,14}, h={16,16,30,17,17,17,17,17},
	i={1,0,1,1,1,1,1,1}, j={1,0,1,1,1,1,1,1,1,6},
	k={16,16,17,18,28,20,18,17}, l={1,1,1,1,1,1,1,1},
	m={0,0,118,73,73,73,73,73}, n={0,0,30,17,17,17,17,17},
	o={0,0,14,17,17,17,17,14}, p={0,0,30,17,17,17,17,30,16,16},
	q={0,0,15,17,17,17,17,15,1,1}, r={0,0,11,12,8,8,8,8},
	s={0,0,15,16,14,1,1,30}, t={4,4,15,4,4,4,4,3},
	u={0,0,17,17,17,17,17,15}, v={0,0,17,17,17,10,10,4},
	w={0,0,65,65,73,73,73,54}, x={0,0,17,10,4,4,10,17},
	y={0,0,17,17,17,17,17,15,1,14}, z={0,0,31,2,4,8,16,31},
	["0"]={14,17,17,17,17,17,17,14}, ["1"]={2,6,2,2,2,2,2,7},
	["2"]={14,17,1,2,4,8,16,31}, ["3"]={30,1,1,14,1,1,1,30},
	["4"]={2,6,10,18,31,2,2,2}, ["5"]={31,16,16,30,1,1,17,14},
	["6"]={14,16,16,30,17,17,17,14}, ["7"]={31,1,2,2,4,4,8,8},
	["8"]={14,17,17,14,17,17,17,14}, ["9"]={14,17,17,17,15,1,1,14},
	[" "]={}, ["-"]={0,0,0,0,15}, ["."]={0,0,0,0,0,0,0,1},
	[","]={0,0,0,0,0,0,0,1,2}, [":"]={0,0,0,1,0,0,1},
	["/"]={1,1,2,2,4,4,8,8}, ["_"]={0,0,0,0,0,0,0,0,31},
	["["]={7,4,4,4,4,4,4,4,7}, ["]"]={7,1,1,1,1,1,1,1,7},
	["("]={1,2,4,4,4,4,4,2,1}, [")"]={4,2,1,1,1,1,1,2,4},
	["%"]={49,74,76,50,38,25,41,70}, ["+"]={0,0,4,4,31,4,4},
	["#"]={0,18,18,63,18,63,18,18}, ["!"]={1,1,1,1,1,1,0,1},
	["?"]={14,17,1,2,4,4,0,4}, ["'"]={1,1},
	["="]={0,0,0,31,0,31}, ["<"]={0,1,2,4,8,4,2,1}, [">"]={0,8,4,2,1,2,4,8},
}
for _,rows in pairs(glyphs) do
	local bits=0
	for _,row in ipairs(rows) do bits=bit32.bor(bits,row) end
	rows.width=bits==0 and 2 or 32-bit32.countlz(bits)
end

function Pixel.width(text,bold)
	if #text==0 or #text>70 then return end
	local width=bold and -1 or -2
	for i=1,#text do
		local rows=glyphs[text:sub(i,i)]
		if not rows then return end
		width+=rows.width+2
	end
	return width
end

local height=12
local function raster(text,width,bold,outline)
	local pixels=buffer.create(width*height*4)
	local function pass(shadow)
		local x=1
		for i=1,#text do
			local rows=glyphs[text:sub(i,i)]
			for y,bits in ipairs(rows) do
				if bold then bits=bit32.bor(bits,bit32.lshift(bits,1)) end
				local col=x+rows.width-(bold and 0 or 1)
				while bits>0 do
					if bit32.band(bits,1)==1 then
						local at=(y*width+col)*4
						if shadow then
							for j=-1,1 do
								for k=-1,1 do buffer.writeu32(pixels,at+(j*width+k)*4,0xff000000) end
							end
						else
							buffer.writeu32(pixels,at,0xffffffff)
						end
					end
					col-=1
					bits=bit32.rshift(bits,1)
				end
			end
			x+=rows.width+2
		end
	end
	if outline then pass(true) end
	pass(false)
	return pixels
end

-- Share one bounded atlas within the window. A changed caption releases its
-- old strip immediately. Allocation failure leaves the native label intact.
local size=Vector2.new(512,512)
local function atlas(ui)
	if ui.pixelAtlas~=nil then return ui.pixelAtlas end
	local ok,img=pcall(function()
		return game:GetService("AssetService"):CreateEditableImage({Size=size})
	end)
	if not ok or not img then ui.pixelAtlas=false return end
	local sheet={image=img,source=Content.fromObject(img),rows={},cache={}}
	for i=1,math.floor(size.Y/height) do sheet.rows[i]={{x=0,width=size.X}} end
	ui.pixelAtlas=sheet
	return sheet
end

local function release(sheet,strip)
	if not strip then return end
	strip.users-=1
	if strip.users>0 then return end
	sheet.cache[strip.key]=nil
	local row=sheet.rows[strip.row]
	for i,slot in ipairs(row) do
		if slot==strip then
			strip.key=nil
			local after=row[i+1]
			if after and not after.key then strip.width+=after.width table.remove(row,i+1) end
			local before=row[i-1]
			if before and not before.key then before.width+=strip.width table.remove(row,i) end
			break
		end
	end
end

local function acquire(sheet,key,text,width,bold,outline)
	local found=sheet.cache[key]
	if found then found.users+=1 return found end
	for y,row in ipairs(sheet.rows) do
		for i,slot in ipairs(row) do
			if not slot.key and slot.width>=width then
				local origin=Vector2.new(slot.x,(y-1)*height)
				local region=Vector2.new(width,height)
				sheet.image:WritePixelsBuffer(origin,region,raster(text,width,bold,outline))
				if slot.width>width then
					table.insert(row,i+1,{x=slot.x+width,width=slot.width-width})
				end
				slot.origin,slot.region,slot.width=origin,region,width
				slot.row,slot.key,slot.users=y,key,1
				sheet.cache[key]=slot
				return slot
			end
		end
	end
end

function Pixel.dispose(ui)
	local sheet=ui.pixelAtlas
	ui.pixelAtlas=false
	if sheet then sheet.image:Destroy() end
end

-- Preserve the original Text, input hit area, theme bindings, and measurements.
-- Text entry, rich text and non-Latin text always use the native renderer.
function Pixel.attach(ui,label,entry)
	if label:IsA("TextBox") or (label:IsA("TextButton") and label.Name~="Key" and label.Name~="Shortcut") then return end
	local sheet=atlas(ui)
	if not sheet then return end
	local strip,image,mask
	local function tint()
		if image then
			image.ImageColor3=label.TextColor3
			image.ImageTransparency=label.TextTransparency
		end
	end
	local function align()
		if not strip then return end
		local a=label.TextXAlignment
		local x=a==Enum.TextXAlignment.Left and 0 or a==Enum.TextXAlignment.Right and 1 or .5
		image.AnchorPoint=Vector2.new(x,.5)
		image.Position=UDim2.new(x,x*2-1,.5,1)
	end
	-- Switch back to native fitting if a downsized window cannot preserve the
	-- strokes or if a long caption would spill out of its label.
	local outline=label.Name=="Readout" or label.Name=="Amount"
	local function fit()
		if not image or not image.Parent then return end
		local size=image.AbsoluteSize
		local visible=strip~=nil and size.Y>=10 and size.X<=label.AbsoluteSize.X+2.1
		local stroke=outline and label:FindFirstChildWhichIsA("UIStroke")
		if stroke then stroke.Enabled=not visible end
		mask.Enabled=visible
		image.Visible=visible
	end
	local function update()
		if not ui.pixelAtlas or not label.Parent then return end
		local text=label.Text
		local bold=label.FontFace.Weight.Value>=700
		local width=entry.pixel and (entry.limit or not label.TextWrapped) and not label.RichText and Pixel.width(text,bold)
		local key=width and ((outline and "o" or "")..(bold and "b" or "r")..text)
		if strip and strip.key==key then
			image.Size=UDim2.fromOffset(math.round(strip.width*label.TextSize/12),label.TextSize)
			fit()
			return
		end
		release(sheet,strip)
		strip=nil
		if width and width<=510 then
			strip=acquire(sheet,key,text,width+2,bold,outline)
		end
		if not strip then fit() return end
		if not image then
			mask=ui:make("UIGradient",label,{Name="GlyphMask",Transparency=NumberSequence.new(1)})
			image=ui:make("ImageLabel",label,{Name="Glyphs",ImageContent=sheet.source,BorderSizePixel=0,
				BackgroundTransparency=1,ResampleMode=Enum.ResamplerMode.Default})
			label:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
			image:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		end
		image.ImageRectOffset=strip.origin
		image.ImageRectSize=strip.region
		image.Size=UDim2.fromOffset(math.round(strip.width*label.TextSize/12),label.TextSize)
		align()
		tint()
		fit()
	end
	entry.render=update
	for _,name in ipairs({"Text","FontFace","TextSize","RichText","TextWrapped"}) do
		label:GetPropertyChangedSignal(name):Connect(update)
	end
	label:GetPropertyChangedSignal("TextXAlignment"):Connect(align)
	label:GetPropertyChangedSignal("TextColor3"):Connect(tint)
	label:GetPropertyChangedSignal("TextTransparency"):Connect(tint)
	label.Destroying:Connect(function() release(sheet,strip) strip=nil end)
	update()
end
return Pixel
