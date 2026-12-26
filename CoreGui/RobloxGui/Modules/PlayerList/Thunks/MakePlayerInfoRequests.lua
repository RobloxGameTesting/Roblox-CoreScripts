local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local CorePackages = game:GetService("CorePackages")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local PlayerPermissionsModule = require(RobloxGui.Modules.PlayerPermissionsModule)

local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagBadgeVisibilitySettingEnabled = SharedFlags.FFlagBadgeVisibilitySettingEnabled
local FFlagReplacePlayerIconRoduxWithSignal = SharedFlags.FFlagReplacePlayerIconRoduxWithSignal
local defineFastFlag = game:DefineFastFlag("EnableBadgeCheckForUserCreator", false)

local PlayerIconInfoStore = require(CorePackages.Workspace.Packages.PlayerIconInfoStore)

local playerIconInfoStore = PlayerIconInfoStore.PlayerIconInfoStore

local UIBlox = require(CorePackages.Packages.UIBlox)
local Images = UIBlox.App.ImageSet.Images

local Package = script.Parent.Parent

local v = {
	Admin = Images["icons/status/player/admin"],
	Intern = Images["icons/status/player/intern"],
	Star = Images["icons/status/player/videostar"],
}

local SetPlayerSpecialGroupIcon = require(Package.Actions.SetPlayerSpecialGroupIcon)
local SetPlayerIsCreator = require(Package.Actions.SetPlayerIsCreator)
local SetPlayerIsBlocked = require(Package.Actions.SetPlayerIsBlocked)
local SetPlayerFriendStatus = require(Package.Actions.SetPlayerFriendStatus)

local function dispatchIfPlayerExists(object, player, p)
	local players = object:getState().players
	local found = false
	for _, player2 in ipairs(players) do
		if player == player2 then
			found = true
			break
		end
	end
	if found then
		object:dispatch(p)
	end
end

local function isInExperienceNameEnabled(p): boolean -- 6 equivalent calls inferred from this helper
	if PlayerPermissionsModule.IsPlayerInExperienceNameEnabledAsync(p) then
		return true
	end
	return false
end

local function getGroupsPermissionsInfo(object, player)
	if FFlagBadgeVisibilitySettingEnabled then
		local specialGroupIcon
		if PlayerPermissionsModule.IsPlayerAdminAsync(player) then
			specialGroupIcon = v.Admin
		elseif PlayerPermissionsModule.IsPlayerStarAsync(player) then
			specialGroupIcon = v.Star
		elseif PlayerPermissionsModule.IsPlayerInternAsync(player) then
			specialGroupIcon = v.Intern
		end

		if specialGroupIcon then
			if FFlagReplacePlayerIconRoduxWithSignal then
				local playerIconInfoReactive = playerIconInfoStore.getPlayerIconInfoReactive(player.UserId)
				local result = playerIconInfoReactive(false)
				playerIconInfoStore.setPlayerIconInfo(player.UserId, {
					isPlaceOwner = result.isPlaceOwner,
					avatarIcon = result.avatarIcon,
					specialGroupIcon = specialGroupIcon,
				})
			else
				local v2 = not isInExperienceNameEnabled(player) and specialGroupIcon or nil -- inferred equivalent call

				dispatchIfPlayerExists(object, player, SetPlayerSpecialGroupIcon(player, v2))
			end
		end
	elseif PlayerPermissionsModule.IsPlayerAdminAsync(player) then
		if FFlagReplacePlayerIconRoduxWithSignal then
			local playerIconInfoReactive = playerIconInfoStore.getPlayerIconInfoReactive(player.UserId)
			local result = playerIconInfoReactive(false)
			playerIconInfoStore.setPlayerIconInfo(player.UserId, {
				isPlaceOwner = result.isPlaceOwner,
				avatarIcon = result.avatarIcon,
				specialGroupIcon = v.Admin,
			})
		elseif not isInExperienceNameEnabled(player) then -- inferred equivalent call
			dispatchIfPlayerExists(object, player, SetPlayerSpecialGroupIcon(player, v.Admin))
		end
	elseif PlayerPermissionsModule.IsPlayerStarAsync(player) then
		if FFlagReplacePlayerIconRoduxWithSignal then
			local playerIconInfoReactive = playerIconInfoStore.getPlayerIconInfoReactive(player.UserId)
			local result = playerIconInfoReactive(false)
			playerIconInfoStore.setPlayerIconInfo(player.UserId, {
				isPlaceOwner = result.isPlaceOwner,
				avatarIcon = result.avatarIcon,
				specialGroupIcon = v.Star,
			})
		elseif not isInExperienceNameEnabled(player) then -- inferred equivalent call
			dispatchIfPlayerExists(object, player, SetPlayerSpecialGroupIcon(player, v.Star))
		end
	elseif PlayerPermissionsModule.IsPlayerInternAsync(player) then
		if FFlagReplacePlayerIconRoduxWithSignal then
			local playerIconInfoReactive = playerIconInfoStore.getPlayerIconInfoReactive(player.UserId)
			local result = playerIconInfoReactive(false)
			playerIconInfoStore.setPlayerIconInfo(player.UserId, {
				isPlaceOwner = result.isPlaceOwner,
				avatarIcon = result.avatarIcon,
				specialGroupIcon = v.Intern,
			})
		elseif not isInExperienceNameEnabled(player) then -- inferred equivalent call
			dispatchIfPlayerExists(object, player, SetPlayerSpecialGroupIcon(player, v.Intern))
		end
	end
