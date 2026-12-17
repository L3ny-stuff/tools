-- A vertical rail can own its full height. The same search field, profile
-- button and page selector move into the toolbar, so shortcuts and state survive.
local icon=require(script.Parent.Parent.Modules.Icons)
local Toolbar={}
local offset=UDim2.fromOffset
local function create(w,ui)
	local draw=w.UI
	local button=w.profileButton
	w.profileCaption=draw:text(button,"ActiveProfile","",37,0,74,30,"SecondaryTextColor",false,13,nil,"Controls",true)
	ui.profileArrow=icon(draw,button,"arrow","SecondaryTextColor")
	ui.profileArrow.Position=offset(121,15)
	ui.profileRule=draw:box(button,"Separator",30,5,1,20,"Divider")
	ui.profileEdge=draw:outline(button,"Line")
	local footer=draw:box(ui.surface,"AccountRow",10,0,1,48,nil,8,"TextButton")
	ui.accountRow=footer
	draw:hover(footer,footer)
	ui.accountRule=draw:box(footer,"Separator",0,0,draw:span(),1,"Line")
	local badge=draw:box(footer,"Badge",4,8,32,32,"Control",16)
	ui.footerInitials=draw:text(badge,"Mark","",4,0,24,32,"PrimaryTextColor",true,13,nil,"Window title",true)
	ui.footerName=draw:text(footer,"Name","",43,6,draw:span(60),20,"PrimaryTextColor",false,14,nil,"Tabs",true)
	ui.footerNote=draw:text(footer,"Subtitle","",43,25,draw:span(60),14,"Muted",false,11,nil,"Tab groups",true)
	local arrow=icon(draw,footer,"next","SecondaryTextColor")
	arrow.Position=UDim2.new(1,-8,.5,0)
	footer.Activated:Connect(function() w:openProfiles(footer) end)
end

function Toolbar.layout(w,ui,enabled,width,height,side,footer)
	local bar,line,b=w.root.TitleBar,w.root.HeaderLine,w.profileButton
	local h=w.header
	w.sideToolbar=enabled
	-- In Classic the workspace search belongs under the title in the sidebar.
	w.railSearch=enabled and w.styleMode=="Classic" and h.search and h.showTopBar and height>=430
	if ui.railSearch then ui.railSearch.Visible=w.railSearch end
	if w.railSearch then
		bar.SearchSlot.Visible=false
		if not ui.railSearch then
			local draw=w.UI
			local find=draw:box(ui.surface,"Search",10,0,1,30,"Rail",6,"TextButton")
			find.ZIndex=3
			draw:outline(find,"Line")
			local glyph=icon(draw,find,"search","Muted")
			glyph.Position=offset(15,15)
			draw:text(find,"Label","Search",29,0,draw:span(36),30,"Muted",false,14,nil,"Controls",true)
			draw:hover(find,find)
			find.Activated:Connect(function() w.openSearch() end)
			ui.railSearch=find
		end
	end
	if enabled and not ui.accountRow then create(w,ui) end
	if not ui.accountRow then return end
	ui.accountRow.Visible=enabled and footer
	ui.profileEdge.Enabled=enabled
	ui.profileArrow.Visible=enabled
	w.profileCaption.Visible=enabled
	ui.profileRule.Visible=enabled and h.headerLine
	if not enabled then
		bar.Position,bar.Size=offset(0,0),UDim2.new(1,0,0,38)
		line.Position,line.Size=offset(0,37),UDim2.new(1,0,0,1)
		b.Icon.Position=UDim2.fromScale(.5,.5)
		return
	end
	local span=width-side
	local compact=span<435 or not h.showProfileName or w.railSearch
	ui.profileArrow.Visible=not compact
	w.profileCaption.Visible=not compact
	ui.profileRule.Visible=not compact and h.headerLine
	local radius=UDim.new(0,w.design.WindowRadius or 12)
	ui.surface.Position,ui.surface.Size=offset(0,0),offset(side,height)
	ui.railCorner.TopLeftRadius=radius
	ui.corner.TopLeftRadius=radius
	ui.railLine.Position,ui.railLine.Size=offset(side-1,0),offset(1,height)
	ui.line.Visible=h.sidebarLine
	ui.line.Size=offset(side-20,1)
	bar.Position,bar.Size=offset(side,9),offset(span,38)
	local inset=math.clamp(w.design.PagePadding or w.layoutPolicy.margin or 12,4,30)
	line.Position,line.Size=offset(side+inset+2,55),offset(math.max(0,span-2*inset-3),1)
	bar.SearchSlot.Position=offset(span-41,5)
	b.Position,b.Size=offset(11,3),offset(compact and 30 or 134,30)
	b.Icon.Position=offset(15,15)
	w.profileCaption.Text=w.SaveManager.active or "Unsaved"
	ui.accountRow.Position,ui.accountRow.Size=offset(10,height-54),offset(side-20,48)
	ui.accountRule.Visible=h.sidebarLine
	ui.footerInitials.Parent.Visible=h.showFooterIcon
	ui.footerName.Visible,ui.footerNote.Visible=h.showFooterText,h.showFooterText
	local textX=h.showFooterIcon and 43 or 6
	ui.footerName.Position,ui.footerNote.Position=offset(textX,6),offset(textX,25)
	ui.footerName.Size,ui.footerNote.Size=UDim2.new(1,-textX-17,0,20),UDim2.new(1,-textX-17,0,14)
	ui.footerName.Text=h.footerTitle~="" and h.footerTitle or w.accountName or h.title
	ui.footerNote.Text=h.footerSubtitle~="" and h.footerSubtitle or w.accountNote or "Local profile"
	local actions=not w.dockLocked or w.menu.Visible
	-- The row, action buttons and scrolling region share one bottom edge.
	local bottom=footer and ui.accountRow.Position.Y.Offset or height
	local actionY=bottom-42
	w.rail.Position,w.rail.Size=offset(0,0),offset(side-1,actions and actionY-5 or bottom-4)
	ui.drag.Position=offset(10,actionY)
	w.menu.Position=offset(side-49,actionY)
end

function Toolbar.finish(w,ui)
	if w.sideToolbar then
		if w.railSearch then
			ui.railSearch.Position=offset(11,ui.dockTitle.Size.Y.Offset+2)
			ui.railSearch.Size=offset(w.rail.Size.X.Offset-22,30)
			w.rail.Position+=offset(0,42)
			w.rail.Size-=offset(0,42)
			ui.line.Visible=false
		end
		ui.line.Position=offset(10,ui.dockTitle.Size.Y.Offset-3)
		ui.footerInitials.Text=ui.monogram.Text
	end
	if ui.selector and not ui.selectorBorder and w.sideToolbar then
		ui.selectorBorder=w.UI:outline(ui.selector,"Line")
	end
	if ui.selectorBorder then ui.selectorBorder.Enabled=w.sideToolbar end
end
return table.freeze(Toolbar)
