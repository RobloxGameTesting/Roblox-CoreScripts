local blockingUtility = script:FindFirstAncestor("BlockingUtility")
local parent = blockingUtility.Parent

local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")

local Url = require(parent.Http).Url

local BlockingUtility = {}
BlockingUtility.__index = BlockingUtility

local UpdatePlayerBlockList
spawn(function()
	UpdatePlayerBlockList = RobloxReplicatedStorage:WaitForChild("UpdatePlayerBlockList", math.huge)
end)

local bindableEvent = Instance.new("BindableEvent")
local bindableEvent2 = Instance.new("BindableEvent")
local bindableEvent3 = Instance.new("BindableEvent")

local flag = false
local bindableEvent4 = Instance.new("BindableEvent")
local valuesByKey = {}
local userIdSet = {}

local function getBlockedUserIdsFromBlockedList() -- 1 equivalent call inferred from this helper
	local blockedUserIds = {}
	for blockedUserId, _ in valuesByKey do
		table.insert(blockedUserIds, blockedUserId)
	end
	return blockedUserIds
end

local function getBlockedUserIds()
	local localPlayer = Players.LocalPlayer
	if localPlayer.UserId > 0 then
		local elapsed = 0
		while true do
			if flag then
				return getBlockedUserIdsFromBlockedList() -- inferred equivalent call
			end

			elapsed += wait()
			if elapsed > 5 then
				return {}
			end
		end
	end
	return {}
end

local function isBlocked(key): boolean -- 5 equivalent calls inferred from this helper
	if valuesByKey[key] then
		return true
	end
	return false
end

local function isMuted(key): boolean -- 2 equivalent calls inferred from this helper
	return userIdSet[key] ~= nil and userIdSet[key] == true
end

local function BlockPlayerAsync(player)
	local localPlayer = Players.LocalPlayer
	if player and localPlayer ~= player then
		local userId = player.UserId
		if userId > 0 then
			if not isBlocked(userId) then -- inferred equivalent call
				valuesByKey[userId] = true
				bindableEvent:Fire(userId, true)

				local success, result = pcall(function()
					local text = Url.APIS_URL .. "user-blocking-api/v1/users/" .. tostring(player.UserId)
						.. "/block-user"
					local json = HttpRbxApiService:PostAsyncFullUrl(text, "")

					if json then
						json = HttpService:JSONDecode(json)
						return json
					end
				end)

				if success and result then
					if UpdatePlayerBlockList then
						UpdatePlayerBlockList:FireServer(userId, true)
					end
					bindableEvent2:Fire(userId, true)
				else
					valuesByKey[userId] = nil
					bindableEvent:Fire(userId, false)
				end

				return success and result
			end
			return true
		end
	end

	return false
end

local function UnblockPlayerAsync(player)
	if player then
		local userId = player.UserId
		if isBlocked(userId) then -- inferred equivalent call
			valuesByKey[userId] = nil
			bindableEvent:Fire(userId, false)

			local success, result = pcall(function()
				local text = Url.APIS_URL .. "user-blocking-api/v1/users/" .. tostring(player.UserId) .. "/unblock-user"
				local json = HttpRbxApiService:PostAsyncFullUrl(text, "")

				if json then
					json = HttpService:JSONDecode(json)
					return json and not json.errors
				end
			end)

			if success and result then
				if UpdatePlayerBlockList then
					UpdatePlayerBlockList:FireServer(userId, false)
				end
				bindableEvent2:Fire(userId, false)
			else
				valuesByKey[userId] = true
				bindableEvent:Fire(userId, true)
			end

			return success and result
		end
		return true
	end

	return false
end

local function AddPlayerToBlockList(player): boolean
	local localPlayer = Players.LocalPlayer
	if player and localPlayer ~= player then
		local userId = player.UserId
		if userId > 0 then
			if not isBlocked(userId) then -- inferred equivalent call
				valuesByKey[userId] = true
				bindableEvent:Fire(userId, true)

				if UpdatePlayerBlockList then
					UpdatePlayerBlockList:FireServer(userId, true)
				end

				if bindableEvent2 then
					bindableEvent2:Fire(userId, true)
				end
			end

			return true
		end
	end
	return false
end

