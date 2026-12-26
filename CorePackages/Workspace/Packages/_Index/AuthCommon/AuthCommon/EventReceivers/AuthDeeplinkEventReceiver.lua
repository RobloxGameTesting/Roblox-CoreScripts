local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)
local useSignalState = require(parent.SignalsReact).useSignalState
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local RoactServiceTags = require(parent.RoactServiceTags)
local RoactNetworking = RoactServiceTags.RoactNetworking
local RoactAnalytics = RoactServiceTags.RoactAnalytics
local AppLinking = RoactServiceTags.AppLinking
local AppOmniRecommendationsRequest = RoactServiceTags.AppOmniRecommendationsRequest

local DeepLink = require(parent.DeepLink)
local LoginStatus = require(parent.RobloxAppEnums).LoginStatus
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus

local useEffect = React.useEffect
local useCallback = React.useCallback
local useState = React.useState

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableDeepLinkHistoryWithModalAPI = SharedFlags.FFlagEnableDeepLinkHistoryWithModalAPI
local FFlagUseSignalsForAuthenticationStatus = SharedFlags.FFlagUseSignalsForAuthenticationStatus

local getAuthenticationStatusStore = if FFlagUseSignalsForAuthenticationStatus
	then require(parent.AuthenticationStatus).GetAuthenticationStatusStore
	else nil

local FFlagUseSignalsForStartup = SharedFlags.FFlagUseSignalsForStartup

local getStartupStore = if FFlagUseSignalsForStartup then require(parent.StartupStore).GetStartupStore else nil

local PostAuthDeepLinkAvailableSignal = require(script.Parent.PostAuthDeepLinkAvailableSignal)
local PostAuthPendingLuaUrlAvailableSignal = require(script.Parent.PostAuthPendingLuaUrlAvailableSignal)
local PreAuthDeepLinkHandler = require(script.Parent.PreAuthDeepLinkHandler)

local PreAuthDeepLinkUrlStore = require(AuthCommon.Stores).PreAuthDeepLinkUrlStore

local FFlagEnablePreAuthDeepLinkHandler = require(AuthCommon.Flags.FFlagEnablePreAuthDeepLinkHandler)

return function(p)
	local roactService = useRoactService(AppLinking)

	local monoDeps = p.monoDeps
	local launchApp = monoDeps.LaunchApp
	local resetAppState = monoDeps.ResetAppState

	local networking = useRoactService(RoactNetworking)
	local dispatch = useDispatch()
	local omniRecommendationsRequest = useRoactService(AppOmniRecommendationsRequest)
	local analytics = useRoactService(RoactAnalytics)
	local appPolicy = useAppPolicy(function(p)
		return p
	end)

	local v = {
		networking = networking,
		launchApp = launchApp,
		dispatch = dispatch,
		omniRecommendationsRequest = omniRecommendationsRequest,
		analytics = analytics,
		appPolicy = appPolicy,
		resetAppState = resetAppState,
	}

	local state, setState = useState({
		url = nil,
		attributionUrl = nil,
	})

	local state2, setState2 = useState({
		hasPendingUrl = false,
		attributionUrl = nil,
		url = nil,
	})

	local v2 = if FFlagUseSignalsForAuthenticationStatus
		then useSignalState(getAuthenticationStatusStore(false).getStatus) == LoginStatus.LOGGED_OUT
		else useSelector(function(p)
			return p.AuthenticationStatus.status == LoginStatus.LOGGED_OUT
		end)

	local v3 = if FFlagUseSignalsForStartup
		then useSignalState(getStartupStore(false).getAppLoadingStarted)
		else useSelector(function(p)
			return p.Startup.AppDataStatus ~= retrievalStatus.NotStarted
		end)

	local deepLinkLuaReceiverStatusStore
	if FFlagEnableDeepLinkHistoryWithModalAPI then
		deepLinkLuaReceiverStatusStore = DeepLink.DeepLinkLuaReceiverStatusStore(false)
	end

	local callback = useCallback(function()
		if not roactService then
			return
		end

		local v4 = not v2 and v3

		if v4 then
			PreAuthDeepLinkUrlStore.setUrl(nil)

			if FFlagEnableDeepLinkHistoryWithModalAPI then
				deepLinkLuaReceiverStatusStore.setDeepLinkLuaPostAuthReceiverStatus(
					DeepLink.DeepLinkLuaPostAuthReceiverStatus.Ready,
					state and state.url
				)
			end

			if state and state.url then
				PostAuthDeepLinkAvailableSignal:fire(state)

				setState({
					url = nil,
					attributionUrl = nil,
				})
			end

			if state2 and state2.hasPendingUrl then
				PostAuthPendingLuaUrlAvailableSignal:fire(state2)
				setState2({
					hasPendingUrl = false,
					attributionUrl = nil,
					url = nil,
				})
			end
		elseif FFlagEnableDeepLinkHistoryWithModalAPI then
			deepLinkLuaReceiverStatusStore.setDeepLinkLuaPostAuthReceiverStatus(
				DeepLink.DeepLinkLuaPostAuthReceiverStatus.Disconnected,
				nil
			)
		end

		roactService:getAndClearLastPendingURL():andThen(function(p)
			if not p or not p.hasPendingUrl then
				return
			end

			if v4 then
				PostAuthPendingLuaUrlAvailableSignal:fire(p)
			else
				PreAuthDeepLinkUrlStore.setUrl(p.url)
				setState2(p)
			end
		end)

		roactService:listenForLuaURLs(function(url, attributionUrl)
			if FFlagEnablePreAuthDeepLinkHandler and PreAuthDeepLinkHandler.isPreauthDeeplink(url) then
				PreAuthDeepLinkHandler.firePreauthDeeplink(url, v)
				return
			end

			if v4 then
				PostAuthDeepLinkAvailableSignal:fire({
					url = url,
					attributionUrl = attributionUrl,
				})
			else
				PreAuthDeepLinkUrlStore.setUrl(url)
				local urls = {
					url = url,
					attributionUrl = attributionUrl,
				}
				setState(urls)
			end
		end)
	end, {
		roactService,
		v2,
		v3,
		PostAuthDeepLinkAvailableSignal,
		state,
		state2,
	})

	useEffect(function()
		callback()

		return function()
			if roactService then
				roactService:stopListeningForLuaURLs()
			end
		end
	end, { callback })
	return nil
end