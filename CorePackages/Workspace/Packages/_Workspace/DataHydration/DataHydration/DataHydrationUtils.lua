local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Players = game:GetService("Players")

local Cryo = require(parent.Cryo)

local function getLocalPlayerUserId() -- 2 equivalent calls inferred from this helper
	local userId = Players.LocalPlayer and Players.LocalPlayer.UserId or nil

	if userId == nil or userId <= 0 then
		return nil
	end
	return userId
end

local function observeLocalPlayerUserId(callback)
	local lastLocalPlayerUserId = getLocalPlayerUserId() -- inferred equivalent call
	local userIdChangedConnection

	local done = false

	local function notifyIfChanged() -- 1 equivalent call inferred from this helper
		local localPlayerUserId = getLocalPlayerUserId() -- inferred equivalent call
		if localPlayerUserId == lastLocalPlayerUserId then
			return
		end
		lastLocalPlayerUserId = localPlayerUserId
		callback(localPlayerUserId)
	end

	local function bindLocalPlayer() -- 1 equivalent call inferred from this helper
		if userIdChangedConnection ~= nil then
			userIdChangedConnection:Disconnect()
			userIdChangedConnection = nil
		end

		local localPlayer = Players.LocalPlayer
		if localPlayer ~= nil then
			userIdChangedConnection = localPlayer:GetPropertyChangedSignal("UserId"):Connect(notifyIfChanged)
		end
	end

	if userIdChangedConnection ~= nil then
		userIdChangedConnection:Disconnect()
		userIdChangedConnection = nil
	end

	local localPlayer = Players.LocalPlayer
	if localPlayer ~= nil then
		userIdChangedConnection = localPlayer:GetPropertyChangedSignal("UserId"):Connect(notifyIfChanged)
	end

	local localPlayerChangedConnection = Players:GetPropertyChangedSignal("LocalPlayer"):Connect(function()
		bindLocalPlayer() -- inferred equivalent call
		notifyIfChanged() -- inferred equivalent call
	end)

	return function()
		if done then
			return
		end
		done = true

		if userIdChangedConnection ~= nil then
			userIdChangedConnection:Disconnect()
			userIdChangedConnection = nil
		end
		if localPlayerChangedConnection ~= nil then
			localPlayerChangedConnection:Disconnect()
			localPlayerChangedConnection = nil
		end
	end
end

local function areAllKeysPresent(dict, list): boolean
	if dict == nil or type(dict) ~= "table" then
		return #list == 0
	end
	for _, item in list do
		if dict[item] == nil then
			return false
		end
	end
	return true
end

local function mergeListsWithoutDuplicates(options, list, key: string?)
	if not list or #list == 0 then
		return options or {}
	end
	if not options or #options == 0 then
		return list
	end

	local set = Cryo.List.toSet(Cryo.List.map(options, function(option)
		return if key then option[key] else option
	end))

	local filtered = Cryo.List.filter(list, function(item): boolean
		local key2 = if key then item[key] else item
		return not set[key2]
	end)

	return Cryo.List.join(table.clone(options), filtered)
end

return {
	areAllKeysPresent = areAllKeysPresent,
	getLocalPlayerUserId = getLocalPlayerUserId,
	observeLocalPlayerUserId = observeLocalPlayerUserId,
	mergeListsWithoutDuplicates = mergeListsWithoutDuplicates,
}