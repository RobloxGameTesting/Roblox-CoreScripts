local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local CentralOverlay = require(parent.CentralOverlay)
local DeepLink = require(parent.DeepLink)
local useSignalState = require(parent.SignalsReact).useSignalState
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local RoactServiceTags = require(parent.RoactServiceTags)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNavigation = require(parent.RoactNavigation)
local SharedFlags = require(parent.SharedFlags)
local NotificationsUpsell = require(parent.NotificationsUpsell)

local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay

local useModalSignalStore = require(ServerTriggeredModals.SignalStores.useModalSignalStore)
local Logger = require(ServerTriggeredModals.Logger)
local EntryPoint = require(ServerTriggeredModals.EntryPoint)
local fetchModalMetadata = require(ServerTriggeredModals.fetchModalMetadata)
local useHandleCustomModalCallback = require(ServerTriggeredModals.useHandleCustomModalCallback)

local FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals = SharedFlags.FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals
local FFlagEnableDeepLinkHistoryWithModalAPI = SharedFlags.FFlagEnableDeepLinkHistoryWithModalAPI
local FFlagSignalsNavP3hMisc = SharedFlags.FFlagSignalsNavP3hMisc

local withNavigationFocusIgnoringNavigation
if FFlagSignalsNavP3hMisc then
	withNavigationFocusIgnoringNavigation = require(parent.RobloxAppNavigation).withNavigationFocusIgnoringNavigation
end

local defineFastInt = game:DefineFastInt("ServerTriggeredModalTrafficPercent", 0)
local defineFastFlag = game:DefineFastFlag("LuaAppAvoidPushUpsellConflicts", false)

local function checkForSduiModal(p)
	local roactService = useRoactService(RoactServiceTags.RoactNetworking)
	local dispatch = useDispatch()
	local modalSignalStore = useModalSignalStore()
	local signalState = useSignalState(modalSignalStore.getMetadataGetter(EntryPoint.HomepageLaunch))
	local signalState2 = useSignalState(modalSignalStore.getHasShownGetter(EntryPoint.HomepageLaunch))

	local signalState3
	if FFlagEnableDeepLinkHistoryWithModalAPI then
		local deepLinkLuaReceiverStatusStore = DeepLink.DeepLinkLuaReceiverStatusStore(false)
		signalState3 = useSignalState(deepLinkLuaReceiverStatusStore.getDeepLinkLuaPostAuthReceiverStatus)
	end

	local state, setState
	if defineFastFlag then
		state, setState = React.useState(false)
	end

	local state2, setState2
	if defineFastFlag then
		state2, setState2 = React.useState(false)
	end

	local isFocused = p.isFocused

	local handleCustomModalCallback = if FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals
		then useHandleCustomModalCallback(EntryPoint.HomepageLaunch, roactService)
		else nil

	if defineFastFlag then
		React.useEffect(function()
			setState2(true)
			NotificationsUpsell.setupPushNotificationsUpsell.ShouldShowUpsell(
				NotificationsUpsell.NotificationsUpsellConstants.ModalKey.PushUpsellHome,
				false
			)
				:andThen(function(flag)
					if flag then
						setState(true)
					end
				end)
				:catch(function(err)
					Logger:error(`Failed to evaluate push upsell: {err}`)
				end)
				:finally(function()
					setState2(false)
				end)
		end, {})
	end

	React.useEffect(function()
		if defineFastInt <= math.random(0, 99) then
			return
		end

		if
			FFlagEnableDeepLinkHistoryWithModalAPI
			and signalState3 ~= DeepLink.DeepLinkLuaPostAuthReceiverStatus.Ready
		then
			return
		end

		local result = fetchModalMetadata(roactService, EntryPoint.HomepageLaunch):catch(function(err)
			Logger:error(`Failed to fetch modal metadata for home page launch: {err}`)
		end)

		return function()
			result:cancel()
		end
	end, { roactService, if FFlagEnableDeepLinkHistoryWithModalAPI then signalState3 else nil })

	React.useEffect(
		function()
			if signalState2 then
				return
			end

			if not signalState then
				return
			end

			if not isFocused then
				return
			end

			if defineFastFlag and (state2 or state) then
				return
			end

			modalSignalStore.setHasShown(EntryPoint.HomepageLaunch, true)

			if FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals then
				if signalState.isCustomHandler then
					handleCustomModalCallback(signalState)
				else
					dispatch(SetCentralOverlay(CentralOverlayType.SduiModal, {
						sduiComponentConfig = signalState.sduiConfig,
						modalId = signalState.modalId,
						modalType = signalState.modalType,
					}))
				end
			else
				dispatch(SetCentralOverlay(CentralOverlayType.SduiModal, {
					sduiComponentConfig = signalState.sduiConfig,
					modalId = signalState.modalId,
					modalType = signalState.modalType,
				}))
			end
		end,
		{
			signalState2,
			signalState,
			isFocused,
			dispatch,
			if FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals then handleCustomModalCallback else nil,
			if FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals then modalSignalStore else nil,
			if defineFastFlag then state2 else nil,
			if defineFastFlag then state else nil,
		}
	)

	return nil
end

if FFlagSignalsNavP3hMisc then
	return withNavigationFocusIgnoringNavigation(checkForSduiModal)
end

checkForSduiModal = RoactNavigation.withNavigationFocus(checkForSduiModal)

return React.memo(checkForSduiModal)