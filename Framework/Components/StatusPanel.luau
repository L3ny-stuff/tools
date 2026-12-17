-- Optional, draggable, read-only list. The client supplies the data.
local Validate=require(script.Parent.Parent.Modules.Validate)
local StatusPanel={}
function StatusPanel.create(window,options)
	Validate.options(options,"StatusPanel",true)
	assert(not window.statusPanel,"Only one status panel per window")
	local ui,screen=window.UI,window.viewport
	local frame=ui:box(screen,"StatusPanel",0,0,216,68,"Section",9,"TextButton")
	frame.ZIndex=8
	ui:outline(frame,"Divider")
	ui.surfaces:attach(frame,"panels",6)
	ui:text(frame,"Title",options.text,12,4,176,28,"PrimaryTextColor",false,13,nil,"Controls",true)
	require(script.Parent.Parent.Modules.Icons)(ui,frame,"apps","Muted").Position=UDim2.fromOffset(196,18)
	local body=ui:box(frame,"Body",12,34,192,22)
	local handle={root=frame}
	window.panelX,window.panelY=.02,.14
	local function bounds()
		return math.max(0,screen.AbsoluteSize.X-216),math.max(0,screen.AbsoluteSize.Y-frame.AbsoluteSize.Y)
	end
	local function place()
		local x,y=bounds()
		frame.Position=UDim2.fromOffset(window.panelX*x,window.panelY*y)
	end
	function handle:setVisible(on)
		assert(type(on)=="boolean","Expected visibility")
		frame.Visible,window.panelVisible=on,on
		place()
		window.SaveManager:changed()
	end
	function handle:setItems(items)
		assert(type(items)=="table" and #items<=12,"Up to 12 lines")
		for _,item in ipairs(items) do Validate.text(item,"StatusPanel") end
		body:ClearAllChildren()
		for i,line in ipairs(#items==0 and {options.empty or "No entries"} or items) do
			ui:text(body,"Entry"..i,line,0,(i-1)*22,192,22,#items==0 and "Muted" or "SecondaryTextColor",false,12,nil,"Controls",true)
		end
		frame.Size=UDim2.fromOffset(216,43+math.max(1,#items)*22)
		place()
	end
	local a,b
	ui:drag(window,frame,function(p,start)
		local x,y=bounds()
		window.panelX=math.clamp(a+(p.X-start.X)/math.max(x,1),0,1)
		window.panelY=math.clamp(b+(p.Y-start.Y)/math.max(y,1),0,1)
		place()
	end,function() a,b=window.panelX,window.panelY return true end)
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	window.statusPanel=handle
	handle:setItems(options.items or {})
	handle:setVisible(options.visible~=false)
	return handle
end
return StatusPanel
