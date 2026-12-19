-- Run only in a focused Studio play client. Uses the public VirtualInput API.
-- No input is sent to published experiences. Each case owns its test window.
return function(module,only)
	local Run=game:GetService("RunService")
	assert(Run:IsStudio() and Run:IsClient(),"Run this in a Studio play client")
	local input=game:GetService("UserInputService"):CreateVirtualInput()
	input.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets
	local L=require(module)
	local results={passed={},failures={},events=0}
	local w,down,touching
	local function frame(n)
		for _=1,n or 2 do Run.Heartbeat:Wait() end
	end
	local function pos(obj,x,y)
		assert(obj and obj.Parent,"Missing target")
		local size=obj.AbsoluteSize
		assert(size.X>0 and size.Y>0,"Empty "..obj.Name)
		return obj.AbsolutePosition+Vector2.new(size.X*(x or .5),size.Y*(y or .5))
	end
	local function action(p,q,touch)
		local button=Enum.UserInputType.MouseButton1
		if touch then
			input:SendTouch(41,Enum.UserInputState.Begin,p) touching=p
		else
			input:SendMousePosition(p) frame()
			input:SendMouseButton(p,button,true) down=p
		end
		frame()
		if q then
			for i=1,3 do
				local at=p:Lerp(q,i/3)
				if touch then input:SendTouch(41,Enum.UserInputState.Change,at) else input:SendMousePosition(at) end
				frame()
			end
		end
		if touch then input:SendTouch(41,Enum.UserInputState.End,q or p) touching=nil
		else input:SendMouseButton(q or p,button,false) down=nil end
		results.events+=1 frame(3)
	end
	local function click(obj,x,y) action(pos(obj,x,y)) end
	local function find(root,name)
		local child=root:FindFirstChild(name,true)
		assert(child,"Missing "..name.." in "..root.Name)
		return child
	end
	local function button(c) return c.root:FindFirstChildWhichIsA("GuiButton",true) end
	local function typeText(c,value)
		local field=c.root:FindFirstChildWhichIsA("TextBox",true)
		click(field) assert(field:IsFocused(),"Text capture")
		input:SendTextInput(value) frame()
		click(w.root,.43,.025)
		assert(c.value==value,"Text commit "..tostring(c.value))
	end
	local function key(code)
		input:SendKey(true,code,false) frame() input:SendKey(false,code,false) frame()
	end
	local function case(name,build)
		if only and not only[name] then return end
		local ok,err=xpcall(function()
			w=L.new({name="LenyInputQA",settingsTab=false,sizeX=840,sizeY=632,animation=0,pageAnimation="Instant",smoothDragging=false,
				profileStore={read=function() return nil end,write=function() return true end}})
			w.screenGui.DisplayOrder=35
			local tab=w:createTab({text="Test"})
			local s=tab:createSection({text="Controls",dockable=name=="SectionDock" or name=="TouchDock"})
			local r=tab:createSection({text="Results",position="Right",dockable=name=="SectionDock" or name=="TouchDock"})
			local test=build(s,r,tab)
			w:mount() frame(5) test()
		end,debug.traceback)
		if down then pcall(function() input:SendMouseButton(down,Enum.UserInputType.MouseButton1,false) end) down=nil end
		if touching then pcall(function() input:SendTouch(41,Enum.UserInputState.End,touching) end) touching=nil end
		if w then w:destroy() w=nil end
		frame()
		if ok then table.insert(results.passed,name) else results.failures[name]=tostring(err):sub(1,350) end
	end
	for _,kind in {"Checkbox","Toggle","Switch"} do
		case(kind,function(s)
			local value
			local c=s["create"..kind](s,{text=kind,state=false,callback=function(v) value=v end})
			return function()
				click(c.root,.35) assert(c.value and value,"Label activation")
				click(c.root,.35) assert(not c.value and not value,"Reverse activation")
			end
		end)
	end
	for _,kind in {"Slider","RangeSlider"} do
		case(kind,function(s)
			local range=kind=="RangeSlider"
			local c=s["create"..kind](s,{text=kind,min=0,max=100,default=range and {20,75} or 20})
			return function()
				local hit=find(c.root,"Drag")
				action(pos(hit,.18),pos(hit,.52))
				if range then local v=c:getValue() assert(v[1]>30 and v[2]==75,"Lower thumb")
				else assert(c.value>30,"Slider did not move") end
			end
		end)
	end
	for _,kind in {"Input","TextArea"} do
		case(kind,function(s)
			local c=s["create"..kind](s,{text=kind})
			return function() typeText(c,"Leny tests") end
		end)
	end
	for _,kind in {"Dropdown","ListBox","DataTable"} do
		case(kind,function(s)
			local entries=kind=="DataTable" and {{"Day","2"},{"Night","1"}} or {"Day","Night"}
			local c=s["create"..kind](s,{text=kind,values=entries,default="Day",columns=kind=="DataTable" and {"Title","Order"} or nil})
			return function()
				if kind=="Dropdown" then click(button(c)) frame(3) end
				local option=find(kind=="Dropdown" and c.panel or c.root,"Night")
				click(option) assert(c.value=="Night","Selection "..tostring(c.value))
			end
		end)
	end
	case("Renderer",function(s)
		local c=s:createControl({text="Custom",default=false,render=function(ctx)
			local target=ctx.ui:box(ctx.root,"Badge",0,0,ctx.ui:span(),22,"Control",4,"TextButton")
			ctx:connect(target.Activated,function() ctx:set(not ctx.control:getValue()) end)
			return {paint=function(_,v) target.Text=v and "On" or "Off" end}
		end})
		return function()
			local badge=find(c.root,"Badge")
			click(badge)
			assert(c.value and badge.Text=="On","Custom renderer input")
			action(pos(badge),nil,true)
			assert(not c.value and badge.Text=="Off","Custom touch input")
		end
	end)
	case("ColorMotion",function(s)
		local c=s:createPicker({text="Pulse",motion=true,default=Color3.fromHex("336699")})
		return function()
			click(find(c.root,"Motion"))
			local panel=w.overlays[1].Panel
			click(button({root=panel.Enabled}))
			assert(c:getMotion().enabled,"Playback checkbox")
			action(pos(panel.Add),nil,true)
			assert(#c:getMotion().keyframes==3,"Touch add")
			local old=c:getMotion().keyframes[1].color
			click(panel.Keyframes.Key1)
			assert(#w.overlays==2,"Nested picker")
			local edit=w.overlays[2].Panel
			local field=find(edit,"SaturationValue")
			action(pos(field,.8,.7),pos(field,.5,.15),true)
			click(find(edit,"Apply Color"))
			assert(c:getMotion().keyframes[1].color~=old and c:getColor()==old,"Keyframe edit")
			click(panel:FindFirstChild("Remove"))
			assert(#c:getMotion().keyframes==2,"Remove key")
			click(panel.Reset)
			assert(not c:getMotion().enabled and c:getMotion().keyframes[1].color==old,"Reset")
		end
	end)
	case("ColorAlpha",function(s)
		local c=s:createPicker({text="Tint",default=Color3.fromHex("112233")})
		return function()
			for _,test in ipairs({{"#22558880","225588",127/255},{"33,66,99,0.25","214263",.75}}) do
				c:open() frame(3)
				local panel=w.overlays[1].Panel
				local box=panel.Value.TextBox
				click(box)
				box.Text=test[1]
				box:ReleaseFocus()
				frame(3)
				click(panel["Apply Color"])
				assert(c:getColor():ToHex():lower()==test[2] and math.abs(c:getTransparency()-test[3])<.001,"RGBA entry")
			end
		end
	end)
	case("ColorPicker",function(s)
		local c=s:createPicker({text="Tint",default=Color3.fromHex("121212")})
		return function()
			click(find(c.root,"Swatch")) frame(3)
			local field=find(w.root,"SaturationValue")
			action(pos(field,.4,.2),pos(field,.7,.33))
			click(find(w.root,"Apply Color"))
			assert(c:getColor():ToHex()~="121212","No color change")
		end
	end)
	for _,kind in {"Segments","IconStrip","BarChart","ItemGrid"} do
		case(kind,function(s)
			local items=kind=="BarChart" and {{id="A",value=2},{id="B",value=3}} or kind=="IconStrip" and {"sun","eye"} or {"A","B"}
			local c=s["create"..kind](s,{text=kind,items=items})
			return function()
				local name=({Segments="B",IconStrip="eye",BarChart="Bar2",ItemGrid="Tile2"})[kind]
				click(find(c.root,name)) assert(c.value==(kind=="IconStrip" and "eye" or "B"),"Item selection")
			end
		end)
	end
	case("LineChart",function(s)
		local c=s:createLineChart({text="History",series={{name="A",values={0,10}},{name="B",values={10,0}}}})
		return function()
			action(pos(c.root.Plot,.1),pos(c.root.Plot,.72))
			assert(c.value>.65 and c.value<.8 and c:sample(c.value)[1]>6,"Cursor drag")
		end
	end)
	case("Curve",function(s)
		local c=s:createCurve({text="Curve",default={0,.5,1}})
		return function()
			local plot=find(c.root,"Plot")
			action(pos(find(plot,"Point2")),pos(plot,.5,.15))
			assert(c:getValue()[2]>.7,"Drag point")
		end
	end)
	case("Graph",function(s)
		local c=s:createGraph({text="Editable"})
		return function()
			local plot=c.root.Graph
			action(pos(plot.Point2),pos(plot,.35,.25))
			local p=c:getPoints()[2] assert(p.y>.65 and p.x<.45,"Drag both axes")
			click(c.root.Tools.Easing) assert(c:getPoints()[2].style=="Sine","Easing")
			click(c.root.Tools.Add) assert(#c:getPoints()==4,"Add")
			click(c.root.Tools.RemovePoint) assert(#c:getPoints()==3,"Remove")
			click(c.root.Tools.Undo) assert(#c:getPoints()==4,"Undo")
			click(c.root.Tools.Redo) assert(#c:getPoints()==3,"Redo")
			click(c.root.Expand) assert(c.expanded and plot.Size.Y.Offset==238,"Expand")
		end
	end)
	case("SectionDock",function(s,r)
		s:createSlider({text="One"}) r:createToggle({text="Two"})
		return function()
			action(pos(s.grip),pos(r.root,.4,.85)) assert(s:placement().side==2,"Cross-column drop")
			action(pos(s.grip),pos(w.root,.05,.4)) assert(s.floating and s.floatPane.Visible,"Float")
			action(pos(s.grip),pos(w.content,.12,.23)) assert(not s.floating and s:placement().side==1,"Return")
			w:setSectionsLocked(true) assert(not s.grip.Visible,"Lock")
		end
	end)
	for id=31,34 do
		if not L.types.Section[id] then continue end
		case("PanelTabs"..id,function(_,_,tab)
			local card=tab:createSection({text="Panel",id="p",type=id,tabs={"One","Two"}})
			return function()
				click(card.tabStrip.views.Two.button)
				assert(card.selectedTab=="Two" and card.tabStrip.selected=="Two","Wrong selection")
			end
		end)
	end
	for id=2,4 do
		if not L.types.Keybind[id] then continue end
		case("Keybind"..id,function(s)
			local bind=s:createKeybind({id="bind",text="Shortcut",type=id,default="J"})
			return function()
				click(find(bind.root,"Key")) key(Enum.KeyCode.K)
				assert(bind.key=="K","Capture")
				click(find(bind.root,"Options"))
				local panel=w.overlays[1].Panel
				click(panel.ShowInList)
				assert(not bind.listed and bind.enabled,"HUD visibility affected binding")
				click(panel.Mode)
				click(w.overlays[2].Panel.List.Hold)
				assert(bind.mode=="Hold","Mode menu")
			end
		end)
	end
	for id=23,24 do
		if not L.types.Dropdown[id] then continue end
		case("Dropdown"..id,function(s)
			local c=s:createDropdown({text="Mode",type=id,list={"Day","Night"},default="Day"})
			return function()
				click(button(c)) frame(3)
				click(c.panel.List.Night)
				assert(c.value=="Night","Compact menu")
			end
		end)
	end
	for id=12,13 do
		if not (L.types.ColorPicker[id+9] and L.pickerPopupTypes[id]) then continue end
		case("Picker"..id,function(s)
			local c=s:createPicker({text="Accent",type=id+9,popupType=id,motion=id==12})
			return function()
				click(find(c.root,"Swatch"))
				local panel=w.overlays[1].Panel
				if id==12 then
					click(panel.EditorTabs.Animations)
					local before=c:getMotion().enabled
					click(panel.Details.Playback)
					assert(before~=c:getMotion().enabled,"Motion playback")
					click(panel.EditorTabs.Color)
				else
					click(panel.EditorTabs.Palette)
					click(panel.Details.Shade2)
				end
				assert(not panel.Details.Visible,"Color editor did not return")
				click(panel["Apply Color"])
				assert(not w.colorDraft,"Draft still active")
			end
		end)
	end
	case("Keybind",function(s)
		local bind=s:createKeybind({id="bind",text="Shortcut",default="J",mode="Press"})
		return function()
			click(find(s.root,"Key")) key(Enum.KeyCode.K)
			assert(bind.key=="K","Key capture "..tostring(bind.key))
		end
	end)
	case("BindTable",function(s)
		local bind=s:createKeybind({id="bind",text="Shortcut",default="J",mode="Press"})
		local list=s:createBindTable({text="Shortcuts"})
		return function()
			local cycle=list.root:FindFirstChild("Cycle",true) or find(list.root,"Hold")
			click(cycle) assert(bind.mode~="Press","Bind mode")
		end
	end)
	case("Disclosure",function(s)
		local opened=false
		local c=s:createDisclosure({text="Advanced",rows={{kind="Slider",text="Volume",flag="nested",min=0,max=100,default=10}},callback=function() opened=true end})
		return function() click(c.root) assert(opened,"Disclosure") end
	end)
	for _,kind in {"Button","Buttons","ButtonColumn","ButtonColumns","ButtonRows"} do
		case(kind,function(s)
			local count=0
			local list={{id=s.id.."/Alpha",text="Alpha",callback=function() count+=1 end},{id=s.id.."/Beta",text="Beta",callback=function() count+=2 end}}
			local spec=if kind=="Button" then list[1] elseif kind=="ButtonColumns" then {{list[1]},{list[2]}} elseif kind=="ButtonRows" then {list} else list
			s["create"..kind](s,spec)
			return function()
				click(button(w.Flags[s.id.."/Alpha"])) assert(count==1,"First button")
				if kind~="Button" then click(button(w.Flags[s.id.."/Beta"])) assert(count==3,"Second button") end
			end
		end)
	end
	case("Display",function(s)
		local p=s:createProgress({text="Progress",default=10})
		local a=s:createLabel({text="Caption"})
		local b=s:createParagraph({text="A paragraph that can wrap."})
		local d=s:createDivider({text="Divider"})
		local c=s:createButton({text="Update",callback=function() p:set(70) end})
		return function()
			click(button(c)) assert(p.value==70,"Progress update")
			for _,row in {a,b,d} do assert(row.root.AbsoluteSize.X>0 and row.root.Visible,"Display geometry") end
		end
	end)
	for _,kind in {"DockPicker","FontPicker","ThemePicker","AnimationPicker","PageAnimationPicker","NotificationPicker","ScalePicker"} do
		case(kind,function(s)
			local c=s["create"..kind](s,{id="test",style=kind=="ScalePicker" and "Dropdown" or nil,paged=false})
			return function()
				local initial=c.value
				click(button(c)) frame(4)
				local list=find(c.panel,"List")
				for _,b in list:GetChildren() do
					if b:IsA("GuiButton") and b.Visible and b.Name~=initial and b.AbsolutePosition.Y>=list.AbsolutePosition.Y and b.AbsolutePosition.Y+b.AbsoluteSize.Y<=list.AbsolutePosition.Y+list.AbsoluteSize.Y+1 then
						click(b) assert(c.value~=initial,"Menu selection") return
					end
				end
				error("No second visible choice")
			end
		end)
	end
	for _,kind in {"DockLock","KeybindList"} do
		case(kind,function(s)
			local c=s["create"..kind](s,{text=kind,id=kind})
			return function()
				local old=c.value click(c.root,.35) assert(c.value~=old,"Toggle "..kind)
			end
		end)
	end
	case("SectionTabs",function(s)
		local tab=w:createTab({text="Cards"})
		local card=tab:createSection({id="inner",text="Tabs",tabs={"One","Two"},dockable=true})
		card:tab("One"):createToggle({text="Visible"})
		card:tab("Two"):createSlider({text="Speed"})
		return function()
			w:selectTab(2) frame()
			local b=card.tabViews.Two.button
			assert(b.AbsolutePosition.X+b.AbsoluteSize.X<=card.grip.AbsolutePosition.X+1,"Grip overlaps tabs")
			click(b) assert(card.selectedTab=="Two","Nested tab")
		end
	end)
	case("MultiSelect",function(s)
		local c=s:createDropdown({text="Layers",multi=true,values={"A","B","C"},default={"A"}})
		return function()
			click(button(c)) frame(3) click(find(c.panel,"B"))
			assert(table.find(c.value,"A") and table.find(c.value,"B"),"Lost selection")
			click(find(c.panel,"A")) assert(#c.value==1 and c.value[1]=="B","Remove selection")
		end
	end)
	case("TouchDock",function(s,r)
		s:createToggle({text="Toggle"}) r:createLabel({text="Destination"})
		return function()
			action(pos(s.grip),pos(r.root,.6,.5),true) assert(s.dockSide==2,"Touch section movement")
			local bar=pos(w.root.TitleBar,.5)
			local start=w.root.AbsolutePosition
			action(bar,bar+Vector2.new(42,24),true)
			assert((w.root.AbsolutePosition-start).Magnitude>8,"Touch window movement")
			local grip=pos(w.root.WindowResize)
			local size=w.root.AbsoluteSize
			action(grip,grip-Vector2.new(48,38),true)
			assert(w.root.AbsoluteSize.X<size.X,"Touch window size")
		end
	end)
	case("TouchGraph",function(s)
		local c=s:createCurve({text="Response",advanced=true})
		return function()
			action(pos(c.root.Graph.Point2),pos(c.root.Graph,.72,.21),true)
			local p=c:getPoints()[2] assert(p.x>.6 and p.y>.65,"Touch graph movement")
		end
	end)
	case("Touch",function(s)
		local c=s:createSlider({text="Touch",min=0,max=100,default=20})
		local t=s:createToggle({text="Touch toggle"})
		return function()
			local drag=find(c.root,"Drag")
			action(pos(drag,.2),pos(drag,.81),true) assert(c.value>60,"Touch drag")
			action(pos(t.root,.35),nil,true) assert(t.value,"Touch tap")
		end
	end)
	results.count=#results.passed
	return results
end
