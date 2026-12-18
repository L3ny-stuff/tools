-- Free-position editor. The compact string representation fits Leny/1's
-- existing list format. Public methods and callbacks use independent points.
local Validate=require(script.Parent.Parent.Modules.Validate)
local Snap=require(script.Parent.Parent.Modules.SliderState).snap
local View=require(script.Parent.Parent.Views.Graph)
local TweenService=game:GetService("TweenService")
local Graph={styles={"Linear","Sine","Quad","Cubic","Quart","Quint","Back","Bounce","Circular","Elastic","Exponential","Step"}}
local function clone(points)
	local t={}
	for i,p in ipairs(points) do t[i]=table.clone(p) end
	return t
end
local function encode(points)
	local t={}
	for i,p in ipairs(points) do t[i]=string.format("%.17g|%.17g|%s",p.x,p.y,p.style) end
	return t
end
function Graph.create(w,s,o)
	Validate.options(o,"Graph",true)
	local lo,hi=Validate.number(o.min or 0,o.text),Validate.number(o.max or 1,o.text)
	assert(hi>lo,"Graph max must exceed min")
	if o.step then assert(Validate.number(o.step,o.text)>0,"Step must be positive") end
	local function parse(data)
		assert(type(data)=="table" and #data>=2 and #data<=16,"Use 2 to 16 points")
		for key in pairs(data) do assert(type(key)=="number" and key%1==0 and key>=1 and key<=#data,"Dense point list required") end
		local points={}
		for i=1,#data do
			local point=data[i]
			if type(point)=="string" then
				local x,y,style=point:match("^([^|]+)|([^|]+)|(%a+)$")
				point={x=tonumber(x),y=tonumber(y),style=style}
			elseif type(point)=="number" then point={x=(i-1)/(#data-1),y=point} end
			assert(type(point)=="table","Invalid point")
			local p={x=Validate.number(point.x,o.text),y=Validate.number(point.y,o.text),style=point.style or "Linear"}
			assert(p.x>=0 and p.x<=1 and p.y>=lo and p.y<=hi and table.find(Graph.styles,p.style),"Invalid graph coordinates or easing")
			if o.step then p.y=Snap(p.y,lo,hi,o.step) end
			assert(i==1 or p.x-points[i-1].x>=.000099,"X coordinates must increase")
			points[i]=p
		end
		assert(points[1].x==0 and points[#points].x==1,"Anchor the first and last points at 0 and 1")
		return points
	end
	local points=parse(o.points or o.default or {lo,(lo+hi)/2,hi})
	local config=table.clone(o)
	if o.callback then config.callback=function(_,control) o.callback(control:getPoints(),control) end end
	local row=s:row(config,230,"Graph")
	local undo,redo={},{}
	local draw
	row.index=1 row.min=lo row.max=hi row.styles=Graph.styles
	row.validateSelection=parse
	function row:getPoints() return clone(points) end
	row.getValue=row.getPoints
	function row:sample(x)
		x=math.clamp(Validate.number(x,o.text),0,1)
		for i=2,#points do
			local b,a=points[i],points[i-1]
			if x<=b.x then
				local t=(x-a.x)/(b.x-a.x)
				local f=if a.style=="Step" then (if t>=1 then 1 else 0) else TweenService:GetValue(t,Enum.EasingStyle[a.style],Enum.EasingDirection.InOut)
				return math.clamp(a.y+(b.y-a.y)*f,lo,hi)
			end
		end
		return points[#points].y
	end
	local function push(stack)
		if #stack>=32 then table.remove(stack,1) end
		table.insert(stack,points)
	end
	local function publish(nextPoints,silent)
		points=nextPoints row.index=math.clamp(row.index,1,#points)
		draw(points) row:commit(encode(points),silent)
	end
	function row:set(data,silent)
		local nextPoints=parse(data)
		if w.restoring then table.clear(undo) table.clear(redo)
		elseif not self.gesture then push(undo) table.clear(redo) end
		publish(nextPoints,silent)
	end
	row.setPoints=row.set
	function row:setPoint(i,x,y,silent)
		local list=self:getPoints()
		local p=assert(list[i],"Invalid point")
		p.x=x p.y=y self:set(list,silent)
	end
	function row:setEasing(i,style,silent)
		assert(i>=1 and i<#points,"Select an outgoing segment")
		local list=self:getPoints() list[i].style=style self:set(list,silent)
	end
	function row:addPoint(x,y,silent)
		assert(#points<16,"Point limit reached")
		local list=self:getPoints()
		local idx=2
		while idx<#list and list[idx].x<x do idx+=1 end
		table.insert(list,idx,{x=x,y=y or self:sample(x),style=list[idx-1].style})
		local data=parse(list) self.index=idx self:set(data,silent)
	end
	function row:removePoint(i,silent)
		assert(i>1 and i<#points and i%1==0,"Endpoints are fixed")
		local data=self:getPoints() table.remove(data,i) self.index=i-1 self:set(data,silent)
	end
	function row:undo()
		if #undo==0 then return false end
		push(redo) publish(table.remove(undo)) return true
	end
	function row:redo()
		if #redo==0 then return false end
		push(undo) publish(table.remove(redo)) return true
	end
	function row:beginGesture(index)
		self.index=index self.gesture=points draw(points)
	end
	function row:endGesture(commit)
		local start=self.gesture self.gesture=nil
		if not start then return end
		if not commit then publish(start) return end
		if start~=points then
			if #undo>=32 then table.remove(undo,1) end
			table.insert(undo,start) table.clear(redo)
		end
	end
	function row:setExpanded(on)
		self.expanded=on==true self.height=self.expanded and 348 or 230
		self.owner.layoutHeight=nil draw(points) w:layout()
	end
	draw=View(w,row,o)
	publish(points,true)
	return row
end
return Graph
