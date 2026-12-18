-- Independent of VirtualInput. Includes layout and data validation on a fresh consumer.
return function(module)
	local L=require(module)
	local Http=game:GetService("HttpService")
	local report={us={},checks=0,layouts=0}
	local windows={}
	local function check(value,name)
		assert(value,name) report.checks+=1
	end
	local function fails(fn) check(not pcall(fn),"Accepted invalid input") end
	local function measure(key,fn)
		for i=1,3 do fn(i) end
		local t=os.clock()
		for i=1,50 do fn(i) end
		report.us[key]=math.round((os.clock()-t)*2000000)/100
	end
	local function make()
		local raw
		local w=L.new({name="Editing",sectionDocking=true,animation=0,pageAnimation="Instant",sizeX=880,sizeY=660,settingsTab=true,appearanceSettings=true,
			profileStore={read=function() return raw end,write=function(data) raw=data return true end}})
		table.insert(windows,w)
		local tab=w:createTab({text="Data"})
		local a=tab:createSection({text="A",id="card.a"})
		local b=tab:createSection({text="B",id="card.b",position="Right"})
		local c=tab:createSection({text="C",id="card.c"})
		local d=tab:createSection({text="Static",id="static",dockable=false,position="Right"})
		d:createToggle({text="Fixed"})
		local g=a:createGraph({text="Envelope",id="envelope",step=.05,default={0,.5,1},callback=function(values) values[1].y=100 end})
		local line=b:createLineChart({text="Samples",id="series",limit=4,series={{name="Low",values={1,2,3}},{name="High",values={3,2,1}}}})
		c:createCurve({text="Classic",id="legacy",default={.3,.7}})
		w:mount() task.wait()
		local nav=w:getNavigation() w:openSettings("General") w:restoreNavigation(nav) task.wait()
		check(d.grip==nil and w.sectionLockControl~=nil,"Dock settings")
		return w,a,b,c,g,line
	end
	local function test()
		local w,a,b,c,g,line=make()
		local original=g:getPoints() original[1].y=9
		check(g:sample(0)==0 and g:sample(.5)==.5 and g:sample(1)==1,"Sample isolation")
		g:addPoint(.25,.63) check(math.abs(g:getPoints()[2].y-.65)<.001,"Snap")
		for _,style in ipairs(g.styles) do
			g:setEasing(1,style)
			for i=0,10 do local n=g:sample(i*.1) check(n>=0 and n<=1,style) end
		end
		g:setEasing(1,"Sine") g:removePoint(2)
		check(g:undo() and #g:getPoints()==4 and g:redo() and #g:getPoints()==3,"History")
		g:undo()
		fails(function() g:setPoint(2,.5,.5) end)
		fails(function() g:removePoint(1) end)
		fails(function() g:setEasing(1,"Bad") end)
		fails(function() g:set({0,0/0,1}) end)
		fails(function() g:set({"0|0|Linear","2|0|Linear"}) end)
		fails(function() a:dock("Top") end)
		fails(function() a:dock(1,99) end)
		fails(function() a:float(0/0,0) end)
		fails(function() line:setSeries({{name="A",values={1}}}) end)
		fails(function() line:append({0,"invalid"}) end)
		line:append({4,0}) line:append({5,-1})
		check(line:sample(0)[1]==2 and line:sample(1)[2]==-1,"Bounded samples")
		line:set(.25)
		c:dock("Right",1) b:float(.85,.25) w:setSectionsLocked(true)
		local store=w.SaveManager
		store:save("Editor")
		local json=store:export("Editor")
		report.bytes=#json
		local other,x,y,z,graph,chart=make()
		local sm=other.SaveManager sm:import(json) sm:load("Editor")
		check(graph:getPoints()[1].style=="Sine" and #graph:getPoints()==4,"Point restore")
		check(not graph:undo() and chart.value==.25 and chart:sample(0)[1]==1,"History or samples leaked")
		check(other.sectionsLocked and not x.grip.Visible and z.dockSide==2 and z.dockOrder==1,"Column order")
		check(y.floating and y.floatPane.Visible and math.abs(y.floating.X-.85)<.001,"Float restore")
		other:resetSectionLayout() other:setSectionsLocked(false)
		check(not y.floating and y.root.Parent==y.dockPage.root and z.dockSide==1 and x.grip.Visible,"Restore defaults")
		for _,layout in ipairs(L.layouts) do
			other:setLayoutMode(layout)
			z:dock("Right",1) x:float(.35,.55)
			check(x.floatPane.Visible and x.floatPane.AbsoluteSize.X>0 and z.root.AbsoluteSize.X>0,layout)
			x:resetDock() z:resetDock()
			report.layouts+=1
		end
		w:setSectionsLocked(false) w:resetSectionLayout()
		measure("sectionMove",function(i) c:dock(i%2+1,1) end)
		measure("graphEdit",function(i) g:setPoint(2,.25,(i%19)*.05,true) end)
		measure("sample",function(i) g:sample(i/51) end)
		measure("append",function(i) line:append({i,50-i}) end)
		local n=#line.root:GetDescendants()
		for i=1,50 do line:append({i,-i}) end
		check(n==#line.root:GetDescendants(),"Unbounded chart instances")
		return report
	end
	local ok,result=xpcall(test,debug.traceback)
	for _,w in ipairs(windows) do w:destroy() end
	if not ok then error(result,0) end
	return result
end
