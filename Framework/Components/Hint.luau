-- One optional hover explanation at a time, with a fallback for narrow windows.
local Hint = {}
function Hint.attach(window,control,text)
	local UI, trigger = window.UI,control.root
	local pending
	local function leave()
		pending=nil
		if window.hint and window.hint.owner==trigger then
			window.hint.panel:Destroy()
			window.hint=nil
		end
	end
	trigger.MouseLeave:Connect(leave)
	trigger.Destroying:Connect(leave)
	trigger.MouseEnter:Connect(function()
		local token={}
		pending=token
		task.delay(0.55,function()
			if not window.screenGui.Parent or pending~=token or not trigger.Parent or not trigger.Visible or window.hidden or window.dismissConfirmation or #window.overlays>0 then return end
			if window.hint then window.hint.panel:Destroy() end
			local root,scale=window.root,window.scale.Scale
			local width=258
			local top=math.clamp((trigger.AbsolutePosition.Y-root.AbsolutePosition.Y)/scale-10,8,window.sizeY-116)
			local x=window.sizeX+7
			if root.AbsolutePosition.X+(x+width)*scale>window.viewport.AbsoluteSize.X then
				x=root.AbsolutePosition.X>(width+7)*scale and -width-7 or math.clamp((trigger.AbsolutePosition.X-root.AbsolutePosition.X)/scale,8,window.sizeX-width-8)
				if x>=0 then top=top>130 and top-114 or top+43 end
			end
			local panel=UI:box(root,"Help",x,top+5,width,102,"Window",11)
			window.hint={owner=trigger,panel=panel}
			panel.ZIndex=9
			UI:outline(panel)
			UI.surfaces:attach(panel,"popups",12)
			UI:text(panel,"Heading",control.text,12,7,width-24,23,"PrimaryTextColor",false,15,nil,"Section titles",true)
			local body=UI:text(panel,"Description",text,12,32,width-24,60,"SecondaryTextColor",false,14)
			body.TextWrapped,body.TextYAlignment=true,Enum.TextYAlignment.Top
			body.TextTruncate=Enum.TextTruncate.None
			body.AutomaticSize=Enum.AutomaticSize.Y
			body.Size=UDim2.fromOffset(width-24,0)
			panel.AutomaticSize=Enum.AutomaticSize.Y
			panel.Size=UDim2.fromOffset(width,0)
			UI:make("UIPadding",panel,{PaddingBottom=UDim.new(0,12)})
			UI.Motion:play(panel,0.18,{Position=UDim2.fromOffset(x,top)})
		end)
	end)
end
return Hint
