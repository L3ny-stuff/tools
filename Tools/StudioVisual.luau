-- Client geometry assertions. No network calls or image uploads.
-- Supply a subset of layouts to split slow runs. Always destroys temporary UI.
return function(module, layouts)
	local UI=require(module)
	local Popup=require(module.Components.Popup)
	local results={cases=0,panels=0,sections=0,rows=0,aligned=0,maxEdgeError=0}
	local current,context
	local function inside(child,parent,label)
		local a,b=child.AbsolutePosition,parent.AbsolutePosition
		local x,y=child.AbsoluteSize,parent.AbsoluteSize
		assert(x.X>0 and x.Y>0,label.." zero area")
		assert(a.X>=b.X-2 and a.Y>=b.Y-2 and a.X+x.X<=b.X+y.X+2 and a.Y+x.Y<=b.Y+y.Y+2,
			label.." clipped "..tostring(a-b).." size "..tostring(x).." in "..tostring(y))
	end
	local function separate(a,b,label)
		local p,q=a.AbsolutePosition,b.AbsolutePosition
		local x,y=a.AbsoluteSize,b.AbsoluteSize
		assert(p.X+x.X<=q.X+1 or q.X+y.X<=p.X+1 or p.Y+x.Y<=q.Y+1 or q.Y+y.Y<=p.Y+1,label.." overlap "..tostring(p).." "..tostring(x).." | "..tostring(q).." "..tostring(y))
	end
	local function verify(w,cards)
		inside(w.root,w.viewport,"window")
		inside(w.content,w.root,"scroll area")
		local seen={}
		for _,section in ipairs(cards) do
			local card=section.root
			if card.Parent==w.active.root then inside(card,w.active.root,card.Name)
			else
				local pane=card.Parent
				assert(pane:IsA("ScrollingFrame") and pane.Visible,"hidden column")
				assert(card.Position.X.Offset+card.Size.X.Offset<=pane.Size.X.Offset+1 and
					card.Position.Y.Offset+card.Size.Y.Offset<=pane.CanvasSize.Y.Offset+1,"clipped split column")
			end
			for _,other in ipairs(seen) do separate(card,other,card.Name.."/"..other.Name) end
			table.insert(seen,card)
			results.sections+=1
			local last
			for _,row in ipairs(section.rows) do
				local box=row.root
				if not box.Visible then continue end
				inside(box,card,row.id)
				if row.kind=="Paragraph" then assert(math.abs(box.AbsoluteSize.X/w.scale.Scale-section.width)<2,"paragraph padding") end
				if last then separate(box,last,row.id) end
				last=box
				for _,child in ipairs(box:GetChildren()) do
					if child:IsA("GuiObject") and child.Visible and child.Name~="Drag" and child.Name~="Switch" then
						inside(child,box,row.id.."/"..child.Name)
					end
				end
				results.rows+=1
			end
		end
		if seen[#seen].Parent==w.active.root then assert(w.content.CanvasSize.Y.Offset>=math.floor((seen[#seen].AbsolutePosition.Y-w.active.root.AbsolutePosition.Y+seen[#seen].AbsoluteSize.Y)/w.scale.Scale)-2,"unreachable last row") end
	end
	local function test()
		local custom={base="Horizontal",threshold=420,margin=18,gap=16,
			columns=function(width) return width>=600 and 0.56 or 0.5 end,
			place=function(_,side) return 3-side end}
		local cases=layouts or table.clone(UI.layouts)
		if not layouts then table.insert(cases,custom) end
		for _,layout in ipairs(cases) do
			if layout=="Custom" then layout=custom end
			local name=type(layout)=="table" and "Custom" or layout
			context=name
			local w=UI.new({layout=layout,settingsTab=false,name="VisualTest",animation=0,
				tokens=name=="Custom" and {SectionPadding=18,RowHeight=32,FieldHeight=30,ButtonHeight=34,TrackHeight=9,ThumbSize=15,CheckboxSize=20,LabelGap=11} or nil,
				profileStore={read=function() return nil end,write=function() return true end}})
			current=w
			-- Compact layouts hide a redundant single-page selector. Give the strip
			-- two real pages so every case exercises visible page buttons.
			local tab=w:createTab({text="Checks"})
			local p=tab:createSubTab({text="Main"})
			tab:createSubTab({text="Other"})
			local cards={}
			local menus={}
			for i=1,#UI.types.Section do
				local c=p:createSection({text="Section "..i,type=i,position=i%2==0 and "Left" or "Right"})
				cards[i]=c
				if i>12 then c:createParagraph({text="Longer paragraphs must wrap within the selected card padding."}) end
				if i<=#UI.types.Checkbox then c:createCheckbox({text="Check",type=i,state=true}) end
				if i<=#UI.types.Switch then c:createSwitch({text="Switch",type=i,state=true}) end
				if i<=#UI.types.Slider then
					c:createSlider({text="Level",default=53,type=i})
					c:createRangeSlider({text="Range",default={22,76},type=i})
					c:createInput({text="Title",type=i,default="Hello"})
					if i<=#UI.types.Progress then c:createProgress({text="Progress",type=i,default=35}) end
					local d=c:createDropdown({text="Choice",type=i,list={"Blue","Gold","Green"},default="Blue",search=i%2==0})
					table.insert(menus,d)
				end
				if i<=#UI.types.ColorPicker then table.insert(menus,c:createPicker({text="Color",type=i})) end
				if i<=#UI.types.Divider then
					c:createDivider({type=i})
				end
				if i<=#UI.types.Button then c:createButton({text="Action",type=i,callback=function() end}) end
			end
			w:mount()
			local dock=w.dock
			for _,size in ipairs({{375,740},{810,330},{1300,840}}) do
				w.viewport.Size=UDim2.fromOffset(size[1],size[2])
				task.wait()
				for _,scale in ipairs({65,100,150}) do
					context=name.." "..size[1].."x"..size[2].." @"..scale
					w:setScale(scale)
					task.wait()
					verify(w,cards)
					-- Compare rendered edges, including both split panes or a single stack.
					w:setHeader({subtabs="Page"})
					task.wait()
					local left,right=math.huge,-math.huge
					for _,card in ipairs(cards) do
						local root=card.root
						left=math.min(left,root.AbsolutePosition.X)
						right=math.max(right,root.AbsolutePosition.X+root.AbsoluteSize.X)
					end
					local strip=w.dockUI.tabs
					assert(w.sidebar.Visible and strip.Size.Y.Offset==40 and w.tabRows[1].button.Size.Y.Offset==28 and w.tabRows[2].button.Size.Y.Offset==28,"page tab size")
					local delta=math.max(math.abs(strip.AbsolutePosition.X-left),math.abs(strip.AbsolutePosition.X+strip.AbsoluteSize.X-right))
					assert(delta<=1.01,"misaligned subtab edge by "..delta)
					results.maxEdgeError=math.max(results.maxEdgeError,delta)
					results.aligned+=1
					w:setHeader({subtabs="Dock"})
					task.wait()
					for obj,entry in pairs(w.UI.scaledLabels) do
						if obj.Parent and obj:IsDescendantOf(w.root) then
							local size=w.UI.faces[entry.role].size or entry.size
							assert(entry.limit.MaxTextSize==math.max(9,math.round(size*w.scale.Scale)),"stale text cap")
						end
					end
					assert(w.dock==dock,"temporary fit changed dock")
					if name=="Sidebar" then
						for _,item in ipairs(menus) do
							item:open()
							local panel=w.overlays[1].Panel
							task.wait()
							inside(panel,w.viewport,item.id)
							if item.kind=="ColorPicker" then inside(panel["Apply Color"],panel,item.id.."/Apply") end
							Popup.close(w,1,true)
							results.panels+=1
						end
					end
					results.cases+=1
				end
			end
			w:destroy()
			current=nil
		end
	end
	local ok,err=pcall(test)
	if current then current:destroy() end
	assert(ok,tostring(context).." "..tostring(err))
	return results
end
