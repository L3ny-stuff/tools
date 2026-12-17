-- Small geometric glyphs. No uploaded image assets are required.
local function draw(ui, parent, name, color)
	local icon = ui:box(parent, "Icon", 0, 0, 20, 20)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	local function line(x, y, w, h, angle)
		local part = ui:box(icon, "Line", x, y, w, h, color, 1)
		part.Rotation = angle or 0
	end
	local function ring(x, y, w, h)
		return ui:outline(ui:box(icon, "Ring", x, y, w, h, nil, 12), color)
	end
	local function rect(x,y,w,h,r)
		return ui:outline(ui:box(icon,"Ring",x,y,w,h,nil,r or 2),color)
	end
	local function path(...)
		local pts={...}
		for i=1,#pts-2,2 do
			local x,y,a,b=pts[i],pts[i+1],pts[i+2],pts[i+3]
			local dx,dy=a-x,b-y
			local w=math.sqrt(dx*dx+dy*dy)+.75
			line((a+x-w)/2,(y+b-1.45)/2,w,1.45,math.deg(math.atan2(dy,dx)))
		end
	end
	if name=="focus" then
		ring(2,2,16,16) ring(8,8,4,4)
		path(10,0,10,5) path(10,15,10,20) path(0,10,5,10) path(15,10,20,10)
	elseif name=="flame" then
		path(8,2,14,7,16,11,15,15,12,18,7,18,4,15,4,10,7,12,9,8,8,2)
		path(8,17,10,13,12,17)
	elseif name=="users" then
		ring(4,2,7,7) path(1,17,2,14,5,12,10,12,13,14,14,17)
		path(14,3,16,5,16,7,14,9) path(16,12,18,14,19,17)
	elseif name=="globe" then
		ring(2,2,16,16) ring(7,2,6,16) line(2,9.5,16,1)
	elseif name=="steps" then
		rect(2,2,5,9,3) rect(12,6,5,9,3) rect(3,13,4,2) rect(12,17,4,2)
	elseif name=="brush" then
		path(1,10,6,5,9,7,14,2,17,2,18,5,13,10,15,13,10,18,1,10)
		path(5,7,13,15) path(5,13,7,11)
	elseif name=="tool" then
		path(17,7,17,10,14,12,11,12,5,18,2,18,2,15,8,9,8,5,11,2,14,2,11,5,14,9,17,6)
	elseif name=="cup" then
		path(5,2,15,2,15,9,13,12,10,13,7,12,5,9,5,2)
		path(5,4,1,4,2,9,5,10) path(15,4,19,4,18,9,15,10)
		path(10,13,10,17) line(5,17,10,1.5)
	elseif name=="keys" then
		rect(1,4,18,13) line(6,13,8,1)
		for i=0,7 do line(4+(i%4)*3.5,7+math.floor(i/4)*3,1.6,1.4) end
	elseif name=="folder" then
		path(2,16,2,4,8,4,10,6,18,6,18,16,2,16)
	elseif name=="camera" then
		rect(1,5,18,12,3) ring(7,8,6,6) path(5,5,7,3,13,3,15,5)
	elseif name=="video" then
		rect(1,5,12,11,2) path(14,9,19,5,19,16,14,12)
	elseif name=="sun" then
		ring(6,6,8,8)
		for i=0,7 do line(8.4+8*math.cos(i*math.pi/4),9+8*math.sin(i*math.pi/4),3.3,1.6,i*45) end
	elseif name=="cube" then
		path(2,6,10,2,18,6,18,15,10,19,2,15,2,6,10,10,18,6)
		path(10,10,10,19)
	elseif name=="info" then
		ring(2,2,16,16) line(9,5,2,2) line(9,9,2,6)
	elseif name=="plus" then
		line(3,9,14,1.6) line(9,3,1.6,14)
	elseif name=="check" then
		path(3,10,8,15,17,5)
	elseif name == "apps" then
		for i = 0,8 do line(3 + i%3*5,3 + math.floor(i/3)*5,3,3) end
	elseif name == "grid" then
		for i = 0,3 do line(3+(i%2)*8,3+math.floor(i/2)*8,6,6) end
	elseif name == "audio" then
		line(4, 6, 2, 8) line(9, 2, 2, 16) line(14, 5, 2, 10)
	elseif name == "eye" then
		ring(2, 5, 16, 10) ring(7, 7, 6, 6)
	elseif name == "database" then
		ring(3, 3, 14, 5) line(2, 6, 1, 9) line(17, 6, 1, 9)
		line(3, 11, 14, 1) line(4, 16, 12, 1)
	elseif name == "search" then
		ring(4, 4, 10, 10) line(12, 14, 5, 1, 45)
	elseif name == "close" then
		line(3, 9, 14, 1, 45) line(3, 9, 14, 1, -45)
	elseif name == "settings" then
		ring(4, 4, 12, 12) ring(8, 8, 4, 4)
		for i = 0, 7 do
			local a = i * math.pi / 4
			line(8.5 + 8 * math.cos(a), 9 + 8 * math.sin(a), 3, 2, i * 45)
		end
	elseif name == "menu" then
		for i = 0, 2 do line(2, 5 + i * 4, 10, 1) end
		line(13, 7, 5, 1, -45) line(13, 11, 5, 1, 45)
	elseif name == "next" then
		line(7,7,7,2,45) line(7,11,7,2,-45)
	elseif name == "chevron" then
		line(4,9,7,2,45) line(9,9,7,2,-45)
	elseif name == "arrow" then
		for i = 0, 3 do line(6 + i, 8 + i, 8 - 2*i, 1) end
	elseif name == "pipette" then
		line(5, 9, 11, 3, -45) line(10, 8, 7, 1, 45) line(4, 15, 3, 1, -45)
	end
	return icon
end
return draw
