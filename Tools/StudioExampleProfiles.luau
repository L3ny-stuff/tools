-- Run only on a disposable example with its own memory adapter.
-- Pass the exact adapter supplied as profileStore to the sample constructor.
local Http=game:GetService("HttpService")
local function same(a,b)
	if type(a)~=type(b) then return false end
	if type(a)=="number" then return math.abs(a-b)<1e-5 end
	if type(a)~="table" then return a==b end
	for k,v in pairs(a) do if not same(v,b[k]) then return false end end
	for k in pairs(b) do if a[k]==nil then return false end end
	return true
end

return function(window,adapter)
	local manager=window.SaveManager
	assert(adapter and manager.store==adapter and adapter.label=="Example test","Use a disposable example store")
	local name="Example round trip"
	local original=manager:save(name)
	local imported=Http:JSONDecode(manager:export(name))
	imported.name="Imported example"
	local copy=manager:import(Http:JSONEncode(imported))
	local placement=window.header.subtabs
	if not window.dockEnforced then
		window:setHeader({subtabs=placement=="Page" and "Dock" or "Page"})
	end
	local mutated=0
	for id,value in pairs(original.values) do
		local row=window.Flags[id]
		if row and row.set then
			local before=row.value
			if type(value)=="boolean" and type(row.value)=="boolean" then
				row:set(not value,true)
			elseif row.kind=="Graph" then
				row:setEasing(1,row:getPoints()[1].style=="Sine" and "Linear" or "Sine",true)
			elseif row.kind=="LineChart" then
				row:set(row.value>.5 and .2 or .8,true)
			elseif row.kind=="Slider" and type(value)=="number" then
				row:set(value==0 and 100 or 0,true)
			elseif row.kind=="RangeSlider" and type(value)=="table" then
				row:set({10,67},true)
			elseif row.getTransparency and row.getColor and not row.themeKey then
				row:set(Color3.fromHex("7755DD"),.26,true)
			elseif row.kind=="Input" and type(value)=="string" then
				row:set(value=="A" and "B" or "A",true)
			end
			if not same(before,row.value) then mutated+=1 end
		end
	end
	manager:load(copy)
	assert(window.header.subtabs==placement,"subtab placement")
	local restored=manager:getSavedData(copy)
	local result={mutated=mutated,profiles=1,values=0,temporary=0}
	for _,field in ipairs({"values","popup"}) do
		for id,value in pairs(original[field]) do
			assert(same(value,restored[field][id]),"restore "..field.."."..id)
			result.values+=1
		end
	end
	for id,control in pairs(window.Flags) do
		if not control.save then
			assert(original.values[id]==nil and original.popup[id]==nil,"temporary control "..id)
			result.temporary+=1
		end
	end
	return result
end