end

local function getGameCreator(object, player)
	if not defineFastFlag and game.CreatorType ~= Enum.CreatorType.Group then
		return
	end

	if PlayerPermissionsModule.CanPlayerManagePlaceAsync(player) then
		if FFlagReplacePlayerIconRoduxWithSignal then
			local playerIconInfoReactive = playerIconInfoStore.getPlayerIconInfoReactive(player.UserId)
			local result = playerIconInfoReactive(false)
			playerIconInfoStore.setPlayerIconInfo(player.UserId, {
				isPlaceOwner = true,
				avatarIcon = result.avatarIcon,
				specialGroupIcon = result.specialGroupIcon,
			})
		elseif not isInExperienceNameEnabled(player) then -- inferred equivalent call
			dispatchIfPlayerExists(object, player, SetPlayerIsCreator(player, true))
		end
	end
end

local function getPlayerIsBlocked(object, player)
	if BlockingUtility:IsPlayerBlockedByUserId(player.UserId) then
		dispatchIfPlayerExists(object, player, SetPlayerIsBlocked(player, true))
	end
end

local function getPlayerFriendStatus(object, player)
	if player ~= Players.LocalPlayer and player.Parent == Players and Players.LocalPlayer.Parent == Players then
		dispatchIfPlayerExists(
			object,
			player,
			SetPlayerFriendStatus(player, Players.LocalPlayer:GetFriendStatus(player))
		)
	end
end

local function MakePlayerInfoRequests(player)
	return function(p)
		if FFlagReplacePlayerIconRoduxWithSignal then
			coroutine.wrap(function()
				if isInExperienceNameEnabled(player) then -- inferred equivalent call
					playerIconInfoStore.setPlayerIconInfo(player.UserId, {
						isPlaceOwner = false,
						avatarIcon = nil,
						specialGroupIcon = nil,
					})
				else
					coroutine.wrap(getGroupsPermissionsInfo)(p, player)
					coroutine.wrap(getGameCreator)(p, player)
				end
			end)()
		else
			coroutine.wrap(getGroupsPermissionsInfo)(p, player)
			coroutine.wrap(getGameCreator)(p, player)
		end
		coroutine.wrap(getPlayerIsBlocked)(p, player)
		coroutine.wrap(getPlayerFriendStatus)(p, player)
	end
end

return MakePlayerInfoRequests