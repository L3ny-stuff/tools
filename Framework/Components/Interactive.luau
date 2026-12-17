-- A single source of truth for the controls with custom drawing surfaces.
-- Names are presentation. Stable item IDs are the only values in a profile.
local Modules = script.Parent.Parent.Modules
local Validate = require(Modules.Validate)
local Variants = require(Modules.Variants)
local Views = script.Parent.Parent.Views
local Interactive = {}
local function array(t,where,lo,hi)
	Validate.expect(type(t)=="table" and #t>=lo and #t<=hi,where,"expected "..lo.." to "..hi.." entries")
	for i in pairs(t) do
		Validate.expect(type(i)=="number" and i%1==0 and i>=1 and i<=#t,where,"expected a dense array")
	end
end
local function copy(t)
	return type(t)=="table" and table.clone(t) or t
end

function Interactive.create(window,section,options,definition)
	local kind=definition.kind
	Validate.options(options,kind,true)
	local name=options.text
	options=Variants.restore(section,options,kind)
	local spec=table.clone(options)
	spec.type=Variants.get(window,options,kind) or (Variants.catalog[kind][1] and 1)
	local items,byId,values={},{},{}
	local count=0
	local initial=options.default
	if kind=="Curve" then
		initial=initial or {1,.7,.48,.15,.02,.08}
		array(initial,name,2,definition.limit)
		count=#initial
		spec.min=Validate.number(options.min or 0,name)
		spec.max=Validate.number(options.max or 1,name)
		Validate.expect(spec.min<spec.max,name,"max must exceed min")
		if spec.step then Validate.expect(Validate.number(spec.step,name)>0,name,"step must be positive") end
		if spec.labels then
			array(spec.labels,name,2,6)
			for _,v in ipairs(spec.labels) do Validate.text(v,name) end
		end
	else
		local source=options.items
		array(source,name,1,definition.limit)
		for i,raw in ipairs(source) do
			local item=type(raw)=="string" and {id=raw} or raw
			Validate.expect(type(item)=="table",name,"expected item records")
			item=table.clone(item)
			local id=Validate.text(item.id,name..".id")
			Validate.expect(not byId[id],name,"duplicate item "..id)
			item.text=Validate.text(item.text or id,name)
			if item.image then Validate.text(item.image,name) end
			if item.icon then Validate.text(item.icon,name) end
			if item.color then Validate.expect(typeof(item.color)=="Color3",name,"invalid Color3") end
			if item.group then Validate.text(item.group,name) end
			if kind=="BarChart" then Validate.expect(Validate.number(item.value,name)>=0,name,"use nonnegative values") end
			byId[id],items[i]=item,item
			values[i]=id
		end
		if initial==nil then initial=values[1] end
	end
	if spec.render then Validate.expect(type(spec.render)=="function",name,"render must be a function") end
	local function validate(v)
		if kind=="Curve" then
			array(v,name,count,count)
			for _,n in ipairs(v) do
				Validate.number(n,name)
				Validate.expect(n>=spec.min and n<=spec.max,name,"curve point out of range")
			end
		else
			Validate.expect(byId[v]~=nil,name,"unknown item "..tostring(v))
		end
	end
	validate(initial)
	local height=definition.height
	local row=section:row(spec,height,kind)
	row.type=spec.type
	local Finishes=require(Views.Finishes)
	spec.type=Finishes.base(kind,row.type)
	row.geometry=spec.type
	row.validateSelection=validate
	row.searchText=options.text.." "..table.concat(values," ")
	row.items=items
	local ui=window.UI
	local header=ui:text(row.root,"Caption",options.text,0,0,ui:span(),21,"SecondaryTextColor",false,12,nil,"Controls",true)
	row.header=header
	local render
	function row:getValue() return copy(self.value) end
	function row:set(v,silent)
		validate(v)
		v=copy(v)
		if kind=="Curve" and spec.step then
			local snap=require(Modules.SliderState).snap
			for i,n in ipairs(v) do v[i]=snap(n,spec.min,spec.max,spec.step) end
		end
		render(v,silent)
		self:commit(v,silent)
	end
	function row:select(id,silent)
		assert(byId[id],"Unknown item")
		self:set(id,silent)
	end
	if kind=="Curve" then render=require(Views.Curve)(window,row,spec,count)
	else render=require(Views.Collections)[kind](window,row,spec,items,byId) end
	if row.type~=spec.type then
		local target=({Curve="Graph",ItemGrid="Tiles",BarChart="Plot"})[kind] or "Choices"
		Finishes.apply(ui,row.root[target],kind,row.type)
	end
	row:set(initial,true)
	row.initial=copy(row.value)
	return row
end

return Interactive
