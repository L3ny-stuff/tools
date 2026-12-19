-- Layout state is kept separate from the declaration lists. Search, lazy page
-- rollback and control IDs must not change when the user moves a section.
local ViewState=require(script.Parent.ViewState)
local Dock={}
local off=UDim2.fromOffset
local function finite(v) return type(v)=="number" and math.abs(v)<math.huge end
function Dock.columns(view)
	if not view.dockSections then return view.columns end
	if view.arranged then return view.arranged end
	local result={{},{}}
	for side,column in ipairs(view.columns) do
		for _,s in ipairs(column) do
			table.insert(result[s.dockSide or side],s)
		end
	end
	for _,column in ipairs(result) do
		table.sort(column,function(a,b)
			if not a.grip or not b.grip then
				if a.grip then return false end
				if b.grip then return true end
				return a.declaredIndex<b.declaredIndex
			end
			if a.dockOrder==b.dockOrder then return a.id>b.id end
			return a.dockOrder>b.dockOrder
		end)
		-- Fixed sections fill the unclaimed positions in declaration order.
		local movable={}
		while column[#column] and column[#column].grip do table.insert(movable,table.remove(column)) end
		for _,s in ipairs(movable) do table.insert(column,math.min(s.dockOrder,#column+1),s) end
	end
	view.arranged=result
	return result
end
local function apply(s,value)
	s.dockSide=value and value.side or s.declaredSide
	s.dockOrder=value and value.order or s.declaredIndex
	s.floating=value and value.x and Vector2.new(value.x,value.y) or nil
	s.dockPage.arranged=nil
	if not s.floating then
		s.root.Parent=s.dockPage.root
		if s.floatPane then s.floatPane.Visible=false end
	end
end
local function read(s)
	return {side=s.dockSide,order=s.dockOrder,x=s.floating and s.floating.X,y=s.floating and s.floating.Y}
end
-- Unchanged positions are implicit. Only store a customized order or float.
local function preference(s)
	if s.floating or s.dockSide~=s.declaredSide or s.dockOrder~=s.declaredIndex then return read(s) end
end

-- Motion previews recycle their GuiObjects. Preserve the position before
-- Destroying disconnects the live preference, including same-frame rebuilds.
function Dock.retire(w,s)
	if not s.grip then return end
	local state=w.viewState
	local entry=state.live.sectionDock[s.id]
	if entry then
		state.pending.sectionDock[s.id]=entry.read()
		state.live.sectionDock[s.id]=nil
	end
	w.dockCards[s.id]=nil
	s.dockPage.arranged=nil
end
local function notify(s)
	local w=s.window
	if w.active==s.dockPage then w:layout() end
	if not w.restoring then w.SaveManager:changed() end
end
local function place(s,side,index)
	local view=s.dockPage
	side=if side=="Left" then 1 elseif side=="Right" then 2 else side
	assert(side==1 or side==2,"Use Left or Right")
	local cols=Dock.columns(view)
	local n=#cols[side]+(s.dockSide==side and 0 or 1)
	index=index or n
	assert(finite(index) and index%1==0 and index>=1 and index<=n,"Invalid section index")
	local list=cols[s.dockSide]
	table.remove(list,assert(table.find(list,s)))
	table.insert(cols[side],index,s)
	for i,col in ipairs(cols) do
		for j,card in ipairs(col) do card.dockSide=i card.dockOrder=j end
	end
	apply(s,{side=side,order=index})
	notify(s)
end
function Dock.layoutFloat(s,query,width)
	local w=s.window
	local pane=s.floatPane
	if not pane then
		pane=w.UI:box(w.root,"FloatingSection",0,0,0,0,"Section",8,"ScrollingFrame")
		pane.ZIndex=8 pane.Active=true pane.ScrollBarThickness=3 pane.ClipsDescendants=true
		w.UI:outline(pane,"Divider")
		s.floatPane=pane
	end
	s.root.Parent=pane
	local scale=w.scale.Scale
	local viewport=w.root.Parent
	local space=viewport.AbsoluteSize/scale
	local width=math.min(math.clamp(width,236,370),math.max(1,space.X-12))
	local height=s:layout(query,width-6)
	s.root.Position=off(3,2)
	local h=math.min(height+5,math.max(1,space.Y-12))
	local origin=(viewport.AbsolutePosition-w.root.AbsolutePosition)/scale
	pane.Position=off(origin.X+(space.X-width)*s.floating.X,origin.Y+(space.Y-h)*s.floating.Y)
	pane.Size=off(width,h) pane.CanvasSize=off(0,height+5)
	pane.Visible=height>0 and w.active==s.dockPage
end
function Dock.begin(w)
	if not w.dockCards then return end
	for _,s in pairs(w.dockCards) do
		if s.floatPane and (s.dockPage~=w.active or not s.floating) then s.floatPane.Visible=false end
	end
end
function Dock.setLocked(w,locked)
	assert(type(locked)=="boolean","Expected a boolean")
	if w.drag and w.drag.section then w:stopDrag(false) end
	w.sectionsLocked=locked
	for _,s in pairs(w.dockCards or {}) do s.grip.Visible=not locked end
	if w.sectionLockControl then w.sectionLockControl:set(locked,true) end
	if w.mounted then w.SaveManager:changed() end
end
function Dock.reset(w)
	for _,s in pairs(w.dockCards or {}) do apply(s,nil) end
	table.clear(w.viewState.pending.sectionDock)
	w:layout() w.SaveManager:changed()
end
local function target(s,point)
	local w=s.window
	local view=s.dockPage
	local content=w.content
	local p=Vector2.new(point.X,point.Y)-content.AbsolutePosition
	local size=content.AbsoluteSize
	if p.X<0 or p.Y<0 or p.X>size.X or p.Y>size.Y then return end
	local geo=view.dockGeometry
	local scale=w.scale.Scale
	local side=geo.second and p.X/scale>=geo.margin+geo.first+geo.gap/2 and 2 or 1
	local row,y=1,content.AbsolutePosition.Y+2
	local cols=Dock.columns(view)
	for i,card in ipairs(cols[side]) do
		local obj=card.root
		if card~=s and not card.floating and obj.Visible then
			if point.Y<obj.AbsolutePosition.Y+obj.AbsoluteSize.Y/2 then
				y=obj.AbsolutePosition.Y-geo.gap*scale*.5
				break
			end
			row=i+1 y=obj.AbsolutePosition.Y+obj.AbsoluteSize.Y+geo.gap*scale*.5
		end
	end
	if side==s.dockSide and row>table.find(cols[side],s) then row-=1 end
	return side,row,math.clamp(y,content.AbsolutePosition.Y+1,content.AbsolutePosition.Y+size.Y-1)
end
function Dock.attach(w,page,s,config,side)
	s.declaredSide=side s.declaredIndex=#page.columns[side]
	page.arranged=nil
	if config.dockable==false or (not w.sectionDocking and config.dockable~=true) then return end
	assert(type(s.id)=="string" and #s.id<=512 and not (w.dockCards and w.dockCards[s.id]),"Provide a unique, stable ID for each movable section")
	page.dockSections=true s.dockPage=page
	w.dockCards=w.dockCards or {} w.dockCards[s.id]=s
	s.dock=place
	function s:float(x,y)
		assert(finite(x) and finite(y),"Expected normalized viewport coordinates")
		self.floating=Vector2.new(math.clamp(x,0,1),math.clamp(y,0,1))
		notify(self)
	end
	function s:placement() return read(self) end
	function s:resetDock() place(self,self.declaredSide,math.min(self.declaredIndex,#Dock.columns(page)[self.declaredSide]+(self.dockSide==self.declaredSide and 0 or 1))) end
	local function detach()
		if w.dockCards[s.id]==s then w.dockCards[s.id]=nil end
		if s.floatPane then s.floatPane:Destroy() end
		page.arranged=nil
	end
	s.root.Destroying:Connect(detach)
	if w.pageBuild then table.insert(w.pageBuild.undo,detach) end
	apply(s,nil)
	if config.save~=false then
		ViewState.bind(w,"sectionDock",s.id,s.root,function() return preference(s) end,function(value) apply(s,value) end)
	end
	local ui=w.UI
	local grip=ui:box(s.root,"MoveSection",ui:span(27),4,24,24,nil,nil,"TextButton")
	grip.ZIndex=10 grip.Visible=not w.sectionsLocked s.grip=grip
	if s.tabStrip then
		s.tabStrip.root.Size-=UDim2.fromOffset(26,0)
	elseif s.tabViews then
		for _,tab in pairs(s.tabViews) do
			local button=tab.button
			local pos,size=button.Position,button.Size
			button.Position=UDim2.new(pos.X.Scale,pos.X.Offset-26*pos.X.Scale,0,pos.Y.Offset)
			button.Size=UDim2.new(size.X.Scale,size.X.Offset-26*size.X.Scale,0,size.Y.Offset)
		end
	else
		local clip=s.title.Parent
		clip.Size=clip.Size-UDim2.fromOffset(22,0)
	end
	for i=0,5 do ui:box(grip,"Dot",8+5*(i%2),6+5*math.floor(i/2),3,3,"Muted",2) end
	local ghost,sideAt,indexAt,position
	ui:drag(w,grip,function(p,start)
		w.drag.section=s
		if (p-start).Magnitude<4 and not ghost then return end
		if not ghost then
			ghost=ui:box(w.root,"SectionDrop",0,0,0,0,"PrimaryColor",3)
			ghost.ZIndex=45
		end
		local y
		sideAt,indexAt,y=target(s,p)
		position=Vector2.new(p.X,p.Y)
		local root=w.root.AbsolutePosition
		local scale=w.scale.Scale
		if sideAt then
			local geo=page.dockGeometry
			local x=geo.margin+(sideAt==2 and geo.first+geo.gap or 0)
			ghost.Position=off((w.content.AbsolutePosition.X-root.X)/scale+x,(y-root.Y)/scale)
			ghost.Size=off(sideAt==1 and geo.first or geo.second,3)
			ghost.BackgroundTransparency=0
		else
			ghost.Position=off((p.X-root.X)/scale-130,(p.Y-root.Y)/scale-12)
			ghost.Size=off(146,24) ghost.BackgroundTransparency=.45
		end
	end,function() return not w.sectionsLocked and w.active==page end,function(release)
		if not ghost then return end
		ghost:Destroy() ghost=nil
		if not release or w.active~=page or w.sectionsLocked then return end
		if sideAt then place(s,sideAt,indexAt) else
			local screen=w.root.Parent
			local pos=position-screen.AbsolutePosition
			local scale=w.scale.Scale
			local width=math.clamp(page.dockGeometry.first,236,370)*scale
			s:float((pos.X-width+15*scale)/math.max(1,screen.AbsoluteSize.X-width),(pos.Y-14*scale)/math.max(1,screen.AbsoluteSize.Y-s.root.AbsoluteSize.Y-5*scale))
		end
	end)
	grip.MouseButton2Click:Connect(function() if not w.sectionsLocked then s:resetDock() end end)
end
return Dock
