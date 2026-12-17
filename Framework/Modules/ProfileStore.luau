-- A file-capable host uses Leny's settings folder. Studio can use LenyStorage.server.luau.
local Store = {}
local Http = game:GetService("HttpService")

local function fileAPI()
	return {
		isfolder = isfolder, makefolder = makefolder, listfiles = listfiles,
		isfile = isfile, readfile = readfile, writefile = writefile, delfile = delfile,
	}
end

function Store.validName(name)
	if type(name) ~= "string" or name == "" or name:find('[%c<>:"/\\|?*]') or name:match("[ .]$") then return false end
	local base = name:match("^[^.]*"):upper()
	return base ~= "CON" and base ~= "PRN" and base ~= "AUX" and base ~= "NUL"
		and not base:match("^COM%d$") and not base:match("^LPT%d$")
end

local function files(fs, directory)
	local folder = directory:gsub("\\", "/"):gsub("/+$", "") .. "/settings"
	local marker = folder .. "/autoload.txt"
	local store = {label = folder, paths = {}}
	function store.readList(validate)
		assert(not folder:match("^/") and not folder:find("//", 1, true), "Invalid folder")
		local path = ""
		for part in folder:gmatch("[^/]+") do
			assert(Store.validName(part), "Invalid folder")
			path = path == "" and part or path .. "/" .. part
			if not fs.isfolder(path) then fs.makefolder(path) end
		end
		local profiles = {}
		for _, entry in ipairs(fs.listfiles(folder)) do
			local file = entry:match("([^/\\]+%.[Jj][Ss][Oo][Nn])$")
			if not file or not Store.validName(file) then continue end
			local location = folder .. "/" .. file
			local ok, profile = pcall(function()
				local result = Http:JSONDecode(fs.readfile(location))
				local key = validate(result):lower()
				assert(key == file:sub(1, -6):lower() and not profiles[key])
				assert(type(result.modified) == "number" and result.modified >= 0 and result.modified < 253402300800)
				return result
			end)
			if ok then
				local key = profile.name:lower()
				profiles[key], store.paths[key] = profile, location
			else
				store.warning = "Some unreadable files were skipped"
			end
		end
		local auto = fs.isfile(marker) and fs.readfile(marker):match("^%s*(.-)%s*$") or ""
		return profiles, auto ~= "" and auto or nil
	end

	-- Stage the destination and marker before removing a renamed file.
	function store.sync(previous, nextList, oldAuto, newAuto)
		local undo, paths = {}, table.clone(store.paths)
		local function write(path, data, creating)
			local exists = fs.isfile(path)
			assert(not (creating and exists), "File already exists")
			local before = exists and fs.readfile(path) or nil
			table.insert(undo, function()
				if before then fs.writefile(path, before)
				elseif fs.delfile and fs.isfile(path) then fs.delfile(path) end
			end)
			assert(fs.writefile(path, data) ~= false and fs.readfile(path) == data, "Write failed")
		end
		local ok, reason = pcall(function()
			for key, profile in pairs(nextList) do
				if previous[key] ~= profile then
					local dest = paths[key] or folder .. "/" .. profile.name .. ".json"
					write(dest, Http:JSONEncode(profile), not paths[key])
					paths[key] = dest
				end
			end
			if oldAuto ~= newAuto then write(marker, newAuto or "") end
			for key in pairs(previous) do
				if not nextList[key] then
					assert(fs.delfile, "This file provider cannot remove files")
					local file = paths[key]
					if fs.isfile(file) then
						assert(fs.delfile(file) ~= false and not fs.isfile(file), "Delete failed")
					end
					paths[key] = nil
				end
			end
		end)
		if not ok then
			for i = #undo, 1, -1 do pcall(undo[i]) end
			error(reason, 0)
		end
		store.paths = paths
	end
	return store
end

function Store.open(options)
	if options.profileStore then return options.profileStore end
	local fs = options.fileSystem or fileAPI()
	if fs.isfile and fs.readfile and fs.writefile and fs.isfolder and fs.makefolder and fs.listfiles then
		return files(fs, options.folderName or "Leny")
	end
	local replicated = game:GetService("ReplicatedStorage")
	if not replicated then return nil end
	if not game:IsLoaded() then game.Loaded:Wait() end
	local remote = replicated:FindFirstChild("LenyProfileStorage")
	if not remote or not remote:IsA("RemoteFunction") then return nil end
	local revision
	return {
		label = "Roblox DataStore",
		read = function()
			local success, text, version = remote:InvokeServer("read")
			assert(success, "Storage unavailable")
			revision = version
			return text
		end,
		write = function(text)
			local success, version = remote:InvokeServer("write", text, revision)
			if success then revision = version end
			return success
		end,
	}
end

return Store
