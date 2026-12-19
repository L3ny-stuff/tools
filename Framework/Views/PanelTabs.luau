-- Shared tab caps and inside borders. The last pixel of the selected cap
-- covers the seam at every scale. The hit targets stay still during motion.
local Tabs={}
local Effects=require(script.Parent.Parent.Modules.Effects)
local off=UDim2.fromOffset

function Tabs.border(ui,body)
	local left=ui:box(body,"BorderLeft",0,0,1,0,"Line")
	local right=ui:box(body,"BorderRight",ui:span(1),0,1,0,"Line")
	left.Size=UDim2.new(0,1,1,0)
	right.Size=left.Size
	ui:box(body,"BorderTop",0,0,ui:span(),1,"Line")
	local floor=ui:box(body,"BorderBottom",0,0,ui:span(),1,"Line")
	floor.Position=UDim2.new(0,0,1,-1)
end

function Tabs.rim(ui,plate)
	ui:box(plate,"Edge",3,0,ui:span(6),1,"PrimaryColor")
	for step=1,2 do
		for _,x in ipairs({3-step,ui:span(4-step)}) do
			ui:box(plate,"Corner",x,step,1,1,"PrimaryColor")
		end
	end
end

function Tabs.new(w,parent,o)
	local ui=w.UI
	local names=o.tabs
	local kind=o.type or 1
	assert(type(names)=="table" and #names>=1 and #names<=8,"Supply one to eight tabs")
	assert(type(kind)=="number" and kind%1==0 and kind>=1 and kind<=4,"Tab style must be 1 to 4")
	local seen={}
	for _,name in ipairs(names) do
		assert(type(name)=="string" and #name>0 and not seen[name],"Unique tab labels required")
		seen[name]=true
	end
	local animation=Effects.check(o.animation) or w.animation or 1
	local gap=kind==2 and 4 or 8
	local root=ui:box(parent,o.name or "TabStrip",o.x or 0,o.y or 0,o.width or ui:span(),27)
	root.ZIndex=3
	local line=ui:box(root,"Seam",0,26,ui:span(),1,"Line")
	if kind==2 then
		line.Visible=false
		w.Theme:bind(root,{BackgroundColor3="Control"})
		root.BackgroundTransparency=0
		ui:make("UICorner",root,{CornerRadius=UDim.new(0,7)})
	end
	local bar={root=root,views={},line=line}
	root.Destroying:Connect(function() if bar.transition then bar.transition:Cancel() bar.transition=nil end end)
	function bar:select(name,quiet)
		assert(self.views[name],"Unknown tab "..tostring(name))
		if self.selected==name then return end
		local active=self.views[name]
		local prev=self.views[self.selected]
		local seconds=quiet and 0 or Effects.time(ui,animation)
		if self.transition then self.transition:Cancel() self.transition=nil end
		self.selected=name
		for key,view in pairs(self.views) do
			local on=key==name
			view.line.Visible=on
			view.button:SetAttribute("Selected",on)
			local label=view.label
			label.FontFace=Font.new(label.FontFace.Family,on and Enum.FontWeight.Bold or Enum.FontWeight.Regular)
			w.Theme:bind(label,{TextColor3=on and "PrimaryColor" or "Muted"},seconds)
		end
		if prev and seconds>0 then
			local delta=prev.index-active.index
			active.line.Position=UDim2.new(delta,delta*gap,0,0)
			self.transition=ui.Motion:play(active.line,seconds,{Position=off(0,0)},Effects.curve(animation,true))
		else active.line.Position=off(0,0) end
		if not quiet and o.callback then o.callback(name,self) end
	end
	for i,name in ipairs(names) do
		local inset=kind==2 and 2 or 0
		local button=ui:box(root,name,0,0,0,27,nil,nil,"TextButton")
		button.Size=UDim2.new(1/#names,-(gap*(#names-1)+inset*2)/#names,0,27)
		button.Position=UDim2.new((i-1)/#names,inset+(i-1)*(gap-2*inset)/#names,0,0)
		button.ZIndex=2
		local cap=ui:box(button,"Surface",0,0,ui:span(),27)
		if kind==1 then
			ui:box(cap,"Left",0,3,1,24,"Line")
			ui:box(cap,"Right",ui:span(1),3,1,24,"Line")
			ui:box(cap,"Field",1,2,ui:span(2),25,o.surface or "Section")
			local shine=ui:box(cap,"Highlight",1,2,ui:span(2),24,"TabOnColor")
			ui:make("UIGradient",shine,{Rotation=90,Transparency=NumberSequence.new(.25,1)})
			Tabs.rim(ui,cap)
		elseif kind==2 then
			ui:box(cap,"Pill",0,2,ui:span(),23,"TabOnColor",5)
		elseif kind==3 then
			ui:box(cap,"Banner",0,1,ui:span(),25,"TabOnColor")
			ui:box(cap,"Top",0,0,ui:span(),2,"PrimaryColor")
		else
			for _,x in ipairs({0,ui:span(2)}) do ui:box(cap,"Bracket",x,6,2,15,"PrimaryColor") end
			local dot=ui:box(cap,"Marker",0,23,12,2,"PrimaryColor")
			dot.Position=UDim2.new(.5,-6,0,23)
		end
		local label=ui:text(button,"Caption",name,3,0,ui:span(6),26,"Muted",true,12,nil,"Tabs",true)
		label.ZIndex=3
		bar.views[name]={button=button,line=cap,label=label,index=i}
		button.Activated:Connect(function() bar:select(name) end)
	end
	bar:select(o.default or names[1],true)
	return bar
end
return Tabs
