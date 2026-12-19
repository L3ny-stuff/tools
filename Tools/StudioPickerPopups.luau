-- Run on a Studio client. Every menu hosts every editor and block order.
return function(module,quick)
	local L=require(module)
	local Popup=require(module.Components.Popup)
	local report={menus=0,profiles=0,layouts=0,small=0,invalid=0}
	local windows={}
	local function make(design)
		local w=L.new({name="PopupCheck"..#windows,animation=0,appearanceSettings=true,saveDesign=true,
			designProfile=design,livePreview=true,profileStore={read=function() end,write=function() return true end}})
		table.insert(windows,w)
		local c=w:createTab({text="Demo"}):createSubTab({text="Open"}):createSection({text="Colors"})
		for i=1,#L.types.ColorPicker do c:createPicker({id="p"..i,text="Color "..i,type=i,default=Color3.fromHex("53A2FB")}) end
		local pinned=c:createPicker({id="pinned",text="Pinned",popupType=not design and 7 or nil})
		w:mount()
		return w,c,pinned
	end
	local special={"Title","CurrentColor","Before","Quick24","Shade8","Harmony5","HueCore","Mixer3","Opacity","Title","TextSurface2","EditorTabs","EditorTabs"}
	local function check(w,p,i)
		local before,alpha=p:getColor(),p:getTransparency()
		p:open()
		local panel=w.overlays[1].Panel
		assert(panel:GetAttribute("PopupType")==i and panel:FindFirstChild(special[i]),"missing popup "..i)
		local size=panel.Size
		for _,o in ipairs(panel:GetChildren()) do
			if o:IsA("GuiObject") then
				local x,y=o.Position.X.Offset,o.Position.Y.Offset
				assert(x>=0 and y>=0 and x+o.Size.X.Offset<=size.X.Offset+1 and y+o.Size.Y.Offset<=size.Y.Offset+1,
					"outside "..i.."/"..tostring(p.type).."/"..o.Name.." at "..x..","..y)
			end
		end
		if i==9 then assert(panel:FindFirstChild("Transparency").Size.Y.Offset>100) end
		assert(panel.Value.TextBox.Text~="" and panel["Apply Color"].Visible and panel["Reset Color"].Visible)
		local fit=panel:GetAttribute("Fit")
		assert(fit>0 and fit<=1 and size.X.Offset*fit*w.scale.Scale<=w.viewport.AbsoluteSize.X+1)
		assert(size.Y.Offset*fit*w.scale.Scale<=w.viewport.AbsoluteSize.Y+1)
		Popup.close(w,1,true)
		assert(not w.colorDraft and p:getColor()==before and p:getTransparency()==alpha)
	end
	local function run()
		local w,c,pinned=make()
		local f=w.Flags
		assert(w.pickerPopupType==1 and #L.pickerPopupTypes==13)
		for _,id in ipairs({0,14,-2,1.5,"3",false}) do
			assert(not pcall(function() w:setPickerPopupType(id) end))
			assert(not pcall(function() c:createPicker({text="Bad",id="bad",popupType=id}) end))
			assert(not f.bad and w.pickerPopupType==1)
			report.invalid+=1
		end
		assert(w:openSettings("Color picker"))
		local picker=assert(f["picker.popupType"])
		for i,name in ipairs(L.pickerPopupTypes) do
			picker:set(name)
			assert(w.pickerPopupType==i and f["picker.preview"].popupType==nil)
			check(w,f["picker.preview"],i)
			w.SaveManager:save("Menu "..i)
			w:setPickerPopupType(i==1 and 2 or 1)
			w.SaveManager:load("Menu "..i)
			assert(w.pickerPopupType==i and picker.value==name)
			report.profiles+=1
		end
		w:selectTab(1)
		for i=1,#L.pickerPopupTypes do
			w:setPickerPopupType(i)
			for j=1,(quick and 1 or #L.pickerOrders) do
				w:setPickerOrder(j)
				for n=1,(quick and 1 or #L.types.ColorPicker) do
					check(w,f["p"..n],i)
					report.menus+=1
				end
				task.wait()
			end
			report.layouts+=1
		end
		check(w,pinned,7)
		local b,_,q=make(w:exportDesign())
		assert(b.pickerPopupType==13 and q.popupType==7)
		check(b,q,7)
		report.design=true
		for _,dims in ipairs({{375,740},{810,330},{320,480}}) do
			b.viewport.Size=UDim2.fromOffset(dims[1],dims[2])
			task.wait() task.wait()
			for i=1,#L.pickerPopupTypes do
				b:setPickerPopupType(i)
				check(b,b.Flags.p8,i)
				report.small+=1
			end
		end
		assert(not require(module.Modules.Layout).read({pickerPopupType=22}).pickerPopupType)
	end
	local ok,err=xpcall(run,debug.traceback)
	for _,w in ipairs(windows) do w:destroy() end
	assert(ok,err)
	return report
end
