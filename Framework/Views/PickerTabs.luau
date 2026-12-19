-- Keep the original color draft alive when switching editor modes. Keyframe
-- edits use that draft without opening a second picker or committing its base.
local Menu=require(script.Parent.Menu)
local Motion=require(script.Parent.Parent.Modules.ColorMotion)
local View={}
function View.mount(w,panel,plan,control,depth,read,write)
	local ui=w.UI
	local extras=control.getMotion and "Animations" or "Palette"
	local bar,detail,refresh
	local function button(name,text,x,y,width,callback)
		local b=ui:box(detail,name,x,y,width,25,"Control",5,"TextButton")
		ui:text(b,"Caption",text,2,0,width-4,25,"PrimaryTextColor",true,12,nil,"Buttons",true)
		ui:hover(b,b)
		b.Activated:Connect(callback)
		return b
	end
	local function build()
		detail=ui:box(panel,"Details",6,65,222,plan.height-70,"Section",nil,"TextButton")
		detail.ZIndex=8
		if plan.tabStyle==1 then require(script.Parent.PanelTabs).border(ui,detail) end
		if not control.getMotion then
			ui:caption(detail,"Label","Choose a shade",6,8,210,22,"PrimaryTextColor")
			for i=1,24 do
				local hue=((i-1)%6)/6
				local level=math.floor((i-1)/6)
				local color=Color3.fromHSV(hue,.4+level*.18,1-level*.13)
				local b=button("Shade"..i,"",6+(i-1)%6*35,37+level*34,30,function()
					write(color) bar:select("Color")
				end)
				w.Theme:unbind(b,"BackgroundColor3")
				b.BackgroundColor3=color
			end
			return
		end
		local state=control:getMotion()
		local toggle=button("Playback","",6,6,100,function()
			control:setMotion({enabled=not control:getMotion().enabled}) refresh()
		end)
		button("Reset","Reset",116,6,100,function() control:resetMotion() refresh() end)
		local mode,label,arrow=Menu.field(ui,detail,"Mode",6,39,210,25)
		mode.Activated:Connect(function()
			Menu.menu(w,mode,arrow,depth+1,Motion.modes,control:getMotion().mode,function(value)
				control:setMotion({mode=value}) refresh()
			end,nil,false,control.animation)
		end)
		local function step(delta)
			control:setMotion({speed=math.clamp(math.round((control:getMotion().speed+delta)*10)/10,.1,3)})
			refresh()
		end
		button("Slower","−",6,73,38,function() step(-.1) end)
		button("Faster","+",178,73,38,function() step(.1) end)
		local speed=ui:text(detail,"Speed","",44,73,134,25,"PrimaryTextColor",true)
		ui:text(detail,"Hint","Apply draft to a color stop",6,105,210,22,"Muted",true,11,nil,"Values",true)
		local stops=ui:box(detail,"Stops",6,134,210,26)
		refresh=function()
			state=control:getMotion()
			toggle.Caption.Text=state.enabled and "Playing" or "Paused"
			label.Text=state.mode
			speed.Text=string.format("%.1fx",state.speed)
			local width=(210-3*(#state.keyframes-1))/#state.keyframes
			for i=1,8 do
				local b=stops:FindFirstChild("Key"..i)
				if state.keyframes[i] then
					if not b then
						b=ui:box(stops,"Key"..i,0,0,1,26,nil,4,"TextButton")
						ui:outline(b)
						b.Activated:Connect(function()
							control:setKeyframe(i,read())
							refresh()
						end)
					end
					b.Visible=true
					b.Position=UDim2.fromOffset((i-1)*(width+3),0)
					b.Size=UDim2.fromOffset(width,26)
					b.BackgroundColor3=state.keyframes[i].color
					b.BackgroundTransparency=state.keyframes[i].transparency
				elseif b then b.Visible=false end
			end
		end
		button("More","Edit all keyframes",6,173,210,function()
			require(script.Parent.Parent.Components.Popup).close(w,depth,true)
			control:openMotion()
		end)
	end
	bar=w:createTabStrip(panel,{name="EditorTabs",type=plan.tabStyle,x=6,y=38,width=ui:span(12),
		tabs={"Color",extras},animation=control.animation,callback=function(name)
			local active=name==extras
			if active and not detail then build() end
			if detail then
				detail.Visible=active
				if active then
					if refresh then refresh() end
					if control.animation~=0 then ui.Motion:pulse(detail,.97) end
				end
			end
			panel["Copy code"].Visible=not active
		end})
	bar.root.ZIndex=9
	return function() bar:select("Color") end
end
return View
