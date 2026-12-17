local Validate=require(script.Parent.Parent.Modules.Validate)
local Panel=require(script.Parent.KeybindPanel)
local Keybind=require(script.Parent.Keybind)
local Variants=require(script.Parent.Parent.Modules.Variants)
local Effects=require(script.Parent.Parent.Modules.Effects)
local BindTable={}
function BindTable.create(window,section,options)
	Validate.options(options,"BindTable",true)
	local opt=table.clone(Variants.restore(section,options,"BindTable"))
	opt.type=Variants.get(window,opt,"BindTable") or (Variants.catalog.BindTable[1] and 1)
	opt.save=false
	local row=section:row(opt,265,"BindTable")
	row.type=opt.type
	local Finishes=require(script.Parent.Parent.Views.Finishes)
	local geometry=Finishes.base("BindTable",row.type)
	local ui=window.UI
	local search=ui:text(row.root,"Search","",0,0,ui:span(85),27,"PrimaryTextColor",false,12,"TextBox")
	search.PlaceholderText=options.text
	search.BackgroundTransparency=0
	ui.Theme:bind(search,{BackgroundColor3="Control",PlaceholderColor3="Muted"})
	ui:make("UICorner",search,{CornerRadius=UDim.new(0,6)})
	ui:make("UIPadding",search,{PaddingLeft=UDim.new(0,7)})
	local group=ui:text(row.root,"Group","All",ui:span(81),0,81,27,"PrimaryColor",true,12,"TextButton","Controls",true)
	local list=ui:box(row.root,"Bindings",0,35,ui:span(),229,nil,nil,"ScrollingFrame")
	list.ScrollBarThickness=3
	list.ClipsDescendants=true
	local groups,selected={},1
	local watchers={}
	local function detach()
		for bind,draw in pairs(watchers) do
			local i=table.find(bind.views,draw)
			if i then table.remove(bind.views,i) end
		end
		table.clear(watchers)
	end
	row.root.Destroying:Connect(detach)
	if window.pageBuild then table.insert(window.pageBuild.undo,detach) end
	function row:refresh()
		detach()
		list:ClearAllChildren()
		local step=geometry==3 and 45 or 72
		local y=0
		local q=search.Text:lower()
		groups={"All"}
		for _,bind in ipairs(window.bindings) do
			if bind.group and not table.find(groups,bind.group) then table.insert(groups,bind.group) end
		end
		selected=math.min(selected,#groups)
		group.Text=groups[selected].."  ›"
		for _,bind in ipairs(window.bindings) do
			if selected>1 and bind.group~=groups[selected] then continue end
			if not (bind.text.." "..bind.key.." "..(bind.group or "")):lower():find(q,1,true) then continue end
			local card=ui:box(list,bind.id,0,y,ui:span(6),66,"Control",6)
			Finishes.apply(ui,card,"BindTable",row.type)
			ui:text(card,"Label",bind.text,7,1,ui:span(94),29,"PrimaryTextColor",false,12,nil,"Controls",true)
			local key=ui:text(card,"Key","",ui:span(82),3,76,24,"PrimaryColor",true,12,"TextButton","Values",true)
			ui:hover(key,key)
			key.Activated:Connect(function()
				if window.capturing==bind then window:stopCapture() return end
				window.capturing=bind
				Panel.refresh(window)
			end)
			if geometry==2 then ui:box(card,"Accent",0,6,3,54,"PrimaryColor",2) end
			if geometry==5 then
				key.BackgroundTransparency=0
				window.Theme:bind(key,{BackgroundColor3="TabOnColor"})
				ui:make("UICorner",key,{CornerRadius=UDim.new(0,5)})
				ui:outline(key,"PrimaryColor").Transparency=.4
			elseif geometry==6 then
				ui.Theme:unbind(card,"BackgroundTransparency")
				card.BackgroundTransparency=1
				ui:box(card,"Rule",0,64,ui:span(),1,"Divider")
			end
			local modes={}
			if geometry==3 then
				card.Size=UDim2.new(1,-6,0,40)
				card.Label.Size=UDim2.new(1,-123,0,38)
				key.Position,key.Size=UDim2.new(1,-60,0,7),UDim2.fromOffset(53,26)
				local cycle=ui:text(card,"Cycle",bind.mode,ui:span(115),6,51,26,"PrimaryTextColor",true,11,"TextButton","Values",true)
				cycle.Activated:Connect(function() bind:setMode(Keybind.modes[table.find(Keybind.modes,bind.mode)%4+1]) end)
			end
			for i,name in ipairs(Keybind.modes) do
				if geometry==3 then break end
				local b=ui:text(card,name,name,0,33,0,26,"Muted",true,11,"TextButton","Controls",true)
				b.Position,b.Size=UDim2.new((i-1)/4,2,0,33),UDim2.new(.25,-4,0,26)
				ui:make("UICorner",b,{CornerRadius=UDim.new(0,geometry==4 and 14 or 5)})
				ui.Theme:bind(b,{BackgroundColor3="TabOnColor"})
				b.Activated:Connect(function() window:stopCapture() bind:setMode(name) end)
				modes[name]=b
			end
			local pulse=Effects.attach(ui,key,row.animation)
			local last
			local function draw()
				if not card.Parent then return end
				if geometry==3 then card.Cycle.Text=bind.mode end
				if last and last~=bind.key..bind.mode then pulse(false) end
				last=bind.key..bind.mode
				key.Text=window.capturing==bind and "Press key" or bind.key=="" and "None" or bind.key
				for name,b in pairs(modes) do
					local target=name==bind.mode and 0 or (geometry==4 and .67 or 1)
					if b.BackgroundTransparency~=target then ui.Motion:play(b,Effects.time(ui,row.animation),{BackgroundTransparency=target}) end
					ui.Theme:bind(b,{TextColor3=name==bind.mode and "PrimaryTextColor" or "Muted"})
				end
			end
			table.insert(bind.views,draw)
			watchers[bind]=draw
			draw()
			y+=step
		end
		self.matchCount=y/step
		if y==0 then ui:text(list,"Empty","No matching shortcuts",0,0,ui:span(),40,"Muted",true) end
		list.CanvasSize=UDim2.fromOffset(0,y)
	end
	-- Session-only search state for recycled comparison views.
	function row:previewState() return {query=search.Text, group=selected} end
	function row:resumePreview(state)
		selected = state.group
		self:filter(state.query)
	end
	function row:filter(q)
		assert(type(q)=="string","Search needs a string")
		search.Text=q
		row:refresh()
		return self.matchCount
	end
	search:GetPropertyChangedSignal("Text"):Connect(function() row:refresh() end)
	group.Activated:Connect(function() selected=selected%#groups+1 row:refresh() end)
	row:refresh()
	return row
end
return BindTable
