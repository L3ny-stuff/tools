-- Page-only treatments. Keep the dock's existing buttons, input and scroll position.
local Tabs={}
Tabs.names=table.freeze({"Rounded","Segmented","Underline","Pills","Outline","Text only","Capsule","Raised","Dot","Inset","Solid","Dropdown","Fit labels","Short line","Center dot","Three dots","Split dash","Diamond","Tapered line","Micro line","Dot and line","Morse","Long and short","Slashes","Beveled cap","Side brackets"})
-- The dot and its configurable gap travel together when the row stretches.
local dotSize=6
function Tabs.dotSlot(w)
	return dotSize+w.header.subtabDotGap
end
local bare={[3]=true,[4]=true,[5]=true,[6]=true,[8]=true,[9]=true,[12]=true,[14]=true,[15]=true,[16]=true,[17]=true,[18]=true,[19]=true,[20]=true,[21]=true,[22]=true,[23]=true,[24]=true,[25]=true,[26]=true}
-- Measure only visible rows, once per text/face/size. Measuring a custom font
-- may yield. Never suspend a dock layout or apply a stale result to a reused row.
local textService=game:GetService("TextService")
function Tabs.measure(w,entry,relayout)
	local label=entry.label
	local name,face,size=label.Text,label.FontFace,label.TextSize
	local cached=entry.measure
	if cached and cached.name==name and cached.face==face and cached.size==size then return cached.width end
	local record={name=name,face=face,size=size,width=math.ceil((utf8.len(name) or #name)*size*.56)}
	entry.measure=record
	task.defer(function()
		if not label.Parent or entry.measure~=record then return end
		local p=Instance.new("GetTextBoundsParams")
		p.Text,p.Font,p.Size,p.Width=name,face,size,100000
		local ok,bounds=pcall(textService.GetTextBoundsAsync,textService,p)
		p:Destroy()
		if not ok or entry.measure~=record or not label.Parent or not w.root.Parent then return end
		record.width=math.ceil(bounds.X)
		if w.fitQueued then return end
		w.fitQueued=true
		task.defer(function()
			w.fitQueued=nil
			if w.root.Parent and (w.pageTabs or w.horizontal) then relayout(w) end
		end)
	end)
	return record.width
end
-- Position within spare room only. A scrolling row starts at its first item.
function Tabs.align(mode,spare)
	if spare<=0 then return 0 end
	if mode=="Right" then return spare end
	if mode=="Center" then return math.floor(spare/2) end
	return 0
end
local function edge(ui,parent,color)
	local stroke=ui:make("UIStroke",parent,{Name="PageEdge",ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	ui.Theme:bind(stroke,{Color=color})
	return stroke
end

-- A compact page selector borrows the existing list only while open.
-- Keep the original button instances, group fold state and navigation IDs.
function Tabs.selector(w)
	return w.pageTabs and w.dockUI.subtabType==12
end
function Tabs.fitSelector(w)
	if not w.selectorPanel then return end
	local h=math.clamp(w.sidebar.CanvasSize.Y.Offset,42,math.max(42,math.min(300,w.sizeY-75)))
	w.sidebar.Visible=true
	w.sidebar.Position,w.sidebar.Size=UDim2.fromOffset(0,0),UDim2.fromOffset(216,h)
	require(script.Parent.Parent.Components.Popup).place(w,w.selectorPanel,w.dockUI.selector,216,h,"Top")
end
function Tabs.caption(w)
	local ui=w.dockUI
	if not ui or not ui.selector or not Tabs.selector(w) then return end
	local row=w.selectedRow
	local name=row and row.name or "Select page"
	ui.selectorLabel.Text=name
	local width=math.clamp((utf8.len(name) or #name)*8+45,88,214)
	local space=ui.tabs.Size.X.Offset-(ui.subtabGrip.Visible and 24 or 0)
	local inset=math.min(w.header.tabPaddingX,math.max(0,space-88))
	-- Keep a drawn stroke inside the clipping frame on every edge.
	local height=w.sideToolbar and 30 or 34
	if w.sideToolbar then inset=math.max(inset,2) end
	ui.selector.Size=UDim2.fromOffset(math.max(1,math.min(width,space-2*inset)),height)
	ui.selectorLabel.Parent.Position=UDim2.new(0,8,.5,-17)
	local extra=Tabs.align(w.header.tabAlign,space-2*inset-ui.selector.Size.X.Offset)
	ui.selector.Position=UDim2.new(0,inset+extra,.5,-height/2)
end
function Tabs.selectorLayout(w)
	local ui=w.dockUI
	local button=ui.selector
	if not Tabs.selector(w) then
		if button then button.Visible=false end
		return
	end
	if not button then
		local draw=w.UI
		button=draw:box(ui.tabs,"PageSelector",0,0,124,34,"Selected",6,"TextButton")
		button.BackgroundTransparency=1
		ui.selector=button
		ui.selectorLabel=draw:caption(button,"Name","",8,0,draw:span(32),34,"SecondaryTextColor",false,button,"Tabs")
		local arrow=require(script.Parent.Icons)(draw,button,"arrow","SecondaryTextColor")
		arrow.Position=UDim2.new(1,-12,.5,0)
		draw.surfaces:attach(button,"subtabs")
		button.MouseEnter:Connect(function() draw.Motion:play(button,.14,{BackgroundTransparency=.6}) end)
		button.MouseLeave:Connect(function() draw.Motion:play(button,.14,{BackgroundTransparency=1}) end)
		function w:openSubtabSelector()
			if not Tabs.selector(self) or self.directTab or self.collapsed or self.selectorPanel then return false end
			local panel=require(script.Parent.Parent.Components.Popup).open(self,button,216,math.clamp(self.sidebar.CanvasSize.Y.Offset,42,300),1,nil,"Top")
			self.selectorPanel=panel
			self.sidebar.Parent=panel
			Tabs.fitSelector(self)
			local entry=self.selectedRow
			if entry then require(script.Parent.Parent.Components.Dock).reveal(self,self.sidebar,entry.button.Visible and entry.button or entry.header and entry.header.button) end
			draw.Motion:play(arrow,.14,{Rotation=180})
			return true
		end
		button.Activated:Connect(function() w:openSubtabSelector() end)
		function w:returnSubtabs()
			self.selectorPanel=nil
			self.sidebar.Visible=false
			self.sidebar.Parent=ui.tabs
			draw.Motion:play(arrow,.14,{Rotation=0})
		end
	end
	button.Visible=ui.tabs.Size.Y.Offset>0
	w.sidebar.Visible=false
	Tabs.caption(w)
	Tabs.fitSelector(w)
end

-- Animate once per breakpoint crossing. Another layout pass for the same
-- row must not restart the effect on each pixel of a live resize.
function Tabs.transition(w,rows,horizontal,selector,expanded)
	local ui,motion=w.dockUI,w.UI.Motion
	local mode=selector and "Selector" or horizontal and (expanded and "Pages" or "Groups") or "Side"
	local before,same=ui.rowMode,ui.motionRows==rows
	ui.motionRows,ui.rowMode=rows,mode
	if same and before==mode then return end
	motion:stopTabReveals()
	if not same or not before or before=="Side" or mode=="Side" or w.destroyed or w.restoring
		or w.animation==0 or w.pageAnimation=="Instant" or motion:duration(1)==0 then return end
	if selector then
		motion:revealTab(ui.selector,ui.selectorLabel,false,1)
		return
	end
	local order=0
	for _,entry in ipairs(rows) do
		if entry.button.Visible and (before=="Selector" or entry.refresh or entry.header) then
			order+=1
			motion:revealTab(entry.button,entry.label,expanded or before=="Selector",order)
		end
	end
end

function Tabs.holder(w,ui,n)
	local box=ui.tabs
	if ui.pageEdge then ui.pageEdge:Destroy() ui.pageEdge=nil end
	ui.subtabType=n
	if n==0 or bare[n] then
		w.Theme:unbind(box,"BackgroundTransparency")
		box.BackgroundTransparency=1
	else
		w.Theme:bind(box,{BackgroundColor3=(n==1 or n==13) and "Sidebar" or "Control",BackgroundTransparency="SidebarTransparency"})
		if n==2 or n==10 then ui.pageEdge=edge(w.UI,box,"Divider") end
	end
end

-- Mark alignment is independent from the placement of the strip.
function Tabs.drawMark(w,button,n,align)
	local ui,style=w.UI,{}
	local widths={20,5,17,21,8,36,12,27,20,28,16}
	local width=assert(widths[n-13],"Choose a compact page mark")
	local anchor=align=="Left" and 0 or align=="Right" and 1 or .5
	local inset=(.5-anchor)*width
	style.parts={}
	local function mark(x,width,height,angle)
		local piece=ui:box(button,#style.parts==0 and "PageMark" or "PageDetail",0,0,width,height,"PrimaryColor",angle and 0 or 3)
		piece.AnchorPoint=Vector2.new(.5,.5)
		piece.Position=UDim2.new(anchor,inset+x,1,-2)
		piece.ZIndex=3
		piece.Rotation=angle or 0
		table.insert(style.parts,piece)
		return piece
	end
	if n==14 then mark(0,20,3)
	elseif n==15 then mark(0,5,5)
	elseif n==16 then mark(-7,3,3) mark(0,5,5) mark(7,3,3)
	elseif n==17 then mark(-6,9,2) mark(6,9,2)
	elseif n==18 then mark(0,5,5,45)
	elseif n==19 then
		ui:make("UIGradient",mark(0,36,2),{Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,0),NumberSequenceKeypoint.new(1,1),
		})})
	elseif n==20 then mark(0,12,2)
	elseif n==21 then mark(-11,5,5) mark(3,20,2)
	elseif n==22 then mark(-8,4,2) mark(0,8,2) mark(8,4,2)
	elseif n==23 then mark(-5,18,3) mark(10,7,3)
	elseif n==24 then mark(-5,2,5,28) mark(0,2,5,28) mark(5,2,5,28) end
	return style.parts
end

-- Anchor to the text block. A group reserves space for its arrow and an
-- icon tab reserves space on the left, so neither button edge is reliable.
local function positionMark(w,entry,style)
	local button,label=entry.button,entry.label
	local size=button.Size.X.Offset
	local available=math.max(1,label.Size.X.Scale*size+label.Size.X.Offset)
	-- TextScaled can change the rendered width independently of TextSize.
	-- TextBounds is in screen pixels. The mark is a child of the scaled row.
	local rendered=label.TextBounds.X/math.max(.01,w.scale.Scale)
	local width=math.min(available,rendered>0 and rendered or entry.measure and entry.measure.width or available)
	local x=label.Position.X.Offset+label.Position.X.Scale*size
	if label.TextXAlignment==Enum.TextXAlignment.Center then x+=(available-width)*.5
	elseif label.TextXAlignment==Enum.TextXAlignment.Right then x+=available-width end
	if style.n==9 then
		local start=entry.icon and entry.icon.Position.X.Offset-10 or x
		style.ink.Position=UDim2.new(0,math.round(start-Tabs.dotSlot(w)),.5,0)
	else
		style.rect.Position=UDim2.fromOffset(math.round(x),0)
		style.rect.Size=UDim2.new(0,math.round(width),1,0)
	end
end

function Tabs.placeMark(w,entry)
	local record=w.Theme:track(entry.button)
	local style=record.pageStyle
	if not style or (style.n~=9 and not style.rect) then return end
	-- Only update the mark when a loaded font changes its bounds. Never
	-- reflow the entire dock from a text signal or retain an old decoration.
	if not style.bounds then
		style.bounds=entry.label:GetPropertyChangedSignal("TextBounds"):Connect(function()
			if record.pageStyle==style and entry.label.Parent and w.root.Parent then
				positionMark(w,entry,style)
			end
		end)
	end
	positionMark(w,entry,style)
end

function Tabs.row(w,button,label,active,heading)
	local n=w.pageTabs and w.dockUI.subtabType or 0
	if n==12 then n=0 elseif n==13 then n=1 end
	local record=w.Theme:track(button)
	local style=record.pageStyle
	if n<=1 and not style then return end
	local ui,theme=w.UI,w.Theme
	ui.surfaces:attach(button,"subtabs",n==8 and 7 or nil,active==true)
	local corner=button:FindFirstChildOfClass("UICorner")
	if style and (style.n~=n or (n>=14 and style.align~=w.header.markAlign)) then
		if style.bounds then style.bounds:Disconnect() end
		if style.cap then style.cap:Destroy() end
		if style.ink then style.ink:Destroy() end
		if style.rect then style.rect:Destroy() end
		if corner then corner.CornerRadius=style.radius end
		record.pageStyle=nil
		style=nil
	end
	local color,alpha,ink="TabOnColor",active and "TabOnTransparency" or "TabOffTransparency",active and "PrimaryTextColor" or "Muted"
	if heading then ink="PrimaryTextColor" end
	if n>1 then
		if not style then
			style={n=n,radius=corner and corner.CornerRadius}
			record.pageStyle=style
			if corner and (n==4 or n==7) then corner.CornerRadius=UDim.new(.5,0) end
			if n==25 or n==26 then
				local cap=ui:box(button,"PageCap",0,0,ui:span(),0)
				cap.Size=UDim2.fromScale(1,1)
				style.cap=cap
				if n==25 then
					require(script.Parent.Parent.Views.PanelTabs).rim(ui,cap)
					for _,x in ipairs({0,ui:span(1)}) do
						local edge=ui:box(cap,"Side",x,3,1,0,"Line")
						edge.Size=UDim2.new(0,1,1,-3)
					end
				else
					for _,x in ipairs({1,ui:span(3)}) do
						local edge=ui:box(cap,"Bracket",x,6,2,0,"PrimaryColor")
						edge.Size=UDim2.new(0,2,1,-12)
					end
				end
			elseif n>=14 then
				style.align=w.header.markAlign
				style.rect=ui:box(button,"MarkBounds",0,0,1,1)
				style.parts=Tabs.drawMark(w,style.rect,n,style.align)
			elseif n==3 or n==9 then
				local dot=n==9
				style.ink=ui:box(button,"PageMark",0,0,5,5,"PrimaryColor",3)
				if dot then
					style.ink.AnchorPoint=Vector2.new(0,.5)
					style.ink.Size=UDim2.fromOffset(dotSize,dotSize)
				else
					style.ink.Position=UDim2.new(0,7,1,-3)
					style.ink.Size=UDim2.new(1,-14,0,2)
				end
			elseif n==5 or n==10 then style.ink=edge(ui,button,"PrimaryColor") end
		end
		if style.cap and style.active~=active then
			style.cap.Visible=active==true
			if active and style.active~=nil then ui.Motion:pulse(style.cap,.92) end
		end
		if style.ink then
			local prop=style.ink:IsA("UIStroke") and "Transparency" or "BackgroundTransparency"
			if style.active==nil then style.ink[prop]=active and 0 or 1
			elseif style.active~=active then ui.Motion:play(style.ink,.14,{[prop]=active and 0 or 1}) end
		end
		if style.parts and style.active~=active then
			for _,piece in ipairs(style.parts) do
				local y=active and -2 or 1
				local pos=UDim2.new(piece.Position.X.Scale,piece.Position.X.Offset,1,y)
				if style.active==nil then
					piece.BackgroundTransparency=active and 0 or 1
					piece.Position=pos
				else
					ui.Motion:play(piece,.16,{Position=pos,BackgroundTransparency=active and 0 or 1})
				end
			end
		end
		style.active=active
		if bare[n] and n~=8 and active then ink="PrimaryColor" end
		if n==2 or n==8 then color="Selected" end
		if (n==4 or n==8) and not active then color,alpha="Control","ControlTransparency" end
		if n==11 and active then color,ink="PrimaryColor","Page" end
		if bare[n] and n~=4 and n~=8 then alpha=nil end
	end
	if heading and not w.pageTabs and not w.horizontal then alpha=nil end
	theme:bind(button,{BackgroundColor3=color,BackgroundTransparency=alpha},ui.Motion:duration(.13))
	if not alpha then theme:unbind(button,"BackgroundTransparency") button.BackgroundTransparency=1 end
	theme:bind(label,{TextColor3=ink},ui.Motion:duration(.14))
end
return table.freeze(Tabs)
