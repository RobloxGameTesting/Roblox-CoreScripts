local PlayerPermissionsModule = {}

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")
local CorePackages = game:GetService("CorePackages")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local Url = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Url
local FFlagBadgeVisibilitySettingEnabled = require(CorePackages.Workspace.Packages.SharedFlags).FFlagBadgeVisibilitySettingEnabled
local FFlagInExperienceRequestProfileSettings = require(RobloxGui.Modules.Common.Flags.FFlagInExperienceRequestProfileSettings)

local UserProfiles = require(CorePackages.Workspace.Packages.UserProfiles)
local VerifiedBadgeDisplayStore = UserProfiles.Stores.VerifiedBadgeDisplayStore
local FFlagEnableVerifiedBadgeStore = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableVerifiedBadgeStore

local class = {}
class.__index = class

function class.new(player)
	local self = setmetatable({}, class)
	self.player = player
	self.pendingGroupData = {}
	self.pendingCanManage = {}
	self.pendingProfileSettings = {}
	self.groupData = nil
	self.canManage = nil
	self.profileSettings = nil
	return self
end

function class:getGroupDataAsync()
	if self.groupData then
		return self.groupData
	end

	local thread = coroutine.running()
	table.insert(self.pendingGroupData, thread)
	coroutine.yield()
	return self.groupData
end

function class:getCanManageAsync()
	if self.canManage ~= nil then
		return self.canManage
	end

	local thread = coroutine.running()
	table.insert(self.pendingCanManage, thread)
	coroutine.yield()
	return self.canManage
end

function class:getProfileSettingsAsync()
	if self.profileSettings ~= nil then
		return self.profileSettings
	end

	local thread = coroutine.running()
	table.insert(self.pendingProfileSettings, thread)
	coroutine.yield()
	return self.profileSettings
end

function class:setGroupData(groupData)
	self.groupData = groupData
	local pendingGroupData = self.pendingGroupData
	self.pendingGroupData = {}
	for _, thread in pairs(pendingGroupData) do
		coroutine.resume(thread)
	end
end

function class:setCanManage(canManage)
	self.canManage = if canManage then true else false
	local pendingCanManage = self.pendingCanManage
	self.pendingCanManage = {}
	for _, thread in pairs(pendingCanManage) do
		coroutine.resume(thread)
	end
end

function class:setProfileSettings(profileSettings)
	self.profileSettings = profileSettings
	local pendingProfileSettings = self.pendingProfileSettings
	self.pendingProfileSettings = {}
	for _, thread in pairs(pendingProfileSettings) do
		coroutine.resume(thread)
	end
end

function class:destroy()
	for _, thread in pairs(self.pendingGroupData) do
		coroutine.resume(thread)
	end
	for _, thread in pairs(self.pendingCanManage) do
		coroutine.resume(thread)
	end
	for _, thread in pairs(self.pendingProfileSettings) do
		coroutine.resume(thread)
	end
end

local playerInfosByPlayer = {}

local function getPlayerInfo(player) -- 7 equivalent calls inferred from this helper
	local playerInfo = playerInfosByPlayer[player]
	if not playerInfo and player.Parent ~= nil then
		playerInfo = class.new(player)
		playerInfosByPlayer[player] = playerInfo
	end
	return playerInfo
end

spawn(function()
	local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
	local newPlayerGroupDetails = RobloxReplicatedStorage:WaitForChild("NewPlayerGroupDetails", math.huge)

	newPlayerGroupDetails.OnClientEvent:Connect(function(...)
		local args = { ... }

		if #args == 1 then
			local arg = args[1]

			for k, groupData in pairs(arg) do
				local player = Players:GetPlayerByUserId(tonumber(k))
				if player then
					local playerInfo = getPlayerInfo(player) -- inferred equivalent call
					if playerInfo then
						playerInfo:setGroupData(groupData)
					end
				end
			end
		else
			local arg = args[1]
			local groupData = args[2]

			local player = Players:GetPlayerByUserId(tonumber(arg))
			if player then
				local playerInfo = getPlayerInfo(player) -- inferred equivalent call
				if playerInfo then
					playerInfo:setGroupData(groupData)
				end
			end
		end
	end)
end)

coroutine.wrap(function()
	local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
	local newPlayerCanManageDetails = RobloxReplicatedStorage:WaitForChild(
		"NewPlayerCanManageDetails",
		math.huge
	)
	newPlayerCanManageDetails.OnClientEvent:Connect(function(p, canManage)
		local player = Players:GetPlayerByUserId(tonumber(p))
		if player then
			local playerInfo = getPlayerInfo(player) -- inferred equivalent call
			if playerInfo then
				playerInfo:setCanManage(canManage)
			end
		end
	end)
end)()

