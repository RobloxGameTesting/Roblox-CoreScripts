local Players = game:GetService("Players")

local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DataHydration = require(parent.DataHydration)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local Foundation = require(parent.Foundation)
local Game = DataHydration.Game
local Signals = require(parent.Signals)

local FFlagLuaAppAddUniverseIdToEngagementEvents = require(parent.SharedFlags).FFlagLuaAppAddUniverseIdToEngagementEvents

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local gameFavorite = DiscoveryAnalytics.Events.gameFavorite
local getSduiPageEntrySnackbarStore = require(parent.SduiSharedUtilities).getSduiPageEntrySnackbarStore

local function SduiToggleExperienceFavoriteAction(p, _, data, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.ToggleExperienceFavorite,
			message = "Missing action params",
		}, data.appPage)
		return
	end

	local universeId = actionParams.universeId
	if universeId == nil or typeof(universeId) ~= "string" then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.ToggleExperienceFavorite,
			message = "Missing universeId",
		}, data.appPage)
		return
	end

	local placeId = actionParams.placeId
	local ctx = actionParams.ctx or ""

	local favoritesStore = Game.getFavoritesStore(false)
	local data2 = favoritesStore.getAndFetchFavorite(universeId).data(false)
	local flag = not (data2 ~= nil and data2.isFavorited)

	gameFavorite({
		uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
		ctx = ctx,
		placeId = tostring(placeId),
		state = flag and "on" or "off",
		targetId = if FFlagLuaAppAddUniverseIdToEngagementEvents then universeId else nil,
	}, ctx)

	local fn = favoritesStore.updateFavorite(universeId, flag)

	local v = {}
	v.dispose = Signals.createEffect(function(p)
		local result = fn(p)
		if result == nil then
			return
		end

		if result.type == "error" then
			local configKey = data.configKey
			if configKey then
				local title = data.dependencies.localization:Format("Feature.Toast.NetworkingError.SomethingIsWrong")
				getSduiPageEntrySnackbarStore().show(configKey, {
					title = title,
					icon = Foundation.Enums.IconName.TriangleExclamation,
				})
			end
		end

		local dispose = v.dispose
		if dispose then
			dispose()
			v.dispose = nil
		end
	end)
end

return SduiToggleExperienceFavoriteAction