--!strict
-- Errors describe the public operation and its flag. Run before creating UI
-- instances so a corrected declaration can reuse the same identifier.
local Validate = {}
type Fields = {[string]: unknown}
-- Reuse the field lists across large pages. Construct failure details only for invalid values.
local ids = {"id","flag"}
local callbacks = {"callback","onMinimize","copyText","onKeybindsMinimized"}
local switches = {"colorPlayback","quickProfiles","searchShortcut","liveWatermark","chips","search","searchAll","inline","important","save","state","paged","multi","multiple","enabled","livePreview","smoothDragging","settingsTab","showKeybinds","keysMinimized","watermark","dockLocked","showDockLock"}

function Validate.expect(ok: boolean, where: string, detail: string)
	if not ok then error("[Leny] " .. where .. " — " .. detail, 3) end
end

function Validate.number(value: unknown, where: string): number
	if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then
		error("[Leny] " .. where .. " — expected a finite number, got " .. tostring(value), 3)
	end
	return value
end

function Validate.text(value: unknown, where: string): string
	if type(value) ~= "string" or not value:find("%S") then
		error("[Leny] " .. where .. " — expected a non-empty string, got " .. typeof(value), 3)
	end
	return value
end

function Validate.options(raw: unknown, where: string, needsLabel: boolean?): Fields
	Validate.expect(type(raw) == "table", where, "pass an options table, got " .. typeof(raw))
	local fields = raw :: Fields
	if fields.animation ~= nil then
		local n = Validate.number(fields.animation,where..".animation")
		Validate.expect(n%1==0 and n>=0 and n<=6,where..".animation","use an integer from 0 to 6")
	end
	if needsLabel then Validate.text(fields.text, where .. ".text") end
	if fields.tip ~= nil then Validate.text(fields.tip, where .. ".tip") end
	local context = where .. " [" .. tostring(fields.id or fields.flag or fields.text or fields.name or "options") .. "]"
	for _, field in ids do
		if fields[field] ~= nil then
			local key = Validate.text(fields[field], context .. "." .. field)
			Validate.expect(#key <= 512, context, field .. " exceeds 512 bytes")
		end
	end
	for _, field in callbacks do
		local callback = fields[field]
		if callback ~= nil and type(callback) ~= "function" then
			Validate.expect(false, context .. "." .. field, "expected a function, got " .. typeof(callback))
		end
	end
	for _, field in switches do
		local flag = fields[field]
		if flag ~= nil and type(flag) ~= "boolean" then
			Validate.expect(false, context .. "." .. field, "expected a boolean, got " .. typeof(flag))
		end
	end
	if fields.theme~=nil then Validate.expect(type(fields.theme)=="table",context,"theme must be a table") end
	return fields
end

function Validate.window(options: unknown)
	local f = Validate.options(options, "Library.new")
	if f.dragSmoothing ~= nil then
		local ms = Validate.number(f.dragSmoothing, "Library.new.dragSmoothing")
		Validate.expect(ms >= 30 and ms <= 240, "Library.new.dragSmoothing", "use 30 to 240 milliseconds")
	end
	for _, field in {"sizeX","sizeY","tabSizeX","tabWidth","uiScale"} do
		if f[field] ~= nil then
			Validate.expect(Validate.number(f[field],"Library.new." .. field)>0,"Library.new." .. field,"use a positive size")
		end
	end
	for _, field in {"theme","profileStore","labelFonts","fileSystem"} do
		Validate.expect(f[field]==nil or type(f[field])=="table","Library.new." .. field,"expected a table")
	end
	for _, field in {"name","title","folderName","watermarkText","brand","account","subtitle"} do
		if f[field]~=nil then Validate.text(f[field],"Library.new."..field) end
	end
	if f.fileSystem ~= nil then
		local fs = f.fileSystem :: Fields
		for _, method in {"isfile","isfolder","makefolder","listfiles","readfile","writefile"} do
			Validate.expect(type(fs[method])=="function","fileSystem","supply "..method.."()")
		end
	end
	if f.profileStore ~= nil then
		local store = f.profileStore :: Fields
		Validate.expect(type(store.read)=="function" or type(store.readList)=="function","profileStore","supply read() or readList()")
		Validate.expect(type(store.write)=="function" or type(store.sync)=="function","profileStore","supply write(json) or sync()")
	end
end

function Validate.pair(raw: unknown, where: string): (number,number)
	if type(raw) ~= "table" or #raw ~= 2 then error("[Leny] " .. where .. " — expected {minimum, maximum}",3) end
	local pair = raw :: {unknown}
	return Validate.number(pair[1],where .. "[1]"),Validate.number(pair[2],where .. "[2]")
end

function Validate.slider(options: unknown, range: boolean)
	local kind = if range then "RangeSlider" else "Slider"
	local f = Validate.options(options,kind,true)
	local where = kind .. " [" .. tostring(f.id or f.flag or f.text) .. "]"
	Validate.expect(f.style == nil or f.style == "Inline" or f.style == "Stacked" or f.style == "Classic" or f.style == "Meter",
		where .. ".style", "choose Meter, Inline, Stacked or Classic")
	Validate.expect(f.suffix == nil or type(f.suffix) == "string", where .. ".suffix", "expected a string")
	local lo = if f.min == nil then 0 else Validate.number(f.min,where .. ".min")
	local hi = if f.max == nil then 100 else Validate.number(f.max,where .. ".max")
	Validate.expect(hi>lo,where,"max ("..hi..") must exceed min ("..lo..")")
	if f.step ~= nil then
		local step = Validate.number(f.step, where .. ".step")
		Validate.expect(step >= 0.000001 and step <= hi - lo, where, "step must be at least 0.000001 and fit the range")
	end
	if f.default~=nil then
		if range then Validate.pair(f.default,where .. ".default") else Validate.number(f.default,where .. ".default") end
	end
end

-- Preserve the original callback traceback and annotate its source. Errors
-- propagate to the caller, including a failed profile load.
function Validate.call(where: string, callback: (...any) -> ...any, ...: any)
	local ok, detail = xpcall(callback,function(reason: unknown): string
		return debug.traceback("[Leny] "..where.." callback failed — "..tostring(reason),2)
	end,...)
	if not ok then error(detail,0) end
end

return table.freeze(Validate)
