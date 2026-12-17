-- Play client. Pass true for a live touch fixture and call session:destroy() afterwards.
-- The default run checks control behavior and persistence at four mobile sizes.
return function(module,interactive)
	local Library=require(module)
	local raw
	local w=Library.new({name="MobileControls",title="Mobile controls",sizeX=690,sizeY=570,
		settingsTab=false,animation=0,pageAnimation="Instant",profileStore={
			read=function() return raw end,write=function(value) raw=value return true end}})
	local s={window=w,touches={},presses=0}
	local events={}
	function s:destroy()
		for _,connection in ipairs(events) do connection:Disconnect() end
		w:destroy()
	end
	local function run()
		local tab=w:createTab({text="Controls",icon="grid"})
		local left=tab:createSection({text="Adjust",position="Left"})
		local right=tab:createSection({text="Choose",position="Right"})
		local blue=Color3.fromRGB(64,135,245)
		local rows={}
		s.rows=rows
		rows.check=left:createCheckbox({id="check",text="Checkbox",state=false})
		rows.toggle=left:createToggle({id="toggle",text="Toggle",state=false})
		rows.slider=left:createSlider({id="slider",text="Volume",min=0,max=100,default=20})
		rows.range=left:createRangeSlider({id="range",text="Range",min=0,max=100,default={20,80}})
		rows.choice=right:createDropdown({id="choice",text="Mode",values={"Day","Night","Auto"},default="Day"})
		rows.color=right:createPicker({id="color",text="Color",default=blue})
		rows.input=right:createInput({id="input",text="Name",placeholder="Enter text"})
		rows.button=right:createButton({text="Test button",callback=function()
			s.presses+=1
			rows.button.root:SetAttribute("Presses",s.presses)
		end})
		local more=tab:createSection({text="Scroll test",position="Right"})
		for i=1,24 do more:createLabel({text="Item "..i}) end
		local bottom=more:createLabel({text="End of list"})
		w:mount()
		task.wait()
		local root=w.root
		local scroller=bottom.root:FindFirstAncestorWhichIsA("ScrollingFrame")
		assert(scroller,"Missing scroll area")
		s.scroller=scroller
		local position,size
		function s:begin()
			position,size=root.AbsolutePosition,root.AbsoluteSize
			self.presses=0
			table.clear(self.touches)
			scroller.CanvasPosition=Vector2.zero
		end
		function s:read()
			local range=rows.range:getValue()
			return {check=rows.check.value,toggle=rows.toggle.value,slider=rows.slider.value,
				low=range[1],high=range[2],choice=rows.choice.value,color=rows.color:getColor():ToHex(),
				input=rows.input.value,presses=self.presses,scroll=math.round(scroller.CanvasPosition.Y),
				stable=position==root.AbsolutePosition and size==root.AbsoluteSize and not w.drag,
				touches=table.clone(self.touches)}
		end
		local function values(changed)
			rows.check:set(changed,true)
			rows.toggle:set(changed,true)
			rows.slider:set(changed and 72 or 20,true)
			rows.range:set(changed and {35,70} or {20,80},true)
			rows.choice:set(changed and "Night" or "Day",true)
			rows.color:set(changed and Color3.fromRGB(240,120,55) or blue,0,true)
			rows.input:set(changed and "Mobile" or "",true)
		end
		function s:verify(profile)
			local before=self:read()
			assert(before.stable,"A control moved or resized the window or left a drag active")
			assert(before.check and before.toggle and before.slider~=20,"Checkbox, toggle or slider unchanged")
			assert(before.low~=20 and before.high~=80 and before.low<before.high,"Move both range handles")
			assert(before.choice=="Night" and before.color~=blue:ToHex(),"Choose Night and apply a new color")
			assert(before.input~="" and before.presses==1 and before.scroll>0,"Enter text, press once and scroll")
			if interactive then
				for name in pairs(rows) do assert(self.touches[name],"No touch reached "..name) end
				assert(self.touches.scroll,"No touch reached the scrolling list")
			end
			local name=profile or "Touch"
			w.SaveManager:save(name)
			values(false)
			w.SaveManager:load(name)
			task.wait()
			local after=self:read()
			for _,key in ipairs({"check","toggle","slider","low","high","choice","color","input","presses","stable"}) do
				assert(before[key]==after[key],key.." changed on reload")
			end
			w.SaveManager:remove(name)
			return before
		end
		if interactive then
			s:begin()
			local function watch(name,obj)
				table.insert(events,obj.InputBegan:Connect(function(e)
					if e.UserInputType==Enum.UserInputType.Touch then s.touches[name]=true end
				end))
			end
			for name,row in pairs(rows) do
				watch(name,row.root)
				for _,o in ipairs(row.root:GetDescendants()) do
					if o:IsA("GuiObject") and o.Active then watch(name,o) end
				end
			end
			watch("scroll",scroller)
			return s
		end
		local report={input="Programmatic",views={}}
		for name,v in pairs({phonePortrait={390,736},phoneLandscape={750,323},tabletPortrait={768,966},tabletLandscape={1024,710}}) do
			root.Parent.Size=UDim2.fromOffset(v[1],v[2])
			task.wait()
			w:applyLayout({x=.5,y=.5})
			task.wait()
			s:begin()
			for id,row in pairs(rows) do
				local p,extent=row.root.AbsolutePosition-root.AbsolutePosition,row.root.AbsoluteSize
				assert(extent.X>0 and extent.Y>0 and p.X>=-1 and p.X+extent.X<=root.AbsoluteSize.X+1,name.." clipped "..id)
				local y=row.root.AbsolutePosition.Y-scroller.AbsolutePosition.Y
				assert(y>=-1 and y+extent.Y<=scroller.AbsoluteSize.Y+1,name.." requires scrolling to reach "..id)
			end
			values(true)
			rows.button:press()
			scroller.CanvasPosition=Vector2.new(0,80)
			task.wait()
			report.views[name]=s:verify(name)
		end
		return report
	end
	local ok,result=xpcall(run,debug.traceback)
	if not ok or not interactive then s:destroy() end
	assert(ok,result)
	return result
end
