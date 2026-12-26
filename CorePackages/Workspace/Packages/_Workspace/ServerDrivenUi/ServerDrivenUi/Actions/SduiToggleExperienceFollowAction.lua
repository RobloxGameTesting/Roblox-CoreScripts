local Players = game:GetService("Players")

local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DataHydration = require(parent.DataHydration)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local Foundation = require(parent.Foundation)
local Game = DataHydration.Game
local Signals = require(parent.Signals)

local FFlagLuaAppAddUniverseIdToEngagementEvents = require(parent.SharedFlags).FFlagLuaAppAddUniverseIdToEngagementEvents
local localizeStrings = require(parent.Localization).localizeStrings

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local gameFollow = DiscoveryAnalytics.Events.gameFollow
local getSduiPageEntrySnackbarStore = require(parent.SduiSharedUtilities).getSduiPageEntrySnackbarStore

local function SduiToggleExperienceFollowAction(p, _, data, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.ToggleExperienceFollow,
			message = "Missing action params",
		}, data.appPage)
		return
	end

	local universeId = actionParams.universeId
	local gameName = actionParams.gameName or ""
	if universeId == nil or typeof(universeId) ~= "string" then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.ToggleExperienceFollow,
			message = "Missing universeId",
		}, data.appPage)
		return
	end

	local placeId = actionParams.placeId
	local ctx = actionParams.ctx or ""

	local followingsStore = Game.getFollowingsStore(false)
	local data2 = followingsStore.getAndFetchFollowing(universeId).data(false)
	local flag = not (data2 and data2.isFollowing)

	gameFollow({
		uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
		placeId = tostring(placeId),
		state = flag and "on" or "off",
		ctx = ctx,
		universeId = if FFlagLuaAppAddUniverseIdToEngagementEvents then universeId else nil,
	}, ctx)

	local fn = followingsStore.updateFollowing(universeId, flag)
	local localization = data.dependencies.localization

	local v = {}
	v.dispose = Signals.createEffect(function(p)
		local result = fn(p)
		if result == nil then
			return
		end

		local configKey = data.configKey

		if result.type == "error" then
			if configKey then
				local text = "Feature.Toast.NetworkingError.SomethingIsWrong"
				if result.errorType == "LimitReached" then
					text = "Feature.GameFollows.TooltipNotificationsLimitReached"
				end

				local title = localization:Format(text)
				getSduiPageEntrySnackbarStore().show(configKey, {
					title = title,
					icon = Foundation.Enums.IconName.TriangleExclamation,
				})
			end
		elseif result.type == "success" and configKey then
			local localizeStrings2 = localizeStrings(localization, {
				notificationsTurnedOn = {
					"Feature.GameFollows.TooltipTurnedOnNotifications",
					experienceName = gameName,
				},
				notificationsTurnedOff = {
					"Feature.GameFollows.TooltipTurnedOffNotifications",
					experienceName = gameName,
				},
			})

			local title
			if result.isFollowing then
				title = localizeStrings2.notificationsTurnedOn
			else
				title = localizeStrings2.notificationsTurnedOff
			end

			getSduiPageEntrySnackbarStore().show(configKey, {
				title = title,
				icon =
					if result.isFollowing then Foundation.Enums.IconName.Bell else Foundation.Enums.IconName.BellSlash,
			})
		end

		local dispose = v.dispose
		if dispose then
			dispose()
			v.dispose = nil
		end
	end)
end

return SduiToggleExperienceFollowAction