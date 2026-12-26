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

local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gameFollow = DiscoveryAnalytics.Events.gameFollow

local FFlagLuaAppAddUniverseIdToEngagementEvents = require(parent.SharedFlags).FFlagLuaAppAddUniverseIdToEngagementEvents

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization
local useAppPolicy = UniversalAppPolicy.useAppPolicy

local useOptimisticUpdateStatus = require(ServerDrivenUi.Content.ExperienceDetails.Hooks.useOptimisticUpdateStatus)

local function ExperienceDetailsNotifyChip(props)
	local layoutOrder = props.layoutOrder
	local universeId = props.universeId

	local dispatch = useDispatch()

	local signalState = SignalsReact.useSignalState(Game.getFollowingsStore(false).getAndFetchFollowing(universeId).data)
	local isFollowing = signalState and signalState.isFollowing or false

	local signalState2 = SignalsReact.useSignalState(Game.getGameInfoStore(false).getAndFetchGameInfo(universeId).data)
	local name = signalState2 and signalState2.name or ""

	local localization = useLocalization({
		notifications = "Feature.GameFollows.LabelNotifications",
		notificationsTurnedOn = { "Feature.GameFollows.TooltipTurnedOnNotifications", experienceName = name },
		notificationsTurnedOff = { "Feature.GameFollows.TooltipTurnedOffNotifications", experienceName = name },
	})

	local rootPlaceId = signalState2 and signalState2.rootPlaceId or nil

	local callback = React.useCallback(function()
		local flag = not isFollowing

		if rootPlaceId then
			gameFollow({
				uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
				placeId = rootPlaceId,
				state = flag and "on" or "off",
				ctx = "ExperienceDetailsNotifyChip",
				universeId = if FFlagLuaAppAddUniverseIdToEngagementEvents then universeId else nil,
			}, "ExperienceDetailsNotifyChip")
		end

		return Game.getFollowingsStore(false).updateFollowing(universeId, flag)
	end, { universeId, rootPlaceId, isFollowing })

	local callback2 = React.useCallback(function(data)
		if not data then
			return
		end

		if data.type == "error" then
			local toastMessage = "Feature.GameFollows.TooltipFollowLimitReached"
			if data.errorType == "LimitReached" then
				toastMessage = "Feature.GameFollows.TooltipNotificationsLimitReached"
			elseif data.errorType == "NetworkError" then
				toastMessage = "Feature.Toast.NetworkingError.SomethingIsWrong"
			end

			dispatch(SetCurrentToastMessage({
				toastType =
					if data.errorType == "LimitReached" then ToastType.GameFollowError else ToastType.NetworkingError,
				toastMessage = toastMessage,
			}))
		elseif data.type == "success" then
			if data.isFollowing then
				dispatch(SetCurrentToastMessage({
					toastType = ToastType.NotificationsTurnedOn,
					toastMessage = localization.notificationsTurnedOn,
					isLocalized = true,
				}))
			else
				dispatch(SetCurrentToastMessage({
					toastType = ToastType.NotificationsTurnedOff,
					toastMessage = localization.notificationsTurnedOff,
					isLocalized = true,
				}))
			end
		end
	end, { dispatch, name, localization })

	local onActivated = useOptimisticUpdateStatus(callback, callback2)

	local appPolicy = useAppPolicy(function(p)
		return p.getNotificationsCanReceiveExperience()
	end)

	if not appPolicy then
		return nil
	end

	return React.createElement(SduiChip, {
		text = localization.notifications,
		leadingIconName = Foundation.Enums.IconName.Bell,
		leadingIconVariant = if isFollowing then Foundation.Enums.IconVariant.Filled else nil,
		onActivated = onActivated,
		layoutOrder = layoutOrder,
	})
end

return React.memo(ExperienceDetailsNotifyChip)