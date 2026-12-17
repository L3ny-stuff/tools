-- Optional companion for a Roblox experience. Install in ServerScriptService.
-- Stores only the invoking player's settings. Never use UI preferences as game authority.
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Http = game:GetService("HttpService")
local Players = game:GetService("Players")
local Store = DataStoreService:GetDataStore("LenyProfiles_v1")
local Remote = Instance.new("RemoteFunction")
Remote.Name = "LenyProfileStorage"
local busy, last = {}, {}

local function request(player, action, text, revision)
	local key = "player_" .. player.UserId
	if action == "read" then
		local record = Store:GetAsync(key)
		return true, record and record.json, record and record.revision or 0
	end
	if action ~= "write" or type(text) ~= "string" or #text > 512 * 1024 or type(revision) ~= "number" then
		return false
	end
	local data = Http:JSONDecode(text)
	if type(data) ~= "table" or data.format ~= "LenyStore/1" or type(data.profiles) ~= "table" then return false end
	local updated = Store:UpdateAsync(key, function(old)
		if (old and old.revision or 0) ~= revision then return nil end
		return {json = text, revision = revision + 1}
	end)
	if not updated then return false end
	return true, updated.revision
end

Remote.OnServerInvoke = function(player, action, text, revision)
	if busy[player] or (last[player] and os.clock() - last[player] < 0.4) then return false end
	busy[player], last[player] = true, os.clock()
	local ok, success, value, version = pcall(request, player, action, text, revision)
	busy[player] = nil
	if not ok then return false end
	return success, value, version
end
Players.PlayerRemoving:Connect(function(player)
	busy[player], last[player] = nil, nil
end)
Remote.Parent = ReplicatedStorage
