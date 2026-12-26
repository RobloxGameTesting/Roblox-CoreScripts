local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Players = game:GetService("Players")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)

local DataHydration = require(parent.DataHydration)
local Game = DataHydration.Game
local RoactUtils = require(parent.RoactUtils)
local Localization = require(parent.Localization)

local SduiChip = require(parent.SduiFoundation).SduiChip

local ToastRodux = require(parent.ToastRodux)
local ToastType = ToastRodux.Enums.ToastType
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gameFavorite = DiscoveryAnalytics.Events.gameFavorite

local FFlagLuaAppAddUniverseIdToEngagementEvents = require(parent.SharedFlags).FFlagLuaAppAddUniverseIdToEngagementEvents

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization

local useOptimisticUpdateStatus = require(ServerDrivenUi.Content.ExperienceDetails.Hooks.useOptimisticUpdateStatus)

local function ExperienceDetailsFavoriteChip(props)
	local layoutOrder = props.layoutOrder
	local universeId = props.universeId
	local dispatch = useDispatch()

	local fetchFavorite = Game.getFavoritesStore(false).getAndFetchFavorite(universeId)
	local signalState = SignalsReact.useSignalState(function(p)
		local data = fetchFavorite.data(p)
		return data ~= nil and data.isFavorited
	end)

	local signalState2 = SignalsReact.useSignalState(Game.getGameInfoStore(false).getAndFetchGameInfo(universeId).data)
	local rootPlaceId = signalState2 and signalState2.rootPlaceId or nil

	local localization = useLocalization({ favorite = "Feature.Favorites.Label.Favorite" })

	local callback = React.useCallback(function()
		local flag = not signalState

		if rootPlaceId then
			gameFavorite({
				uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
				ctx = "ExperienceDetailsFavoriteChip",
				placeId = rootPlaceId,
				state = flag and "on" or "off",
				targetId = if FFlagLuaAppAddUniverseIdToEngagementEvents then universeId else nil,
			}, "ExperienceDetailsFavoriteChip")
		end

		return Game.getFavoritesStore(false).updateFavorite(universeId, flag)
	end, { universeId, rootPlaceId, signalState })

	local callback2 = React.useCallback(function(p)
		if p and p.type == "error" then
			dispatch(SetCurrentToastMessage({
				toastType = ToastType.NetworkingError,
				toastMessage = "Feature.Toast.NetworkingError.SomethingIsWrong",
			}))
		end
	end, { dispatch })

	local onActivated = useOptimisticUpdateStatus(callback, callback2)

	return React.createElement(SduiChip, {
		text = localization.favorite,
		leadingIconName = Foundation.Enums.IconName.Star,
		leadingIconVariant = if signalState then Foundation.Enums.IconVariant.Filled else nil,
		onActivated = onActivated,
		layoutOrder = layoutOrder,
	})
end

return React.memo(ExperienceDetailsFavoriteChip)