local function RemovePlayerFromBlockList(player): boolean
	if player then
		local userId = player.UserId
		if isBlocked(userId) then -- inferred equivalent call
			valuesByKey[userId] = nil
			bindableEvent:Fire(userId, false)

			if UpdatePlayerBlockList then
				UpdatePlayerBlockList:FireServer(userId, false)
			end

			if bindableEvent2 then
				bindableEvent2:Fire(userId, false)
			end
		end

		return true
	end
	return false
end

local function MutePlayer(player)
	local localPlayer = Players.LocalPlayer
	if player and localPlayer ~= player then
		local userId = player.UserId
		if userId > 0 and not isMuted(userId) then -- inferred equivalent call
			userIdSet[userId] = true
			bindableEvent3:Fire(userId, true)
		end
	end
end

local function UnmutePlayer(player)
	if player then
		local userId = player.UserId
		userIdSet[userId] = nil
		bindableEvent3:Fire(userId, false)
	end
end

local bindableEvent5 = Instance.new("BindableEvent")
local bindableEvent6 = Instance.new("BindableEvent")
local bindableEvent7 = Instance.new("BindableEvent")
local bindableEvent8 = Instance.new("BindableEvent")

local function blockedStatusChanged(userId, flag)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		if flag then
			bindableEvent5:Fire(player)
		else
			bindableEvent6:Fire(player)
		end
	end
end

bindableEvent.Event:Connect(blockedStatusChanged)

local function muteStatusChanged(userId, flag)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		if flag then
			bindableEvent7:Fire(player)
		else
			bindableEvent8:Fire(player)
		end
	end
end

bindableEvent3.Event:Connect(muteStatusChanged)

StarterGui:RegisterGetCore("PlayerBlockedEvent", function()
	return bindableEvent5
end)
StarterGui:RegisterGetCore("PlayerUnblockedEvent", function()
	return bindableEvent6
end)
StarterGui:RegisterGetCore("PlayerMutedEvent", function()
	return bindableEvent7
end)
StarterGui:RegisterGetCore("PlayerUnmutedEvent", function()
	return bindableEvent8
end)

task.spawn(function()
	local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
	local sendPlayerBlockList = RobloxReplicatedStorage:WaitForChild("SendPlayerBlockList", math.huge)
	sendPlayerBlockList.OnClientEvent:Connect(function(items)
		local set = {}
		for k, _ in items do
			set[tonumber(k)] = true
		end
		local v = valuesByKey
		valuesByKey = set
		flag = true

		for k in set do
			if not v[k] then
				bindableEvent:Fire(k, true)
			end
		end
		for k in v do
			if not set[k] then
				bindableEvent:Fire(k, false)
			end
		end

		bindableEvent4:Fire()
	end)
end)

task.spawn(function()
	local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")

	local updateLocalPlayerBlockList = RobloxReplicatedStorage:WaitForChild("UpdateLocalPlayerBlockList", math.huge)
	updateLocalPlayerBlockList.OnClientEvent:Connect(function(key, p)
		valuesByKey[key] = if p then true else nil
		bindableEvent:Fire(key, p)
	end)
end)

function BlockingUtility:BlockPlayerAsync(player)
	return BlockPlayerAsync(player)
end

function BlockingUtility:UnblockPlayerAsync(player)
	return UnblockPlayerAsync(player)
end

function BlockingUtility:MutePlayer(player)
	return MutePlayer(player)
end

function BlockingUtility:UnmutePlayer(player)
	return UnmutePlayer(player)
end

function BlockingUtility:IsPlayerBlockedByUserId(player)
	return isBlocked(player) -- inferred equivalent call
end

function BlockingUtility:GetBlockedStatusChangedEvent()
	return bindableEvent.Event
end

function BlockingUtility:GetAfterBlockedStatusChangedEvent()
	return bindableEvent2.Event
end

function BlockingUtility:GetMutedStatusChangedEvent()
	return bindableEvent3.Event
end

function BlockingUtility:IsPlayerMutedByUserId(player)
	return isMuted(player) -- inferred equivalent call
end

function BlockingUtility:GetBlockedUserIdsAsync()
	return getBlockedUserIds()
end

function BlockingUtility:AddPlayerToBlockList(player)
	return AddPlayerToBlockList(player)
end

function BlockingUtility:RemovePlayerFromBlockList(player)
	return RemovePlayerFromBlockList(player)
end

return BlockingUtility