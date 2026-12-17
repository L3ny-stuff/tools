-- The main grip moves the dock. SubtabDrag handles the secondary grip. All coordinates are in window UI units.
local Header=require(script.Parent.Parent.Modules.Header)
local PageTabs=require(script.Parent.Parent.Modules.PageTabs)
local SideToolbar=require(script.Parent.Parent.Views.SideToolbar)
local Dock = {}
local SubtabDrag = require(script.Parent.SubtabDrag)
local Policy = require(script.Parent.Parent.Modules.LayoutPolicy)
local offset = UDim2.fromOffset
local Popup = require(script.Parent.Popup)
local Validate = require(script.Parent.Parent.Modules.Validate)
Dock.positions = {"Left", "Top", "Right", "Bottom", "Outside"}

local function axis(horizontal)
	return horizontal and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
end

Dock.edges = {"Left","Top","Right","Bottom"}

function Dock.edge(window)
	local edge = window.dock == "Outside" and window.floatSide or window.dock
	-- A temporary fit never changes the dock saved with the profile.
	if window.narrow then return (edge == "Bottom" or edge == "Right") and "Bottom" or "Top" end
	if window.short then return (edge == "Right" or edge == "Bottom") and "Right" or "Left" end
	-- Crossbar, Shelf and Bookends store the edge of their secondary list.
	-- A direct page (including Profiles) must retain the primary rail's edge.
	if window.directTab and window.dock~="Outside" and window.header.subtabs=="Dock" then
		local mode=window.design.NavigationStyle
		if mode=="Crossbar" and edge=="Left" then return "Top" end
		if mode=="Shelf" and edge=="Right" then return "Bottom" end
		if mode=="Bookends" and edge=="Left" then return "Right" end
		if mode=="Frost" and (edge=="Left" or edge=="Right") and window.sizeY>=358 then return "Top" end
	end
	return edge
end

-- Leave space for all four standard icons above the grips in phone landscape.
local function railSpacing(window)
	if window.railPitch then return 10,window.railPitch end
	if window.short and not window.horizontal then return 4, 36 end
	return 10, 44
end

function Dock.indicator(window, index)
	local inset, pitch = railSpacing(window)
	local step = inset + 5 + (index - 1) * pitch
	if window.railPitch then step=8+math.floor((pitch-6-24)/2)+(index-1)*pitch end
	if window.stackRail or (window.directTab and window.horizontal and window.header.subtabs=="Dock" and (window.design.NavigationStyle=="Crossbar" or window.design.NavigationStyle=="Shelf")) then return offset(step,41) end
	if window.horizontal then return offset(step, Dock.edge(window) == "Bottom" and 45 or 0) end
	return offset(Dock.edge(window) == "Right" and (window.wideRail or 60)-4 or 0, step)
end

-- Edge buttons appear only when another part of the strip is reachable.
-- Keep native wheel and touch scrolling, including the user's current offset.
local function overflow(window, horizontal)
	local ui,list=window.dockUI,window.sidebar
	local show=horizontal and list.Size.X.Offset>54 and list.CanvasSize.X.Offset>list.Size.X.Offset+1
	ui.overflow=show
	if show and not ui.nextTabs then
		local icon=require(script.Parent.Parent.Modules.Icons)
		local function update()
			local scale=window.scale.Scale
			local x=list.CanvasPosition.X
			local limit=(list.CanvasSize.X.Offset-list.Size.X.Offset)*scale
			ui.prevTabs.Visible=ui.overflow and list.Visible and x>1
			ui.nextTabs.Visible=ui.overflow and list.Visible and x<limit-1
		end
		function ui.stepTabs(direction)
			if not ui.overflow then return end
			local scale=window.scale.Scale
			local width=list.Size.X.Offset
			local limit=math.max(0,list.CanvasSize.X.Offset-width)
			local x=list.CanvasPosition.X/scale
			local step=math.max(24,width-52)
			local target=math.clamp(x+direction*step,0,limit)
			-- Align the first partly hidden item with the exposed edge.
			for _,row in ipairs(window.tabRows) do
				local item=row.button
				if not item.Visible then continue end
				local left=item.Position.X.Offset
				local right=left+item.Size.X.Offset
				if direction>0 and right>x+width-22 and left-22>x+4 then
					target=math.min(target,left-22)
					break
				elseif direction<0 and left<x+22 and right+22-width<x-4 then
					target=math.max(target,right+22-width)
				end
			end
			list.CanvasPosition=Vector2.new(math.round(target*scale),0)
			update()
		end
		local function arrow(name,direction)
			local button=window.UI:box(ui.tabs,name,0,0,22,26,"Control",5,"TextButton")
			button.ZIndex=5
			local glyph=icon(window.UI,button,"next","SecondaryTextColor")
			if direction<0 then glyph.Rotation=180 end
			window.UI:hover(button,button)
			button.Activated:Connect(function() ui.stepTabs(direction) end)
			return button
		end
		ui.prevTabs,ui.nextTabs=arrow("PreviousTabs",-1),arrow("NextTabs",1)
		ui.updateArrows=update
		list:GetPropertyChangedSignal("CanvasPosition"):Connect(update)
		list:GetPropertyChangedSignal("Visible"):Connect(update)
	end
	if ui.nextTabs then
		local x,y=list.Position.X.Offset,list.Position.Y.Offset
		local h=list.Size.Y.Offset
		for i,button in ipairs({ui.prevTabs,ui.nextTabs}) do
			button.Position=offset(x+(i==1 and 0 or list.Size.X.Offset-22),y+math.floor((h-26)/2))
		end
		ui.updateArrows()
	end
end

-- Scroll just enough to expose an off-screen selection. CanvasPosition is in
-- rendered pixels while the row offsets are measured before the window scale.
function Dock.reveal(window, list, button)
	if not button or not button.Visible then return end
	local horizontal = window.horizontal or (window.stackRail and list==window.rail) or (window.pageTabs and list==window.sidebar)
	if list==window.sidebar and PageTabs.selector(window) then horizontal=false end
	local axis = horizontal and "X" or "Y"
	local size = list.Size[axis].Offset
	if size <= 0 or list.CanvasSize[axis].Offset <= size then return end
	local scale = window.scale.Scale
	local start = button.Position[axis].Offset * scale
	local finish = start + button.Size[axis].Offset * scale
	local current = list.CanvasPosition[axis]
	local edge=horizontal and list==window.sidebar and window.dockUI.overflow and 22*scale or 0
	local limit=math.max(0,(list.CanvasSize[axis].Offset-size)*scale)
	local left=math.max(0,start-edge)
	local target=math.clamp(current,math.min(left,finish-size*scale+edge),left)
	target=math.clamp(target,0,limit)
	if target ~= current then
		list.CanvasPosition = horizontal and Vector2.new(target, 0) or Vector2.new(0, target)
	end
