-- Subtabs can move independently of the icon rail. Only the grip captures
-- input, so scrolling and selecting items remain native to the list.
local Popup=require(script.Parent.Popup)
local Drag={}
local offset=UDim2.fromOffset
local gripWidth,gripHeight=24,22

function Drag.layout(w,horizontal,reveal)
	local ui,list=w.dockUI,w.sidebar
	local grip=ui.subtabGrip
	grip.Visible=not w.dockLocked and reveal>=.999 and list.Visible
	if w.dockLocked or not list.Visible then return end
	local x,y=list.Position.X.Offset,list.Position.Y.Offset
	local width,height=list.Size.X.Offset,list.Size.Y.Offset
	if horizontal then
		local span=math.max(1,width-gripWidth)
		list.Size=offset(span,height)
		grip.Size=offset(gripWidth,math.min(30,height))
		grip.Position=offset(x+span,y+math.floor((height-grip.Size.Y.Offset)/2))
	else
		grip.Size=offset(math.min(width,52),gripHeight)
		grip.Position=offset(x+math.floor((width-grip.Size.X.Offset)/2),y)
		list.Position=offset(x,y+gripHeight)
		list.Size=offset(width,math.max(1,height-gripHeight))
	end
	ui.gripDots.Rotation=horizontal and 0 or 90
end

local function inside(frame,p)
	local a,b=frame.AbsolutePosition,frame.AbsoluteSize
	return p.X>=a.X and p.Y>=a.Y and p.X<a.X+b.X and p.Y<a.Y+b.Y
end

-- Test the actual rendered surfaces. The detached rail can be outside the window.
function Drag.destination(w,p)
	local ui=w.dockUI
	if w.dockLocked or w.collapsed or not ui.subtabGrip.Visible or not ui.tabs.Visible or w.hidden then return end
	if inside(ui.tabs,p) then return end
	if not w.inlineTabs and not w.pageFilterOpen and inside(w.pageFilterHost,p) and not (ui.surface.Active and inside(ui.surface,p)) then return "Page header" end
	if w.pageTabs then
		if w.inlineTabs and inside(ui.page,p) and not (ui.surface.Active and inside(ui.surface,p)) then return "Page" end
		if inside(ui.surface,p) then return "Dock" end
	elseif inside(ui.page,p) and not (ui.surface.Active and inside(ui.surface,p)) then
		return "Page"
	end
end

-- Resolve again at release, since the pointer can leave the preview before mouse up.
function Drag.drop(w,p)
	local placement=Drag.destination(w,p)
	if not placement then return false end
	Popup.close(w,1,true)
	w:setHeader({subtabs=placement})
	return true
end

local function moved(p,origin)
	local dx,dy=p.X-origin.X,p.Y-origin.Y
	return dx*dx+dy*dy>=25
end

function Drag.attach(w,ui)
	local UI=w.UI
	local grip=UI:box(ui.tabs,"SubtabGrip",0,0,24,28,nil,6,"TextButton")
	grip.ZIndex=3
	ui.subtabGrip=grip
	UI:hover(grip,grip)
	local dots=UI:box(grip,"Dots",0,0,14,14)
	dots.AnchorPoint,dots.Position=Vector2.new(.5,.5),UDim2.fromScale(.5,.5)
	ui.gripDots=dots
	for i=0,5 do
		UI:box(dots,"Dot",3+(i%2)*5,math.floor(i/2)*5,3,3,"SecondaryTextColor",2)
	end

	-- Allocate the highlight and badge once, on the first real drag.
	local target,border,badge
	local function createPreview()
		target=UI:box(w.root,"SubtabTarget",0,0,0,0,"PrimaryColor",9)
		target.ZIndex,target.Visible,target.BackgroundTransparency=38,false,.92
		border=UI:outline(target,"PrimaryColor")
		border.Thickness=2
		badge=UI:text(w.root,"SubtabPreview","",0,0,138,30,"PrimaryTextColor",true,12,nil,"Tabs",true)
		badge.Visible,badge.ZIndex,badge.BackgroundTransparency=false,39,0
		UI.Theme:bind(badge,{BackgroundColor3="Window"})
		UI:make("UICorner",badge,{CornerRadius=UDim.new(0,7)})
		UI:outline(badge,"PrimaryColor")
	end
	local origin,source,ready
	local function begin(position)
		if w.dockLocked or not grip.Visible or w.hidden or w.dismissConfirmation then return false end
		origin,source,ready=position,w.header.subtabs,nil
		return true
	end
	local function move(p)
		if not origin or not ((badge and badge.Visible) or moved(p,origin)) then return end
		if not badge then createPreview() end
		if not badge.Visible then Popup.close(w,1,true) end
		local dest=Drag.destination(w,p)
		local box=dest=="Page header" and w.pageFilterHost or (dest=="Page" or not w.pageTabs) and ui.page or ui.surface
		target.Position,target.Size=box.Position,box.Size
		local valid=dest~=nil
		if ready~=(dest or false) then
			ready=dest or false
			UI.Motion:play(target,.1,{BackgroundTransparency=valid and .79 or .94})
			UI.Motion:play(border,.1,{Transparency=valid and .05 or .52})
			local name=dest=="Page header" and "header" or dest=="Page" and "page" or w.pageTabs and "tabs" or "page"
			badge.Text=(valid and "Release on " or "Drag to ")..name
		end
		local root,view,scale=w.root.AbsolutePosition,w.viewport,w.scale.Scale
		local x=(p.X-root.X)/scale
		local y=(p.Y-root.Y)/scale
		local minX=(view.AbsolutePosition.X-root.X)/scale+3
		local minY=(view.AbsolutePosition.Y-root.Y)/scale+3
		badge.Position=offset(math.clamp(x-69,minX,math.max(minX,minX+view.AbsoluteSize.X/scale-144)),
			y-42<minY and y+14 or y-42)
		target.Visible,badge.Visible=true,true
	end
	local function finish(release)
		if badge then target.Visible,badge.Visible=false,false end
		local commit=origin and release and source==w.header.subtabs and moved(release,origin)
		origin,source,ready=nil,nil,nil
		if commit then Drag.drop(w,release) end
	end
	UI:drag(w,grip,move,begin,finish)
end
return Drag
