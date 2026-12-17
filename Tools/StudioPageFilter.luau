-- Verify an editable page filter against all layout policies, including independent panes.
return function(module)
	local Library=require(module)
	local tests,layouts=0,0
	for _,layout in ipairs(Library.layouts) do
		local w=Library.new({layout=layout,settingsTab=false,pageAnimation="Instant",animation=0,
			profileStore={read=function() end,write=function() return true end}})
		local ok,err=pcall(function()
			local tab=w:createTab({text="Display"})
			local a=tab:createSection({text="Test"})
			local b=tab:createSection({text="Alt",position="Right"})
			local item=a:createSlider({text="Speed",id="speed",default=42})
			local other=b:createCheckbox({text="Speed limits",id="limit",state=true})
			for i=1,25 do
				a:createLabel({text="Data "..i})
				b:createLabel({text="Info "..i})
			end
			w:mount()
			for _,size in ipairs({{375,740},{810,330},{1300,840}}) do
				w.viewport.Size=UDim2.fromOffset(size[1],size[2])
				task.wait()
				w:setScale(size[1]==375 and 150 or 100)
				task.wait()
				w.content.CanvasPosition=Vector2.new(0,200)
				local panes=w.active.panes or {}
				for _,pane in ipairs(panes) do pane.CanvasPosition=Vector2.new(0,200) end
				task.wait()
				local scroll,saved=w.content.CanvasPosition.Y,{}
				for i,pane in ipairs(panes) do saved[i]=pane.CanvasPosition.Y end
				w:filterPage("speed","Slider")
				task.wait()
				assert(w.pageFilterHost.Visible and w.pageFilterHost.Bar.Query.AbsoluteSize.X>15,"Filter field too small")
				assert(a.root.Visible and item.root.Visible and not b.root.Visible and not other.root.Visible)
				assert(w:getNavigation().scroll==scroll,"Temporary scroll saved")
				item:set(76,true)
				w:clearPageFilter()
				task.wait()
				assert(item.value==76 and other.value and other.root.Visible and b.root.Visible)
				assert(math.abs(w.content.CanvasPosition.Y-scroll)<1,"Content scroll was lost")
				for i,pane in ipairs(panes) do assert(math.abs(saved[i]-pane.CanvasPosition.Y)<1,"Pane scroll was lost") end
				tests+=1
			end
			w:setHeader({format="Hidden"})
			w:filterPage("speed","Checkbox")
			assert(w.pageFilterHost.Visible and not item.root.Visible)
			w:setHeader({search=false})
			assert(not w.pageFilterOpen and item.root.Visible)
		end)
		w:destroy()
		assert(ok,layout.." "..tostring(err))
		layouts+=1
	end
	return {layouts=layouts,checks=tests}
end
