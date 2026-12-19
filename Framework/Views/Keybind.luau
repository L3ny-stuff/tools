local Menu=require(script.Parent.Menu)
local Popup=require(script.Parent.Parent.Components.Popup)
local View={}
local short={Insert="INS",End="END",MouseButton2="MB2",MouseButton3="MB3"}
function View.mount(w,root,bind,depth,refresh)
	local ui=w.UI
	local kind=bind.type
	local key=ui:text(root,"Key","",ui:span(98),0,73,22,"Muted",true,12,"TextButton","Values",true)
	local mode=ui:text(root,"Options","...",ui:span(23),0,23,22,"SecondaryTextColor",true,13,"TextButton","Buttons",true)
	local hit=ui:box(root,"Switch",0,0,ui:span(100),22,nil,nil,"TextButton")
	ui:caption(hit,"Label",bind.text,20,0,ui:span(20),22,nil,false,hit)
	local well=ui:box(hit,"Well",0,4,14,14,"Control",kind==3 and 7 or 2)
	local check=ui:box(well,"Light",2,2,10,10,"PrimaryColor",kind==3 and 5 or 1)
	ui:outline(well,"Line")
	if kind==2 then key.TextXAlignment=Enum.TextXAlignment.Right
	else
		ui:make("UICorner",key,{CornerRadius=UDim.new(0,kind==3 and 5 or 2)})
		w.Theme:bind(key,{BackgroundColor3="Control"})
		key.BackgroundTransparency=0
		ui:outline(key,"Line")
		if kind==4 then ui:box(key,"Accent",1,2,2,18,"PrimaryColor") else
			ui:box(key,"Base",4,19,ui:span(8),2,"Divider")
		end
	end
	local function draw()
		if not root.Parent then return end
		local text=short[bind.key] or (bind.key=="" and "None" or bind.key)
		key.Text=w.capturing==bind and "[...]" or kind==2 and "["..text.."]" or text
		check.Visible=bind.enabled and bind.key~=""
		w.Theme:bind(key,{TextColor3=w.capturing==bind and "PrimaryColor" or "SecondaryTextColor"})
	end
	local function capture()
		if w.capturing==bind then w:stopCapture() else w.capturing=bind refresh(w) end
	end
	local function options()
		w:stopCapture()
		local panel=Popup.open(w,key,166,88,depth,"Section","Bind",bind.animation)
		local toggle=ui:box(panel,"ShowInList",8,6,150,24,nil,nil,"TextButton")
		ui:caption(toggle,"Label","Show in list",22,0,128,24)
		local box=ui:box(toggle,"Well",1,5,14,14,"Control",2)
		ui:outline(box,"Line")
		local mark=ui:box(box,"Check",2,2,10,10,"PrimaryColor",1)
		mark.Visible=bind.listed
		toggle.Activated:Connect(function() bind:setListed(not bind.listed) mark.Visible=bind.listed end)
		ui:caption(panel,"Title","Mode",8,30,150,20)
		local field,label,arrow=Menu.field(ui,panel,"Mode",8,53,150,26)
		label.Text=bind.mode
		field.Activated:Connect(function()
			Menu.menu(w,field,arrow,depth+1,{"Press","Hold","Toggle","Release"},bind.mode,function(value)
				bind:setMode(value) label.Text=value
			end,nil,false,bind.animation)
		end)
	end
	key.Activated:Connect(capture)
	key.MouseButton2Click:Connect(options)
	mode.Activated:Connect(options)
	hit.Activated:Connect(function()
		if bind.key=="" then capture() else bind:set(bind.key,not bind.enabled) end
		if bind.animation~=0 then ui.Motion:pulse(well,.84) end
	end)
	table.insert(bind.views,draw)
	local function detach()
		local index=table.find(bind.views,draw)
		if index then table.remove(bind.views,index) end
	end
	root.Destroying:Connect(detach)
	if w.pageBuild then table.insert(w.pageBuild.undo,detach) end
	draw()
	return bind
end
return View
