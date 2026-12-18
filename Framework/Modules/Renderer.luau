-- Controllers own input semantics and saved data. A per-window view can replace
-- individual drawing functions without mutating the shared module table.
local Validate=require(script.Parent.Validate)
local Renderer={}
local methods={
	Button={button=true}, Toggle={mount=true}, Switch={mount=true}, Checkbox={mount=true},
	Slider={track=true,field=true}, RangeSlider={track=true,field=true},
	Dropdown={mount=true,open=true}, ColorPicker={swatch=true,height=true,create=true,open=true},
}
local function checked(name,patch)
	local supported=assert(methods[name],"Unknown renderer "..tostring(name))
	assert(type(patch)=="table","Expected a renderer table for "..name)
	for key,fn in pairs(patch) do
		assert(supported[key] and type(fn)=="function","Invalid renderer hook "..name.."."..tostring(key))
	end
	return patch
end
function Renderer.prepare(renderers)
	if renderers==nil then return nil end
	assert(type(renderers)=="table","Expected a table of renderers")
	local out={}
	for name,patch in pairs(renderers) do out[name]=table.freeze(table.clone(checked(name,patch))) end
	return table.freeze(out)
end
function Renderer.resolve(window,options,name,base,fallback)
	if options.renderer==false then return base end
	local views=window.renderers
	local global=views and (views[name] or (fallback and views[fallback]))
	local localView=options.renderer
	if not global and localView==nil then return base end
	local view=setmetatable({},{__index=base})
	if global then for k,v in pairs(global) do view[k]=v end end
	if localView~=nil then for k,v in pairs(checked(name,localView)) do view[k]=v end end
	return view
end

-- Single-value controls can introduce a completely different view. The renderer
-- receives a controller setter so pointer and keyboard edits take the same path.
local function valid(value)
	local kind=type(value)
	return kind=="boolean" or kind=="string" or (kind=="number" and math.abs(value)<math.huge)
end
function Renderer.control(section,options)
	Validate.options(options,"createControl",true)
	local initial=options.default
	assert(valid(initial),"Use a boolean, finite number or string default")
	assert(type(options.render)=="function","Provide render(context)")
	local height=Validate.number(options.height or 24,"height")
	assert(height>0 and height<=4096,"Invalid row height")
	local function validate(value)
		assert(type(initial)==type(value) and valid(value),"Invalid value for "..options.text)
		if options.validate then assert(options.validate(value),"Rejected value for "..options.text) end
	end
	validate(initial)
	local window=section.window
	local row=section:row(options,height,"Custom")
	row.validateSelection=validate
	local ctx={root=row.root,control=row,window=window,ui=window.UI,theme=window.Theme,options=options}
	local view
	local connections={}
	local disposed=false
	function ctx:connect(signal,callback)
		assert(not disposed,"Renderer has been released")
		local c=signal:Connect(callback)
		table.insert(connections,c)
		return c
	end
	function ctx:set(value,silent) row:set(value,silent) end
	function row:set(value,silent)
		assert(not disposed,"Renderer has been released")
		validate(value)
		view:paint(value,silent==true)
		self:commit(value,silent)
	end
	function row:getValue() return self.value end
	function row:fit(width) if view.fit then view:fit(width) end end
	local function release()
		if disposed then return end
		disposed=true
		for _,c in ipairs(connections) do c:Disconnect() end
		table.clear(connections)
		if type(view)=="table" and view.destroy then view:destroy() end
	end
	row.releaseRenderer=release
	row.root.Destroying:Connect(release)
	local ok,reason=pcall(function()
		view=options.render(ctx)
		assert(type(view)=="table" and type(view.paint)=="function","Return a view with paint(self, value, silent)")
		row.view=view
		row:set(initial,true)
	end)
	if not ok then
		if not window.pageBuild then
			window.Flags[row.id]=nil
			local index=table.find(section.rows,row)
			if index then table.remove(section.rows,index) end
			if row.rule then row.rule:Destroy() end
			row.root:Destroy()
		end
		release()
		error(reason,0)
	end
	return row
end
return Renderer
