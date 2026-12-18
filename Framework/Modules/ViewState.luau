-- Serializable view preferences are separate from control values. Keep entries
-- for pages that have not been constructed yet when taking a new snapshot.
local ViewState = {}
local ColorMotion=require(script.Parent.ColorMotion)

function ViewState.new()
	return {pending = {colorMotion={},sectionDock = {}, sectionTabs = {}, tableSort = {}, paneScroll = {}}, live = {colorMotion={},sectionDock = {}, sectionTabs = {}, tableSort = {}, paneScroll = {}}}
end

function ViewState.read(raw)
	local result = {colorMotion={},sectionDock = {}, sectionTabs = {}, tableSort = {}, paneScroll = {}}
	for kind, entries in pairs(result) do
		if type(raw[kind]) ~= "table" then continue end
		for id, value in pairs(raw[kind]) do
			if type(id) ~= "string" or #id > 512 then continue end
			if kind=="colorMotion" then
				entries[id]=ColorMotion.read(value)
			elseif kind=="sectionDock" then
				if type(value)~="table" or (value.side~=1 and value.side~=2) or type(value.order)~="number" or value.order%1~=0 or value.order<1 or value.order>10000 then continue end
				local p={side=value.side,order=value.order}
				if type(value.x)=="number" and type(value.y)=="number" and value.x>=0 and value.x<=1 and value.y>=0 and value.y<=1 then p.x=value.x p.y=value.y end
				entries[id]=p
			elseif kind=="paneScroll" then
				if type(value)=="number" and value>=0 and value<=1000000 then entries[id]=value end
			elseif kind == "sectionTabs" then
				if type(value) == "string" and #value <= 512 then entries[id] = value end
			elseif type(value) == "number" and value%1 == 0 and math.abs(value) <= 4 and value ~= 0 then
				-- The sign records direction. Positive means ascending.
				entries[id] = value
			end
		end
	end
	return result
end

function ViewState.bind(window, kind, id, instance, read, apply)
	local state = window.viewState
	local live = state.live[kind]
	if live[id] then error("Duplicate " .. kind .. " preference ID " .. id, 2) end
	local entry = {read = read, apply = apply}
	live[id] = entry
	local function detach()
		if live[id] == entry then live[id] = nil end
	end
	instance.Destroying:Connect(detach)
	if window.pageBuild then table.insert(window.pageBuild.undo, detach) end
	local saved = state.pending[kind][id]
	if saved ~= nil then apply(saved) end
	return detach
end

function ViewState.snapshot(state, kind)
	local result = table.clone(state.pending[kind])
	for id, entry in pairs(state.live[kind]) do result[id] = entry.read() end
	if next(result) then return result end
	return nil
end

function ViewState.restore(state, saved)
	state.pending = ViewState.read(saved)
	for kind, entries in pairs(state.live) do
		for id, entry in pairs(entries) do entry.apply(state.pending[kind][id]) end
	end
end

return ViewState
