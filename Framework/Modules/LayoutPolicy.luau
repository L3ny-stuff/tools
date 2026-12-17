-- A policy owns navigation, wrapping, column ratio and gaps. Layouts are
-- registered per library module. Inline policies stay local to the window.
local Validate = require(script.Parent.Validate)
local layouts = script.Parent.Parent.Layouts
local policies = {
	Sidebar = require(layouts.Sidebar), Horizontal = require(layouts.Horizontal),
	Floating = require(layouts.Floating), Minimal = require(layouts.Minimal),
	Dashboard = require(layouts.Dashboard),
}
local Policy = {contentInset=2}

-- Page-relative edges shared by the section grid and the page subtab holder.
-- Content starts inside the page. The trailing pixel clears the card outline.
function Policy.sectionInsets(window)
	local margin=window.design.PagePadding or window.layoutPolicy.margin or 11
	return Policy.contentInset+margin,margin+1
end
local bounds = {railRatio={.16,.3},gap={0,40}, margin={4,36}, threshold={340,1600}, ratio={0.2,0.8}, minColumn={160,480}}
local switches = {splitScroll=true, balance=true, singleColumn=true, compact=true, centerWithDock=true}
local function normalize(input)
	Validate.expect(type(input) == "table", "layout", "pass a layout name or policy table")
	local base = input.base or "Sidebar"
	Validate.expect(policies[base] ~= nil, "layout.base", "unknown layout " .. tostring(base))
	local policy = table.clone(policies[base])
	for key,value in pairs(input) do
		local name = "layout." .. tostring(key)
		local range = bounds[key]
		if range then
			Validate.number(value,name)
			Validate.expect(value >= range[1] and value <= range[2] and (key == "ratio" or key == "railRatio" or value%1 == 0),
				name, "expected " .. range[1] .. " to " .. range[2])
		elseif switches[key] then
			Validate.expect(type(value)=="boolean",name,"expected a boolean")
		elseif key == "dock" then
			Validate.expect(table.find({"Left","Top","Right","Bottom","Outside"},value) ~= nil,name,"invalid dock")
		elseif key == "columns" or key == "place" then
			Validate.expect(type(value) == "function",name,"expected a function")
		elseif key ~= "base" then
			Validate.expect(false,name,"unknown policy option")
		end
		if key ~= "base" then policy[key] = value end
	end
	if not policy.singleColumn and not policy.threshold then policy.threshold = 428 end
	return table.freeze(policy)
end

-- A design profile can carry a registered name. Register it once on each module
-- before constructing a window that references it, including after an import.
function Policy.has(name) return policies[name]~=nil end
function Policy.register(name, input)
	Validate.text(name,"registerLayout")
	Validate.expect(not policies[name],"registerLayout","name already in use")
	policies[name] = normalize(input)
end

function Policy.resolve(value)
	if type(value)=="table" then return normalize(value), "Custom" end
	Validate.expect(policies[value] ~= nil,"Library.new.layout","unknown layout " .. tostring(value))
	return policies[value], value
end

-- A columns hook returns 1 for a full-width stack or a fraction for the left column.
-- Clamp extreme splits so embedded fields keep a usable width.
function Policy.measure(policy, available, gap)
	local minimum = policy.minColumn or 176
	if policy.singleColumn or available < policy.threshold or available-gap < minimum*2 then return available end
	local ratio = policy.ratio or 0.5
	if policy.columns then
		ratio = policy.columns(available)
		Validate.number(ratio,"layout.columns")
		if ratio == 1 then return available end
		Validate.expect(ratio > 0 and ratio < 1,"layout.columns","return 1 or a fraction between 0 and 1")
	end
	local first = math.clamp(math.floor((available - gap)*ratio), minimum, available-gap-minimum)
	return first, available-gap-first
end

-- railRatio enables a full-height sidebar when the grouped header fits.
Policy.register("Onyx",{dock="Left",gap=10,margin=9,minColumn=194,threshold=420,railRatio=.2125})
Policy.register("Cobalt",{dock="Left",splitScroll=true,ratio=.58,gap=12,margin=10,minColumn=190,threshold=424,railRatio=.19})
Policy.register("Jade",{dock="Left",ratio=.42,gap=16,margin=18,minColumn=194,threshold=448,railRatio=.235})
Policy.register("Slate",{dock="Left",singleColumn=true,gap=10,margin=16,railRatio=.23})
Policy.register("Dusk",{dock="Left",balance=true,gap=12,margin=12,minColumn=195,threshold=438,railRatio=.205})
Policy.register("Navigator", {dock="Left",ratio=.575,minColumn=196,threshold=440,gap=12,margin=14})
Policy.register("Inspector", {dock="Right", ratio=0.61, gap=14, threshold=456})
Policy.register("Workbench", {base="Horizontal", ratio=0.46, balance=true, gap=16, margin=16})
Policy.register("Console", {dock="Left",splitScroll=true,ratio=.52,gap=12,margin=11,threshold=474,minColumn=215})
Policy.register("Ribbon",{base="Horizontal",gap=10,margin=12,threshold=470})
Policy.register("Crossbar",{dock="Left",ratio=.54,margin=17,gap=14,threshold=458})
Policy.register("Shelf",{dock="Right",ratio=.42,margin=12,gap=10,threshold=448})
Policy.register("Bookends",{dock="Left",balance=true,margin=8,gap=8,threshold=415})
Policy.register("Frost", {dock="Left",gap=10,margin=10,threshold=410,minColumn=180})
Policy.register("Reader", {base="Minimal", dock="Top", gap=18, margin=22})
return table.freeze(Policy)
