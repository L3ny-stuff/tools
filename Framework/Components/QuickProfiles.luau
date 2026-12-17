-- Compact profile operations delegate to the same validated manager as Profiles.
local Popup=require(script.Parent.Popup)
local Quick={}
function Quick.open(w,anchor)
	local m,ui=w.SaveManager,w.UI
	w:stopCapture()
	local p=Popup.open(w,anchor,328,388,1)
	local function label(parent,name,value,x,y,width,h,key,button)
		local t=ui:text(parent,name,value,x,y,width,h,key or "SecondaryTextColor",button~=nil,12,button and "TextButton" or nil,"Controls",true)
		if button then
			t.BackgroundTransparency=0
			ui.Theme:bind(t,{BackgroundColor3="Control"})
			ui:make("UICorner",t,{CornerRadius=UDim.new(0,6)})
			ui:hover(t,t)
			t.Activated:Connect(button)
		end
		return t
	end
	local function field(id,hint,y)
		local b=ui:text(p,id,"",14,y,205,31,"PrimaryTextColor",false,12,"TextBox","Values")
		b.BackgroundTransparency=0
		b.PlaceholderText=hint
		ui.Theme:bind(b,{BackgroundColor3="Control",PlaceholderColor3="Muted"})
		ui:make("UICorner",b,{CornerRadius=UDim.new(0,6)})
		ui:make("UIPadding",b,{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
		return b
	end
	local status=label(p,"Status",m.storageError or (m.store and m.store.label) or "Session only",14,350,300,24,"Muted")
	local function run(callback,stay)
		local ok,err=pcall(callback)
		if not ok then
			if p.Parent then status.Text=tostring(err) else w:notify({title="Configuration",text=tostring(err)}) end
			return
		end
		if w.active and w.active.layout then w.active.refresh=true w:layout() end
		if stay and p.Parent and anchor.Parent then Quick.open(w,anchor) end
	end
	label(p,"Heading","Configurations",15,7,177,30,"PrimaryTextColor")
	label(p,"Active",m.active or "No active profile",15,42,164,30,"PrimaryColor")
	label(p,"Auto",m.autoSave and "Auto save   •   On" or "Auto save   •   Off",185,42,129,30,m.autoSave and "PrimaryColor" or "SecondaryTextColor",function()
		if not m.active then status.Text="Save a profile first" return end
		m:setAutoSave(not m.autoSave,m.delay)
		Quick.open(w,anchor)
	end)
	local name=field("Name","Profile name",265)
	name.Text=m.active or ""
	label(p,"New","New profile",215,8,99,26,nil,function() name.Text="" name:CaptureFocus() end)
	local json=field("JSON","Paste profile JSON",307)
	local list=ui:box(p,"Profiles",12,85,305,166,nil,nil,"ScrollingFrame")
	list.ScrollBarThickness=3
	list.ClipsDescendants=true
	local profiles=m:list(true)
	list.CanvasSize=UDim2.fromOffset(0,#profiles*41)
	if #profiles==0 then label(list,"Empty","Save a configuration below",12,40,275,34,"Muted") end
	for i,item in ipairs(profiles) do
		local active=m.active==item.name
		local b=ui:box(list,"Profile"..i,2,(i-1)*41,294,36,active and "TabOnColor" or "Window",6)
		if active then ui:box(b,"Stripe",0,4,3,28,"PrimaryColor",2) end
		label(b,"Profile",item.name,11,0,160,36,"PrimaryTextColor")
		label(b,"Load",active and "Loaded" or "Load",174,5,71,26,active and "PrimaryColor" or nil,function()
			run(function() m:load(item.name) end)
		end)
		label(b,"Export","JSON",249,5,40,26,nil,function()
			json.Text=m:export(item.name)
			json:CaptureFocus()
			json.CursorPosition=#json.Text+1
			json.SelectionStart=1
			status.Text="Copy the selected JSON"
		end)
	end
	label(p,"Save","Save",229,265,85,31,"PrimaryColor",function()
		local n=name.Text:match("^%s*(.-)%s*$")
		run(function() m:save(n,m.active~=nil and m.active:lower()==n:lower()) end,true)
	end)
	label(p,"Import","Import",229,307,85,31,nil,function()
		run(function() m:import(json.Text) end,true)
	end)
	return p
end
return Quick
