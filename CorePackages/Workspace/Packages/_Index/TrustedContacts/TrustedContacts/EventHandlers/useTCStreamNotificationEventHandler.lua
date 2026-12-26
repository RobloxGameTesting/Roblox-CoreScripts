local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local useLocalization = require(parent.Localization).Hooks.useLocalization
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Sources = SocialLuaAnalytics.Analytics.Enums.Sources

local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function useTCStreamNotificationEventHandler()
	local dispatch = useDispatch()

	local localization = useLocalization({ somethingIsWrongToast = "Feature.Toast.NetworkingError.SomethingIsWrong" })

	local callback = React.useCallback(
		function(p)
			local callback = p and p.callback
			local sender_userid = p and p.clientEventsPayload and p.clientEventsPayload.sender_userid

			if sender_userid then
				local v = {
					name = AppPage.TrustedContactsModal,
					props = {
						userId = sender_userid,
						source = Sources.StreamNotification,
						onRequestAccepted = callback,
					},
				}
				if FFlagSignalsNavP3Dispatch then
					navigationCommands.down(navigationCommands.fromLegacyPage(v), true)
				else
					dispatch(NavigateDown(v, true))
				end
			else
				dispatch(setCurrentToastMessage({
					toastMessage = localization.somethingIsWrongToast,
					isLocalized = true,
				}))
			end
		end,
		{ dispatch, localization }
	)

	return callback
end

return useTCStreamNotificationEventHandler