coroutine.wrap(function()
	local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
	local sendPlayerProfileSettings = RobloxReplicatedStorage:WaitForChild(
		"SendPlayerProfileSettings",
		math.huge
	)
	sendPlayerProfileSettings.OnClientEvent:Connect(function(p, profileSettings)
		local player = Players:GetPlayerByUserId(tonumber(p))
		if player then
			local playerInfo = getPlayerInfo(player) -- inferred equivalent call
			if playerInfo then
				playerInfo:setProfileSettings(profileSettings)
			end

			if FFlagEnableVerifiedBadgeStore and profileSettings.isInExperienceNameEnabled ~= nil then
				local verifiedBadgeDisplayStore = VerifiedBadgeDisplayStore.get()
				verifiedBadgeDisplayStore.setBadgeVisibility(
					player.UserId,
					not profileSettings.isInExperienceNameEnabled
				)
			end
		end
	end)

	if FFlagInExperienceRequestProfileSettings then
		local requestPlayerProfileSettings = RobloxReplicatedStorage:WaitForChild(
			"RequestPlayerProfileSettings",
			math.huge
		)
		requestPlayerProfileSettings:FireServer()
	end
end)()

Players.PlayerRemoving:Connect(function(player)
	if playerInfosByPlayer[player] then
		local playerInfo = playerInfosByPlayer[player]
		playerInfosByPlayer[player] = nil
		playerInfo:destroy()
	end
end)

local function NewInGroupFunctionFactory(key) -- 8 equivalent calls inferred from this helper
	return function(player): boolean
		local playerInfo = getPlayerInfo(player) -- inferred equivalent call
		if playerInfo then
			local groupDataAsync = playerInfo:getGroupDataAsync()
			if groupDataAsync and groupDataAsync[key] then
				return true
			end
		end
		return false
	end
end

local list = {
	NewInGroupFunctionFactory("SpanishLocalizationExpert"), -- inferred equivalent call
	NewInGroupFunctionFactory("BrazilianLocalizationExpert"), -- inferred equivalent call
	NewInGroupFunctionFactory("FrenchLocalizationExpert"), -- inferred equivalent call
	NewInGroupFunctionFactory("GermanLocalizationExpert"), -- inferred equivalent call
}

local function NewIsLocalizationExpertFunctionFactory() -- 1 equivalent call inferred from this helper
	return function(p): boolean
		for i = 1, #list do
			if list[i](p) then
				return true
			end
		end
		return false
	end
end

local function IsPlaceOwnerFunctionFactory() -- 1 equivalent call inferred from this helper
	if game.CreatorType == Enum.CreatorType.Group then
		return NewInGroupFunctionFactory("PlaceCreator") -- inferred equivalent call
	end
	return function(player): boolean
		return player.UserId == game.CreatorId
	end
end

local function CanPlayerManagePlace(player)
	local playerInfo = getPlayerInfo(player) -- inferred equivalent call
	if playerInfo then
		local canManageAsync = playerInfo:getCanManageAsync()
		return canManageAsync or false
	end
	return false
end

local function IsPlayerInExperienceNameEnabled(player)
	local playerInfo = getPlayerInfo(player) -- inferred equivalent call
	if playerInfo then
		local profileSettingsAsync = playerInfo:getProfileSettingsAsync()
		if profileSettingsAsync then
			return profileSettingsAsync.isInExperienceNameEnabled
		end
	end
	return false
end

local function SetPlayerInExperienceNameEnabled(_, isInExperienceNameEnabled)
	pcall(function()
		local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
		local updatePlayerProfileSettings = RobloxReplicatedStorage:WaitForChild(
			"UpdatePlayerProfileSettings",
			math.huge
		)

		local text = Url.APIS_URL .. "user-profile-api/v1/user/profiles/settings"
		local json = HttpService:JSONEncode({
			userProfileSettings = { isInExperienceNameEnabled = isInExperienceNameEnabled },
		})

		HttpRbxApiService:PostAsyncFullUrl(
			text,
			json,
			Enum.ThrottlingPriority.Default,
			Enum.HttpContentType.ApplicationJson,
			Enum.HttpRequestType.Players
		)
		updatePlayerProfileSettings:FireServer({ isInExperienceNameEnabled = isInExperienceNameEnabled })
	end)
end

PlayerPermissionsModule.IsPlayerAdminAsync = NewInGroupFunctionFactory("Admin") -- inferred equivalent call
PlayerPermissionsModule.IsPlayerInternAsync = NewInGroupFunctionFactory("Intern") -- inferred equivalent call
PlayerPermissionsModule.IsPlayerStarAsync = NewInGroupFunctionFactory("Star") -- inferred equivalent call
PlayerPermissionsModule.IsPlayerLocalizationExpertAsync = NewIsLocalizationExpertFunctionFactory() -- inferred equivalent call
PlayerPermissionsModule.IsPlayerPlaceOwnerAsync = IsPlaceOwnerFunctionFactory() -- inferred equivalent call
PlayerPermissionsModule.CanPlayerManagePlaceAsync = CanPlayerManagePlace
PlayerPermissionsModule.IsPlayerInExperienceNameEnabledAsync = IsPlayerInExperienceNameEnabled
if FFlagBadgeVisibilitySettingEnabled then
	PlayerPermissionsModule.SetPlayerInExperienceNameEnabled = SetPlayerInExperienceNameEnabled
end

return PlayerPermissionsModule