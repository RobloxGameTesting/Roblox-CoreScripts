local UserAgreements = script:FindFirstAncestor("UserAgreements")
local parent = UserAgreements.Parent

local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSignalState = require(parent.SignalsReact).useSignalState

local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local RoactAnalytics = require(parent.RoactServiceTags).RoactAnalytics
local AppAppLifecycleObserverService = require(parent.RoactServiceTags).AppAppLifecycleObserverService

local LoginStatus = require(parent.RobloxAppEnums).LoginStatus

local SharedFlags = require(parent.SharedFlags)
local FFlagUseSignalsForAuthenticationStatus = SharedFlags.FFlagUseSignalsForAuthenticationStatus

local getAuthenticationStatusStore = if FFlagUseSignalsForAuthenticationStatus
	then require(parent.AuthenticationStatus).GetAuthenticationStatusStore
	else nil

local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local FetchUpdatedUserAgreements = require(script.Parent.FetchUpdatedUserAgreements)

local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local GetFFlagUseUpdatedVNGAgreementsWorkflow = require(parent.SharedFlags).GetFFlagUseUpdatedVNGAgreementsWorkflow

local function selectIsUserLoggedIn(p): boolean
	return p.AuthenticationStatus.status == LoginStatus.LOGGED_IN
end

local function showOverlay(dispatch, popup, agreements, agreementAccepted)
	dispatch(setCentralOverlay(popup, {
		agreements = agreements,
		agreementAccepted = agreementAccepted,
	}, { DisableBackButtonClose = true }))
end

local function shouldShowVngOverlay(items): boolean -- 1 equivalent call inferred from this helper
	for _, item in items do
		if item.action == "ConvertToVngUser" then
			return true
		end
	end
	return false
end

local function useFetchAndHandle()
	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(RoactAnalytics)
	local dispatch = useDispatch()
	local appPolicy = if GetFFlagUseUpdatedVNGAgreementsWorkflow()
		then useAppPolicy(function(p)
			return p.getVNGFormRequired()
		end)
		else nil

	local function fn() end
	if GetFFlagUseUpdatedVNGAgreementsWorkflow() and appPolicy then
		fn = function()
			dispatch(setCentralOverlay(CentralOverlayType.VngContactInfoFormWebviewPopup, {}, {
				DisableBackButtonClose = true,
			}))
		end
	end

	return React.useCallback(function()
		if not roactService or not roactService2 or not dispatch then
			return
		end

		if GetFFlagUseUpdatedVNGAgreementsWorkflow() and appPolicy then
			dispatch(setCentralOverlay(CentralOverlayType.VngComplianceLoadingPopup, {}, {
				DisableBackButtonClose = true,
			}))
		end

		FetchUpdatedUserAgreements(roactService, roactService2):andThen(function(list)
			if not list or #list == 0 then
				if GetFFlagUseUpdatedVNGAgreementsWorkflow() then
					fn()
				end
			elseif shouldShowVngOverlay(list) then -- inferred equivalent call
				if GetFFlagUseUpdatedVNGAgreementsWorkflow() then
					showOverlay(dispatch, CentralOverlayType.VNGUserAgreementsPopup, list, fn)
				else
					showOverlay(dispatch, CentralOverlayType.VNGUserAgreementsPopup, list, function(_)
						dispatch(setCentralOverlay(CentralOverlayType.VngContactInfoFormWebviewPopup, {}))
					end)
				end
			else
				showOverlay(dispatch, CentralOverlayType.UserAgreementsUpdatedPopup, list, nil)
			end
		end, function(_)
			if GetFFlagUseUpdatedVNGAgreementsWorkflow() then
				fn()
			end
		end)
	end, { roactService, roactService2, dispatch })
end

local function useFetchOnForegrounded()
	local roactService = useRoactService(AppAppLifecycleObserverService)

	local v = if FFlagUseSignalsForAuthenticationStatus
		then useSignalState(getAuthenticationStatusStore(false).getStatus) == LoginStatus.LOGGED_IN
		else useSelector(selectIsUserLoggedIn)
	local fetchAndHandle = useFetchAndHandle()

	React.useEffect(function()
		if not roactService or not v then
			return
		end

		local onBecomeActiveConnection = roactService.OnBecomeActive:Connect(fetchAndHandle)
		return function()
			onBecomeActiveConnection:Disconnect()
		end
	end, { roactService, v, fetchAndHandle })
end

local function useFetchOnUserChanged()
	local fetchAndHandle = useFetchAndHandle()

	local v = if FFlagUseSignalsForAuthenticationStatus
		then useSignalState(getAuthenticationStatusStore(false).getStatus) == LoginStatus.LOGGED_IN
		else useSelector(selectIsUserLoggedIn)
	local appPolicy = useAppPolicy(function(p)
		return p.getCheckUserAgreementsUpdatedOnLogin()
	end)
	local state, setState = React.useState(false)

	React.useEffect(function()
		if not v then
			setState(false)
			return
		end

		if appPolicy and not state then
			setState(true)
			fetchAndHandle()
		end
	end, { fetchAndHandle, v, state, appPolicy })
end

local function useUserAgreements()
	useFetchOnUserChanged()
	useFetchOnForegrounded()
end

return useUserAgreements