end

function Dock.list(window, keepIndicator)
	if not window.nav then return end
	local horizontal = window.horizontal
	local rail, list = window.rail, window.sidebar
	if window.stackRail then
		rail.ScrollBarThickness=2
		window.Theme:bind(rail,{ScrollBarImageColor3="Muted"})
	else rail.ScrollBarThickness=0 end
	local selector=PageTabs.selector(window)
	rail.ScrollingDirection, list.ScrollingDirection = axis(horizontal or window.stackRail), axis((horizontal or window.pageTabs) and not selector)
	list.ScrollBarThickness = selector and 2 or 0
	local inset, pitch = railSpacing(window)
	local grouped=window.groupedRail
	local nextY=6
	for i, entry in ipairs(window.nav) do
		local n = (i-1) * pitch
		local labelled=window.railPitch or window.wideRail
		local icons=not labelled or window.header.tabDisplay~="Text"
		local width=window.railPitch and (pitch-6) or window.wideRail and (window.wideRail-20) or 38
		entry.button.Size=offset(width,34)
		entry.button.Position = (horizontal or window.stackRail) and offset(8+n, 7) or offset(10, inset+n)
		if grouped then
			-- Keep category captions out of the tab index, hit tests and page IDs.
			if window.header.showCategories and entry.category and (#entry.category>0) and (i==1 or window.nav[i-1].category~=entry.category) then
				if not entry.caption then
					entry.caption=window.UI:text(rail,"Category",string.upper(entry.category),12,0,1,12,"Muted",false,10,nil,"Tab groups",true)
				end
				if i>1 then nextY+=10 end
				entry.caption.Position=offset(13,nextY)
				entry.caption.Size=offset(window.wideRail-24,12)
				nextY+=19
			end
			local indent=window.header.showIndent and entry.indent and 15 or 0
			width-=indent
			entry.button.Size=offset(width,34)
			entry.button.Position=offset(10+indent,nextY)
			nextY+=38
			if window.header.selectionFade and not entry.wash then
				entry.wash=window.UI:make("UIGradient",entry.button,{Name="SelectionFade",Transparency=NumberSequence.new(0,.36)})
			end
		end
		local nested = grouped and window.header.showIndent and entry.indent and window.styleMode=="Classic"
		if nested and not entry.branch then
			entry.branch=window.UI:box(rail,"Branch",0,0,1,21,"Inactive")
			window.UI:box(entry.branch,"Elbow",0,20,6,1,"Inactive")
		end
		if entry.branch then
			entry.branch.Visible=nested==true
			if nested then entry.branch.Position=offset(17,entry.button.Position.Y.Offset-3) end
		end
		if entry.wash then entry.wash.Enabled=grouped and window.header.selectionFade end
		if entry.caption then entry.caption.Visible=grouped and window.header.showCategories end
		if labelled and not entry.label then
			entry.label=window.UI:text(entry.button,"TabTitle",entry.name,0,0,1,34,"SecondaryTextColor",false,13,nil,"Tabs",true)
		end
		if entry.label then
			entry.label.Visible=labelled~=nil
			local start=icons and (28+window.header.tabIconGap) or 4
			entry.label.Position=offset(start,0)
			entry.label.Size=offset(math.max(1,width-start-(icons and 8 or 4)),34)
			entry.label.TextXAlignment=icons and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
			window.Theme:bind(entry.label,{TextColor3=entry.selected and "PrimaryTextColor" or "SecondaryTextColor"})
		end
		local iconPos=if labelled then offset(18,17) else UDim2.fromScale(.5,.5)
		entry.active.Position,entry.inactive.Position=iconPos,iconPos
		entry.active.Visible,entry.inactive.Visible=icons and entry.selected==true,icons and not entry.selected
	end
	local length = grouped and nextY+4 or #window.nav * pitch + inset
	if grouped then rail.ScrollBarThickness=2 window.Theme:bind(rail,{ScrollBarImageColor3="Muted"}) end
	rail.CanvasSize = (horizontal or window.stackRail) and offset(length, 0) or offset(0, length)
	local marker = window.indicator
	marker.Visible=not grouped
	marker.Size = (horizontal or window.stackRail) and offset(24, 3) or offset(3, 24)
	if not keepIndicator then marker.Position = Dock.indicator(window, window.activeIndex or 1) end
	horizontal=(horizontal or window.pageTabs) and not selector
	local opts=window.header
	-- Preserve a full button even with maximum padding on a compact screen.
	local fit=window.pageTabs and window.dockUI.subtabType==13
	-- All buttons reserve the same leading space, including inactive ones.
	local dot=window.pageTabs and window.dockUI.subtabType==9 and PageTabs.dotSlot(window) or 0
	local ui=window.dockUI
	local span=math.max(1,fit and ui.limit or list.Size.X.Offset)
	-- The rounded edge already consumes part of the requested padding.
	local inside=opts.tabPaddingX-(window.pageTabs and list.Position.X.Offset or 0)
	local insetX=math.min(inside,math.max(0,math.floor((span-140)/2)))
	local buttonHeight=math.max(26,math.floor((list.Size.Y.Offset-2)/2-opts.tabPaddingY)*2)
	local x, y = insetX, selector and 6 or 9
	local rows=window.tabRows or {}
	-- Decide against the complete, uncollapsed row. Basing the breakpoint on
	-- currently visible buttons would make a menu oscillate near the limit.
	local expanded=false
	if horizontal and opts.autoExpandGroups then
		for _,entry in ipairs(rows) do
			if entry.refresh then expanded=true break end
		end
	end
	if expanded then
		local needed,n=2*insetX,0
		for _,entry in ipairs(rows) do
			if not entry.refresh then
				local pad=entry.icon and (40+opts.subtabIconGap) or 20
				local measured=PageTabs.measure(window,entry,Dock.list)
				entry.expandedWidth=math.max(42,measured+pad+dot)
				needed+=entry.expandedWidth+(n>0 and opts.tabGap or 0)
				if needed>span then expanded=false break end
				n+=1
			end
		end
	end
	window.groupsInline=expanded
	window.appearanceInline=expanded and window.settingsIndex~=nil and window.activeIndex==window.settingsIndex
	local count,total,widest=0,0,0
	for _,entry in ipairs(rows) do
		-- Resolve group visibility once, before dividing up any free space.
		if entry.refresh then
			entry.inlineItems=expanded
			entry:refresh()
		end
		if horizontal and entry.button.Visible then
			local width=math.clamp(#entry.name*10+(entry.icon and 46 or entry.heading and 40 or 22),76,190)
			if expanded then
				width=entry.expandedWidth
			elseif fit or dot>0 or entry.icon or entry.refresh then
				local measured=PageTabs.measure(window,entry,Dock.list)
				local padding=(entry.icon and (27+opts.subtabIconGap) or 7)+(entry.refresh and 26 or 7)
				width=math.max(42,measured+padding+10+dot)
				if not fit then width=math.min(230,width) end
			end
			entry.naturalWidth=math.min(width,math.max(1,span-(fit and 2*insetX or 0)))
			count+=1
			total+=entry.naturalWidth
			widest=math.max(widest,entry.naturalWidth)
		end
	end
	-- Fit the holder and grip together, preserving the leading margin and
	-- the original available width when the next page has longer labels.
	if fit then
		span=math.min(span,math.max(1,total+2*insetX+math.max(0,count-1)*opts.tabGap))
		list.Size=offset(span,list.Size.Y.Offset)
		local grip=ui.subtabGrip
		local extra=window.dockLocked and 0 or grip.Size.X.Offset
		local safe=list.Position.X.Offset
		ui.tabs.Size=offset(span+2*safe+extra,ui.tabs.Size.Y.Offset)
		local shift=PageTabs.align(opts.tabAlign,ui.fitWidth-ui.tabs.Size.X.Offset)
		ui.tabs.Position=offset(ui.fitX+shift,ui.tabs.Position.Y.Offset)
		grip.Position=offset(safe+span,grip.Position.Y.Offset)
	end
	-- Balance short page rows. Long lists retain readable widths and scroll.
	local usable=span-2*insetX-math.max(0,count-1)*opts.tabGap
	local stretch=window.pageTabs and not fit and not expanded and opts.tabAlign=="Auto"
	if window.pageTabs and horizontal and not stretch then x+=PageTabs.align(opts.tabAlign,usable-total) end
	local equal=stretch and usable>=widest*count
	local remaining=stretch and math.max(0,usable-(equal and 0 or total)) or 0
	for _,entry in ipairs(rows) do
		local row, label, heading = entry.button, entry.label, entry.heading
		if not entry.refresh then PageTabs.row(window,row,label,entry.active,heading) end
		if not row.Visible then continue end
		label.TextXAlignment = horizontal and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
		local pad = horizontal and 7 or (heading and 0 or 8)
		local reserve = entry.refresh and (horizontal and 26 or 17) or pad
		pad+=dot
		if entry.icon then
			pad=26+opts.subtabIconGap
			label.TextXAlignment=Enum.TextXAlignment.Left
		end
		label.Position = offset(pad, 0)
		label.Size = UDim2.new(1, -pad - reserve, 1, 0)
		if horizontal then
			local share=math.floor(remaining/count)
			local width=(equal and 0 or entry.naturalWidth)+share
			remaining-=share
			count-=1
			row.Position = offset(x, math.max(0,math.floor((list.Size.Y.Offset-2-buttonHeight)/2)))
			row.Size = offset(math.min(width,span),buttonHeight)
			if entry.icon then
				-- Center the icon and text as a pair. Extra width belongs on the
				-- outside, even when the row is stretched to fill its holder.
				local room=row.Size.X.Offset
				local pair=20+opts.subtabIconGap+entry.measure.width
				local start=dot+math.max(4,math.floor((room-pair-dot)/2))
				entry.icon.Position=UDim2.new(0,start+10,.5,0)
				local textStart=start+20+opts.subtabIconGap
				label.Position=offset(textStart,0)
				label.Size=UDim2.new(0,math.max(1,room-textStart-4),1,0)
			end
			if window.pageTabs and (dot>0 or ui.subtabType>=14) then PageTabs.placeMark(window,entry) end
			x += row.Size.X.Offset + opts.tabGap
		else
			if entry.icon then entry.icon.Position=offset(16,17) end
			local inset = heading and 14 or selector and 6 or 10
			row.Position = offset(inset, y)
			row.Size = UDim2.new(1, heading and -22 or selector and -12 or -21, 0, heading and 22 or 34)
			y += heading and 26 or selector and 36 or 44
		end
	end
	list.CanvasSize = horizontal and offset(math.max(0,x-opts.tabGap+insetX), 0) or offset(0, y+(selector and 5 or 0))
	overflow(window,horizontal)
	if selector then PageTabs.fitSelector(window) end
	PageTabs.transition(window,rows,horizontal,selector,expanded)
	if not keepIndicator and window.activeIndex then
		Dock.reveal(window, rail, window.nav[window.activeIndex].button)
		local row = window.selectedRow
		if row then Dock.reveal(window, list, row.button.Visible and row.button or row.header and row.header.button) end
	end
end

local function floatPosition(window, w, h)
	local viewport = window.viewport.AbsoluteSize
	local root, scale = window.root, window.scale.Scale
	local maxX, maxY = math.max(0, viewport.X/scale-w), math.max(0, viewport.Y/scale-h)
	local position = root.Position
	return math.round(maxX * window.floatX - position.X.Offset / scale),
		math.round(maxY * window.floatY - position.Y.Offset / scale)
end

function Dock.layout(window, width, height, reveal)
	local d, ui = window.dock, window.dockUI
	local edge = Dock.edge(window)
	if window.narrow or window.short then d = edge end
	if window.layoutPolicy.centerWithDock and d == "Outside" and edge == "Left"
		and window.viewport.AbsoluteSize.X < (width + window.tabSizeX + 82) * window.scale.Scale then
		d = edge
	end
	local minimal = window.layoutPolicy.compact
	local direct=window.directTab==true
	if direct or (minimal and window.singlePage) then
		reveal = 0
		window.split.Visible = false
	end
	window.menu.Visible = not direct and not (minimal and window.singlePage)
	ui.tabs.Visible=not direct
	local horizontal = edge == "Top" or edge == "Bottom"
	local outside, right, bottom = d == "Outside", edge == "Right", edge == "Bottom"
	local tabHeight = window.narrow and math.min(48, window.tabHeight) or window.tabHeight
	local inline=not direct and window.header.subtabs=="Page header"
	local inPage=not direct and (inline or window.header.subtabs=="Page")
	window.inlineTabs=inline
	window.inlineCaptionWidth=nil
	local pageChanged=window.pageTabs~=inPage
	window.pageTabs=inPage
	local visible = inPage and 0 or math.round((horizontal and tabHeight or window.tabSizeX) * reveal)
	-- Share a column between the main icons and grouped pages. Fall back to
	-- the normal rail while folded, detached, or short on vertical space.
	local mode=window.design.NavigationStyle
	local desktop=not direct and not inPage and not window.short and not window.narrow and not outside
	local cross=desktop and ((mode=="Crossbar" and edge=="Left") or (mode=="Shelf" and edge=="Right"))
	local ribbon=(desktop or (direct and window.header.subtabs=="Dock" and not outside and not window.short and not window.narrow)) and mode=="Ribbon" and edge=="Top" and width>=500
	local ends=desktop and mode=="Bookends" and edge=="Left"
	local stack = not direct and not inPage and mode=="Frost" and not horizontal and not outside
		and reveal>=.999 and height>=358
	local shape=if cross or ribbon or ends or stack then mode else "Standard"
	local subtabType=inPage and window.header.subtabType or 0
	if not inPage and window.selectorPanel then Popup.close(window,1,true) end
	local changed=ui.subtabType~=subtabType or pageChanged or shape~=window.dockShape or ui.direct~=direct
	ui.direct=direct
	window.dockShape=shape
	window.stackRail=stack or cross
	-- Expand labelled rails only when there is room. Detached and compact
	-- layouts retain the original icon hit targets and drag geometry.
	local display=window.header.tabDisplay
	local labelled=display~="Icons" and not outside and not window.short and not window.narrow
	local titleRail=window.header.titlePlacement=="Tab holder" and window.header.title~="" and not outside and not window.narrow and not window.short
	local groupRail=display=="Grouped" and labelled and not horizontal and not stack and not cross and not ends and width>=530
	local primaryOnly=direct and mode=="Bookends" and window.header.subtabs=="Dock"
	local wide=groupRail or ((labelled or titleRail) and not horizontal and not stack and not cross and not ends and not primaryOnly and (inPage or direct) and width>=530)
	changed=changed or window.groupedRail~=groupRail
	window.groupedRail=groupRail
	local options=window.header
	local footer=options.showFooter and (options.showFooterIcon or options.showFooterText)
	if groupRail then
		changed=changed or ui.categories~=options.showCategories or ui.indent~=options.showIndent or ui.fade~=options.selectionFade
		ui.categories,ui.indent,ui.fade=options.showCategories,options.showIndent,options.selectionFade
	end
	local heightMode=window.header.sidebarHeight
	local railRatio=heightMode~="Standard" and (window.layoutPolicy.railRatio or (heightMode=="Full height" and .2125 or nil)) or nil
	local toolbar=groupRail and railRatio~=nil and edge=="Left" and (inline or direct) and window.header.titlePlacement=="Tab holder"
		and window.header.title~="" and window.header.format=="Hidden" and height>=360
	local railWidth=if toolbar then math.clamp(math.round(width*railRatio),155,194) elseif groupRail then math.clamp(math.floor(width*.22),155,195) elseif wide then math.clamp(math.floor(width*.21),136,176) else 60
	-- Keep the requested width through compact fallback, without squeezing
	-- the page or its separate docked list below a usable width.
	local preferred=window.header.sidebarWidth
	local displayed=preferred~=0 and preferred or groupRail and railWidth or 170
	if groupRail then railWidth=math.min(displayed,math.max(140,width-visible-274)) end
	local editor=window.sidebarWidthEditor
	if editor and editor.value~=displayed then editor:set(displayed,true) end
	local labelRow=labelled and (horizontal or cross) and not ribbon
	local maxPitch=display=="Text" and 110 or 138
	local count=math.max(1,#(window.nav or {}))
	local pitch=if labelRow then math.clamp(math.floor((width-116)/count),maxPitch-18,maxPitch) else nil
	changed=changed or ui.display~=display or window.railPitch~=pitch or window.wideRail~=(wide and railWidth or nil)
	ui.display=display
	window.wideRail=wide and railWidth or nil
	window.railPitch=pitch
	local extent = (horizontal and 48 or stack and 0 or railWidth) + visible
	local top=window.header.showTopBar and 38 or 0
	local x, y, w, h = 0, top, width, height - top
	local sx, sy = right and width-extent or 0, top
	local rail, tabs, list, menu = window.rail, ui.tabs, window.sidebar, window.menu
	-- The optional docked identity and the full-height sidebar share the same
	-- preferences. Reserve space only for the blocks actually being rendered.
	local brandHeight,accountHeight=0,0
	if window.identity then
		local docked=not horizontal and not inPage and not direct
		window.identity.Visible=docked and window.hasBrand and options.showBadge
		window.account.Visible=docked and window.hasAccount and footer
		if window.identity.Visible then brandHeight=53 end
		if window.account.Visible then
			accountHeight=52
			local account=window.account
			account.Dot.Visible=options.showFooterIcon
			account.User.Visible,account.Subtitle.Visible=options.showFooterText,options.showFooterText
			local labelX=options.showFooterIcon and 25 or 8
			account.User.Position,account.Subtitle.Position=offset(labelX,5),offset(labelX,26)
			account.User.Size,account.Subtitle.Size=UDim2.new(1,-labelX-6,0,24),UDim2.new(1,-labelX-6,0,17)
		end
	end
	ui.surface.Active = outside
	ui.shadow.Enabled = outside and window.Theme.Shadows
	local corner = ui.corner
	local flat, curve = UDim.new(0,0), UDim.new(0,window.design.WindowRadius or window.design.CornerRadius or 12)
	corner.TopLeftRadius=(outside or (top==0 and not bottom and not right)) and curve or flat
	corner.TopRightRadius=(outside or (top==0 and not bottom and (right or horizontal))) and curve or flat
	corner.BottomLeftRadius = (outside or bottom or edge=="Left") and curve or flat
	corner.BottomRightRadius = (outside or bottom or right) and curve or flat
	local split, grip = window.split, window.splitGrip
	if horizontal then
		local span = width
		sy = bottom and height-extent or top
		if outside then
			span = math.min(714,width)
			sx,sy = floatPosition(window,span,extent)
		else
			sx = 0
			y,h = bottom and top or top+extent, h-extent
		end
		local ry = bottom and sy+visible or sy
		local ty = bottom and sy or sy+48
		ui.surface.Position, ui.surface.Size = offset(sx,sy), offset(span,extent)
		rail.Position, rail.Size = offset(sx,ry), offset(span-(window.dockLocked and 63 or 108),48)
		ui.drag.Position, menu.Position = offset(sx+span-100,ry+7), offset(sx+span-55,ry+7)
		tabs.Position, tabs.Size = offset(sx,ty), offset(span,visible)
		list.Position, list.Size = offset(0,bottom and 0 or visible-tabHeight), offset(span,tabHeight)
		ui.railLine.Position, ui.railLine.Size = offset(sx,bottom and ry or ry+47), offset(span,1)
		local boundary = bottom and sy or sy+extent
		ui.line.Position, ui.line.Size = offset(sx,boundary), offset(span,1)
		split.Position, split.Size = offset(sx,boundary-(outside and (bottom and 1 or 13) or 7)), offset(span,14)
		grip.Position, grip.Size = UDim2.new(0.5,-15,0,5),offset(30,3)
	else
		local barHeight = h
		if outside then
			barHeight = math.min(580, h)
			sx, sy = floatPosition(window, extent, barHeight)
		else
			x, w = right and 0 or extent, width-extent
		end
		local rx = right and sx+visible or sx
		local tx = right and sx or sx+railWidth
		ui.surface.Position, ui.surface.Size = offset(sx,sy), offset(extent,barHeight)
		rail.Position, rail.Size = offset(rx,sy), offset(railWidth-1,barHeight-(window.dockLocked and 54 or 94))
		ui.drag.Position, menu.Position = offset(rx+10,sy+barHeight-86), offset(rx+10,sy+barHeight-46)
		if wide then
			ui.drag.Position,menu.Position=offset(rx+10,sy+barHeight-46),offset(rx+railWidth-49,sy+barHeight-46)
			rail.Size=offset(railWidth-1,barHeight-54)
		end
		tabs.Position, tabs.Size = offset(tx,sy), offset(visible,barHeight-12)
		local start=brandHeight
		local finish=accountHeight
		list.Position,list.Size=offset(right and 0 or visible-window.tabSizeX,start),offset(window.tabSizeX,barHeight-12-start-finish)
		if window.identity then
			window.identity.Size=offset(visible,52)
			window.account.Position,window.account.Size=offset(0,barHeight-64),offset(visible,52)
		end
		ui.railLine.Position, ui.railLine.Size = offset(right and rx or rx+railWidth-1,sy), offset(1,barHeight)
		local edge = right and sx or sx+extent
		ui.line.Position, ui.line.Size = offset(edge,sy), offset(1,barHeight)
		split.Position, split.Size = offset(edge-(outside and (right and 1 or 13) or 7),sy), offset(14,barHeight)
		grip.Position, grip.Size = UDim2.new(0,5,0.5,-15), offset(3,30)
	end
	-- A toolbar shares the top row with page tabs, or occupies a different
	-- edge to the page list. Keep tab, icon and selection objects alive.
	if ribbon then
		local rowHeight=48
		local tools=window.dockLocked and 63 or 108
		local total=width-tools
		local splitX=math.min(math.floor(total*.45),math.max(92,#(window.nav or {})*44+12))
		local tabsWidth=math.round((total-splitX)*reveal)
		local barWidth=total-tabsWidth
		y,h=top+rowHeight,height-top-rowHeight
		ui.surface.Size=offset(width,rowHeight)
		rail.Size=offset(barWidth,rowHeight)
		tabs.Position,tabs.Size=offset(barWidth,top),offset(tabsWidth,rowHeight)
		list.Position,list.Size=offset(0,0),offset(tabsWidth,rowHeight)
		ui.railLine.Position,ui.railLine.Size=offset(barWidth,top+4),offset(1,40)
		ui.line.Position=offset(0,y)
		split.Visible=false
	elseif cross then
		local lower=mode=="Shelf"
		local by=lower and height-48 or top
		local tx=lower and width-visible or 0
		x,y,w,h=lower and 0 or visible,lower and top or top+48,width-visible,height-top-48
		ui.surface.Position,ui.surface.Size=offset(0,top),offset(width,height-top)
		rail.Position,rail.Size=offset(0,by),offset(width-(window.dockLocked and 63 or 108),48)
		ui.drag.Position,menu.Position=offset(width-100,by+7),offset(width-55,by+7)
		tabs.Position,tabs.Size=offset(tx,y),offset(visible,h-8)
		local start,finish=brandHeight,accountHeight
		list.Position,list.Size=offset(lower and 0 or visible-window.tabSizeX,start),offset(window.tabSizeX,math.max(1,h-start-finish-8))
		if window.account then window.account.Position=offset(0,h-60) end
		ui.railLine.Position,ui.railLine.Size=offset(0,lower and by or by+47),offset(width,1)
		ui.line.Position,ui.line.Size=offset(lower and tx or visible,y),offset(1,h)
		split.Position,split.Size=offset((lower and tx or visible)-7,y),offset(14,h)
	elseif ends then
		x=visible
		ui.surface.Size=offset(width,h)
		rail.Position=offset(width-59,sy)
		ui.drag.Position,menu.Position=offset(width-49,sy+h-86),offset(width-49,sy+h-46)
		tabs.Position=offset(0,sy)
		ui.railLine.Position,ui.line.Position=offset(width-60,sy),offset(visible,sy)
		split.Position=offset(visible-7,sy)
	end
	-- A tab with direct sections has no secondary list or collapse button.
	-- Reclaim the unused toolbar space without changing saved dock preferences.
	if direct then
		if horizontal then
			rail.Size=offset(ui.surface.Size.X.Offset-(window.dockLocked and 6 or 55),48)
			ui.drag.Position=offset(ui.surface.Position.X.Offset+ui.surface.Size.X.Offset-48,rail.Position.Y.Offset+7)
		else
			rail.Size=offset(railWidth-1,ui.surface.Size.Y.Offset-(window.dockLocked and 6 or 49))
			ui.drag.Position=offset(rail.Position.X.Offset+10,rail.Position.Y.Offset+ui.surface.Size.Y.Offset-45)
		end
	end
	-- The background panels fill the dock even when the item lists are clipped.
	ui.page.Position, ui.page.Size = offset(x, y), offset(w, h)
	ui.pageCorner.TopLeftRadius=(top==0 and y==0 and x==0) and curve or flat
	ui.pageCorner.TopRightRadius=(top==0 and y==0 and x+w==width) and curve or flat
	ui.pageCorner.BottomLeftRadius = (outside or right or edge == "Top") and curve or flat
	ui.pageCorner.BottomRightRadius = (outside or edge == "Left" or edge == "Top") and curve or flat
	local function band(frame, shape, isRail)
		local near = isRail ~= (right or bottom)
		local start = near and 0 or (isRail and visible or (horizontal and 48 or railWidth))
		local length = isRail and (horizontal and 48 or railWidth) or visible
		frame.Visible = length > 0
		frame.Position = horizontal and offset(0, start) or offset(start, 0)
		frame.Size = horizontal and UDim2.new(1,0,0,length) or UDim2.new(0,length,1,0)
		local first, last = near or visible == 0, not near or visible == 0
		shape.TopLeftRadius = first and corner.TopLeftRadius or flat
		shape.TopRightRadius = (horizontal and first or not horizontal and last) and corner.TopRightRadius or flat
		shape.BottomLeftRadius = (horizontal and last or not horizontal and first) and corner.BottomLeftRadius or flat
		shape.BottomRightRadius = last and corner.BottomRightRadius or flat
	end
	band(ui.rail, ui.railCorner, true)
	band(ui.secondary, ui.tabCorner, false)
	if ribbon then
		ui.rail.Position,ui.rail.Size=offset(0,0),rail.Size
		ui.secondary.Position,ui.secondary.Size=offset(rail.Size.X.Offset,0),offset(width-rail.Size.X.Offset,48)
	elseif cross then
		ui.rail.Position,ui.rail.Size=offset(0,rail.Position.Y.Offset-top),offset(width,48)
		ui.secondary.Position,ui.secondary.Size=offset(tabs.Position.X.Offset,y-top),offset(visible,h)
	elseif ends then
		ui.rail.Position,ui.secondary.Position=offset(width-60,0),offset(0,0)
	end
	if stack then
		ui.rail.Visible=false
		ui.secondary.Position,ui.secondary.Size=offset(0,0),UDim2.fromScale(1,1)
		rail.Position,rail.Size=offset(sx,sy),offset(visible,46)
		ui.railLine.Position,ui.railLine.Size=offset(sx+8,sy+46),offset(visible-16,1)
		tabs.Position,tabs.Size=offset(sx,sy+47),offset(visible,h-94)
		list.Position=offset(0,brandHeight)
		list.Size=offset(visible,math.max(0,h-94-brandHeight-accountHeight))
		if window.account then window.account.Position=offset(0,h-146) end
		ui.drag.Position,menu.Position=offset(sx+9,sy+h-43),offset(sx+visible-48,sy+h-43)
	end
	-- Detached panels use a single rounded outline, with no stray edge divider.
	ui.line.Visible = window.header.sidebarLine and not outside and visible > 0
	ui.outline.Enabled = outside
	ui.railLine.Visible = window.header.railLine and not outside
	SideToolbar.layout(window,ui,toolbar,width,height,railWidth,footer)
	if toolbar and top>0 then
		y,h=56,height-56
		ui.page.Position,ui.page.Size=offset(x,y),offset(w,h)
	end
	Header.positionTitle(window,ui,horizontal or cross,stack)
	local shortcuts=Header.compact(window,ui,x,y,w)
	list.Visible = visible > 0
	window.breadcrumb.Position=offset(x+13,y)
	window.pageFilterHost.Position,window.pageFilterHost.Size=offset(x+13,y),offset(math.max(1,w-25-shortcuts),37)
	window.pageCaptionVisible=not minimal and window.header.format~="Hidden"
	local header = (window.pageCaptionVisible or window.pageFilterOpen or shortcuts>0 or (inline and window.header.search)) and 37 or 10
	-- The caption, strip and filter share one row. On compact pages keep
	-- the navigation accessible and collapse the caption before the buttons.
	local inlineLeft,inlineWidth
	if toolbar and top>0 then
		-- A direct page or inline subtab row has no separate bottom margin.
		-- Leave room for card strokes even when the divider is switched off.
		header=(direct or inline) and math.clamp(window.design.PagePadding or window.layoutPolicy.margin or 12,8,16) or 0
		local left=window.header.configs and (window.profileButton.Size.X.Offset+20) or 11
		local rightPad=window.header.search and not window.railSearch and 48 or 11
		window.pageFilterHost.Position=offset(x+left,9)
		window.pageFilterHost.Size=offset(math.max(1,w-left-rightPad),37)
		inlineLeft,inlineWidth=left,math.max(1,w-left-rightPad-(window.header.search and 86 or 0))
		if inline and inlineWidth<226 then subtabType=12 end
		if subtabType~=12 and window.selectorPanel then Popup.close(window,1,true) end
	elseif inline then
		local controls=window.header.search and 86 or 0
		local room=math.max(1,w-25-controls-shortcuts)
		local caption=window.pageCaptionVisible and room>=315 and math.clamp(math.floor(room*.34),100,194) or 0
		window.inlineCaptionWidth=caption
		inlineLeft=13+(caption>0 and caption+10 or 0)
		inlineWidth=math.max(1,room-(inlineLeft-13))
		if inlineWidth<226 then subtabType=12 end
		if subtabType~=12 and window.selectorPanel then Popup.close(window,1,true) end
	elseif subtabType~=12 and window.selectorPanel then Popup.close(window,1,true) end
	if not direct and ui.subtabType~=subtabType then
		changed=true
		if not inPage and ui.subtabCorner then ui.subtabCorner:Destroy() ui.subtabCorner=nil end
		PageTabs.holder(window,ui,subtabType)
	end
	if inPage then
		split.Visible=false
		-- Keep separate requested and rendered insets. A temporary narrow
		-- viewport may compress the margins without changing the saved values.
		if not ui.subtabCorner then ui.subtabCorner=window.UI:make("UICorner",tabs,{Name="PageRadius"}) end
		ui.subtabCorner.CornerRadius=subtabType==7 and UDim.new(.5,0) or UDim.new(0,options.tabRadius)
		local maxWidth=math.max(0,w-140)
		local horizontalFit=math.min(1,maxWidth/math.max(1,options.tabLeft+options.tabRight))
		local left=math.floor(horizontalFit*options.tabLeft)
		local rightPad=math.floor(horizontalFit*options.tabRight)
		local room=math.max(0,h-header-96)
		local rowHeight=math.min(options.tabHeight,room)
		local verticalFit=math.min(1,(room-rowHeight)/math.max(1,options.tabTop+options.tabBottom))
		local above=math.floor(options.tabTop*verticalFit*reveal)
		local below=math.floor(options.tabBottom*verticalFit*reveal)
		local pageHeight=math.round(rowHeight*reveal)
		local available=math.max(1,w-left-rightPad)
		local tabWidth=math.min(available,math.max(212,math.round(available*options.tabWidthPercent/100)))
		local center=PageTabs.align(options.tabAlign=="Auto" and "Center" or options.tabAlign,available-tabWidth)
		tabs.Position,tabs.Size=offset(x+left+center,y+header+above),offset(tabWidth,pageHeight)
		if inline then
			-- Use a compact height here. The saved standalone margins and
			-- dimensions are retained when the row moves back to Page.
			rowHeight=34
			pageHeight=math.round(rowHeight*reveal)
			tabWidth=inlineWidth
			local centerY=math.floor((37-pageHeight)/2)
			tabs.Position,tabs.Size=offset(x+inlineLeft,(toolbar and top>0 and 9 or y)+centerY),offset(tabWidth,pageHeight)
		end
		if subtabType==13 then
			ui.fitX,ui.fitWidth=inline and x+inlineLeft or x+left,inline and inlineWidth or available
		end
		local safe=math.min(10,options.tabPaddingX,math.ceil(options.tabRadius/2))
		list.Position,list.Size=offset(safe,0),offset(math.max(1,tabWidth-2*safe),rowHeight)
		list.Visible=pageHeight>0
		if not inline then header+=above+pageHeight+below elseif not toolbar or top==0 then header=math.max(header,pageHeight+6) end
	end
	window.content.Position, window.content.Size = offset(x+Policy.contentInset,y+header), offset(w-Policy.contentInset,h-header-12)
	SubtabDrag.layout(window,horizontal or inPage,reveal)
	PageTabs.selectorLayout(window)
	SideToolbar.finish(window,ui)
	if subtabType==13 then
		ui.limit=list.Size.X.Offset
		changed=true
	end
	window.horizontal = horizontal
	-- Recompute row bounds on live edits without resetting the scroll offset.
	local metricsChanged=ui.markScale~=window.scale.Scale or ui.dotGap~=options.subtabDotGap or ui.autoExpandGroups~=options.autoExpandGroups
		or ui.markAlign~=options.markAlign or ui.tabAlign~=options.tabAlign or ui.paddingX~=options.tabPaddingX or ui.paddingY~=options.tabPaddingY
		or ui.tabIconGap~=options.tabIconGap or ui.subtabIconGap~=options.subtabIconGap
		or ui.gap~=options.tabGap or (inPage and ui.safeInset~=list.Position.X.Offset) or ui.listWidth~=list.Size.X.Offset or ui.listHeight~=list.Size.Y.Offset
	ui.markScale,ui.dotGap,ui.autoExpandGroups=window.scale.Scale,options.subtabDotGap,options.autoExpandGroups
	ui.tabIconGap,ui.subtabIconGap=options.tabIconGap,options.subtabIconGap
	ui.tabAlign,ui.markAlign=options.tabAlign,options.markAlign
	ui.paddingX,ui.paddingY,ui.gap=options.tabPaddingX,options.tabPaddingY,options.tabGap
	ui.listWidth,ui.listHeight,ui.safeInset=list.Size.X.Offset,list.Size.Y.Offset,list.Position.X.Offset
	if metricsChanged or changed or ui.edge ~= edge or ui.last ~= d or ui.lastHeight ~= tabHeight or ui.short ~= window.short then
		ui.short = window.short
		if changed or ui.last ~= d or ui.edge ~= edge then rail.CanvasPosition, list.CanvasPosition = Vector2.zero, Vector2.zero end
		ui.edge = edge
		ui.last, ui.lastHeight = d, tabHeight
		Dock.list(window)
	end
end

function Dock.attach(window, ui, screen, options)
	window.dockUI, window.viewport = ui, screen
	window.dockLocked = options.dockLocked == true
	-- A pinned author layout stays pinned unless unlocking is explicitly offered.
	window.showDockLock = options.showDockLock == true or
		(options.showDockLock==nil and window.settingsTab and not window.dockLocked)
	window.dockEnforced = window.dockLocked and not window.showDockLock
	window.dock = table.find(Dock.positions,options.dock) and options.dock or window.layoutPolicy.dock
	window.floatX, window.floatY, window.tabHeight = 0.02, 0.5, 54
	window.floatSide = table.find(Dock.edges,options.floatSide) and options.floatSide or "Left"
	ui.dockTitle=window.UI:box(ui.surface,"DockTitle",0,0,0,0)
	ui.dockTitle.ZIndex=3
	ui.dockTitle.ClipsDescendants=true
	ui.dockTitle.Visible=false
	ui.corner = window.UI:make("UICorner",ui.surface)
	ui.railCorner = window.UI:make("UICorner",ui.rail)
	ui.tabCorner = window.UI:make("UICorner",ui.secondary)
	ui.pageCorner = window.UI:make("UICorner",ui.page,{CornerRadius = UDim.new(0,0)})
	local UI, root = window.UI, window.root
	ui.drag = UI:box(root, "DockHandle", 0, 0, 38, 34, "Control", 8, "TextButton")
	ui.drag.Visible = not window.dockLocked
	ui.outline = UI:outline(ui.surface)
	ui.shadow = UI:shadow(ui.surface, 8)
	-- The dock owns shadow visibility. Color and transparency stay theme-bound.
	window.Theme:unbind(ui.shadow, "Enabled")
	window.Theme:onChanged(function(key,value)
		if key == "Shadows" then ui.shadow.Enabled = window.dock == "Outside" and value end
	end)
	ui.surface.ZIndex = 5
	for _, item in ipairs({ui.tabs, ui.railLine, ui.line, ui.drag, window.rail, window.menu}) do item.ZIndex = 6 end
	window.Theme:bind(window.sidebar, {ScrollBarImageColor3 = "Muted"})
	UI:hover(ui.drag, ui.drag)
	for i = 0,5 do
		UI:box(ui.drag, "Dot", 15+(i%2)*6, 10+math.floor(i/2)*6, 3, 3, "SecondaryTextColor", 2)
	end

	SubtabDrag.attach(window,ui)
	local Hint = UI:box(root, "DockTarget", 0, 0, 0, 0, "TabOnColor", 9)
	Hint.Visible, Hint.ZIndex, Hint.BackgroundTransparency = false, 40, 0.27
	UI:outline(Hint, "PrimaryColor")
	local Tag = UI:text(Hint, "Placement", "", 0, 0, UI:span(), 30, "PrimaryTextColor", true, 13, nil, "Tabs", true)
	Tag.Position = UDim2.new(0,0,0.5,-15)
	function window:setDock(dock, fx, fy, floatSide)
		assert(table.find(Dock.positions,dock), "Unknown tab placement")
		if self.dockLocked then return false end
		local old, x, y, side = self.dock, self.floatX, self.floatY, self.floatSide
		Popup.close(self,1,true)
		if table.find(Dock.edges,floatSide) then
			self.floatSide = floatSide
		elseif dock=="Outside" and self.dock~="Outside" then
			self.floatSide = self.dock
			if not fx then
				self.floatX = self.dock=="Left" and 0.01 or self.dock=="Right" and 0.99 or 0.5
				self.floatY = self.dock=="Top" and 0.01 or self.dock=="Bottom" and 0.99 or 0.5
			end
		end
		self.dock = dock
		self.floatX, self.floatY = math.clamp(fx or self.floatX,0,1), math.clamp(fy or self.floatY,0,1)
		self.refreshDock()
		self:syncPickers("dock", dock)
		if old ~= dock or x ~= self.floatX or y ~= self.floatY or side ~= self.floatSide then self.SaveManager:changed() end
		return true
	end

	local pending
	UI:drag(window,ui.drag,function(p,origin)
		local dx,dy = p.X-origin.X,p.Y-origin.Y
		if not pending and math.abs(dx)+math.abs(dy)<5 then return end
		local scale = window.scale.Scale
		local x,y = (p.X-root.AbsolutePosition.X)/scale, (p.Y-root.AbsolutePosition.Y)/scale
		local w,h = window.sizeX,window.sizeY
		local side
		if window.narrow then
			side = y < h/2 and "Top" or "Bottom"
		elseif window.short then
			side = x < w/2 and "Left" or "Right"
		elseif x<0 or x>w or y<0 or y>h then
			side = "Outside"
		elseif math.min(x,w-x)/w < math.min(y,h-y)/h then
			side = x<w/2 and "Left" or "Right"
		else
			side = y<h/2 and "Top" or "Bottom"
		end
		local width = 60+((window.collapsed or window.directTab or window.pageTabs) and 0 or window.tabSizeX)
		local height = 48+((window.collapsed or window.directTab or window.pageTabs) and 0 or window.tabHeight)
		pending = {side}
		local top=window.header.showTopBar and 38 or 0
		if side=="Outside" then
			local ax,ay = math.max(-x,x-w),math.max(-y,y-h)
			local horizontal = ay>ax
			local edge = horizontal and (y<0 and "Top" or "Bottom") or (x<0 and "Left" or "Right")
			local sw, sh = horizontal and math.min(714,w) or width, horizontal and height or math.min(580,h-top)
			local point = (Vector2.new(p.X,p.Y)-screen.AbsolutePosition)/scale
			local freeX, freeY = math.max(1,screen.AbsoluteSize.X/scale-sw),math.max(1,screen.AbsoluteSize.Y/scale-sh)
			local px = point.X-(horizontal and sw-81 or edge=="Right" and sw-30 or 30)
			local py = point.Y-(horizontal and (edge=="Bottom" and sh-24 or 24) or sh-69)
			local ax0,ay0 = root.Position.X.Offset/scale,root.Position.Y.Offset/scale
			if edge=="Left" then px=math.min(px,ax0-sw-8)
			elseif edge=="Right" then px=math.max(px,ax0+w+8)
			elseif edge=="Top" then py=math.min(py,ay0-sh-8)
			else py=math.max(py,ay0+h+8) end
			px,py=math.clamp(px,0,freeX),math.clamp(py,0,freeY)
			pending[2],pending[3],pending[4] = px/freeX,py/freeY,edge
			Hint.Position, Hint.Size = offset(px-ax0,py-ay0),offset(sw,sh)
			side = "Outside · " .. edge
		elseif side=="Left" or side=="Right" then
			Hint.Position,Hint.Size = offset(side=="Left" and 0 or w-width,top),offset(width,h-top)
		else
			Hint.Position,Hint.Size = offset(0,side=="Top" and top or h-height),offset(w,height)
		end
		Tag.Text,Hint.Visible = side,true
	end,function() return not window.dockLocked end,function()
		Hint.Visible = false
		local target = pending
		pending = nil
		if target then window:setDock(table.unpack(target)) end
	end)
	-- A script can pin a dock. A player preference restores with the saved
	-- placement only when the developer has actually exposed a switch.
	function window:hasDockLockChoice()
		return self.showDockLock or (self.pickers.dockLocked ~= nil and #self.pickers.dockLocked > 0)
	end
	function window:setDockLocked(locked)
		Validate.expect(type(locked) == "boolean", "setDockLocked", "expected a boolean")
		self.dockEnforced = locked
		self:chooseDockLock(locked, true)
	end
	function window:chooseDockLock(locked, scripted)
		if not scripted then self.dockEnforced = false end
		if self.dockLocked == locked then return end
		if locked then
			self:cancelDockDrag()
			Popup.close(self, 1, true)
		end
		self.dockLocked, ui.drag.Visible = locked, not locked
		for _, picker in ipairs(self.pickers.dock or {}) do picker:setDockReadOnly(locked) end
		local placement=self.headerControls and self.headerControls.subtabs
		if placement then placement:setDockReadOnly(locked) end
		self:syncPickers("dockLocked", locked)
		if not scripted and self:hasDockLockChoice() then self.SaveManager:changed() end
		self.refreshDock()
		Dock.list(self)
	end
	function window:cancelDockDrag()
		if self.drag and (self.drag.object == ui.drag or self.drag.object == ui.subtabGrip) then
			pending = nil
			self:stopDrag()
			return true
		end
	end
end

return Dock
