-- One schema for the public setters, Settings and imported profiles.
local Options = {
	fields = {"FPS", "Ping", "Time", "Date", "Build"},
	styles = {"Classic", "Bevel", "Capsule"},
	effects = {"Still", "Wave", "Glimmer", "Wave + glimmer"},
}

function Options.readFields(raw)
	if type(raw) ~= "table" then return nil end
	local list = {}
	for i, value in pairs(raw) do
		if type(i) ~= "number" or i < 1 or i > #Options.fields or i%1 ~= 0 or not table.find(Options.fields, value) then return nil end
		list[i] = value
	end
	local seen = {}
	for i = 1, #Options.fields do
		if list[i] then
			if (i > 1 and not list[i-1]) or seen[list[i]] then return nil end
			seen[list[i]] = true
		end
	end
	return list
end

return Options
