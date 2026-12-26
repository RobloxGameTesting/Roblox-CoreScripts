local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local default = require(parent.LinkingProtocol).LinkingProtocol.default
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local Logger = require(ServerTriggeredModals.Logger)
local reportPromptImpression = require(ServerTriggeredModals.reportPromptImpression)
local sendModalImpressionEvent = require(parent.ServerTriggeredModalImpressions).sendModalImpressionEvent
local PromptsEntryPoint = require(script.Parent.PromptsEntryPoint)
local PromptsTypes = require(script.Parent.Types.PromptsTypes)
local createModalSignalStore = require(ServerTriggeredModals.SignalStores.createModalSignalStore)
local EntryPoint = require(ServerTriggeredModals.EntryPoint)

local SharedFlags = require(parent.SharedFlags)
local FFlagRobloxSubscriptionOnboardingSheet = SharedFlags.FFlagRobloxSubscriptionOnboardingSheet

local initiateRobloxSubscriptionPurchase = RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase
local SurfaceName = RobloxSubscriptionPurchaseApp.SurfaceName
local SurfaceContext = RobloxSubscriptionPurchaseApp.SurfaceContext
local RobloxPlusSheetKind = RobloxSubscriptionPurchaseApp.RobloxPlusSheetKind
local RobloxSubscriptionFlowCompleteReason = RobloxSubscriptionPurchaseApp.RobloxSubscriptionFlowCompleteReason

local currentUserIdSet = {}

local signal, fn = Signals.createSignal(nil)

local function handlePromptsResponse(p)
	if type(p) ~= "table" then
		return
	end

	local custom_prompts = p.custom_prompts
	if type(custom_prompts) ~= "table" or custom_prompts.PlusUpsellSheetHomeLaunch == nil then
		return
	end

	local currentUserId = LocalUserIdStore.getCurrentUserId(false)
	if currentUserId == "" or currentUserIdSet[currentUserId] then
		return
	end
	currentUserIdSet[currentUserId] = true
	fn(currentUserId)
end

local function useIsScreenFocused()
	local context = React.useContext(RoactNavigation.Context)
	local state, setState = React.useState(context ~= nil and context.isFocused())

	React.useEffect(function()
		if context == nil then
			setState(false)
			return
		end
		local listener = context.addListener(RoactNavigation.Events.WillFocus, function()
			setState(true)
		end)
		local listener2 = context.addListener(RoactNavigation.Events.WillBlur, function()
			setState(false)
		end)
		setState(context.isFocused())

		return function()
			listener.remove()
			listener2.remove()
		end
	end, { context })

	return state
end

local function usePlusUpsellSheetPrompt(data)
	local entryPoint = data.entryPoint
	local hasShownKey = data.hasShownKey
	local modalSignalStore = data.modalSignalStore

	local signalState = SignalsReact.useSignalState(signal)
	local isScreenFocused = useIsScreenFocused()
	local result = useSelector(function(p)
		return p.CentralOverlay and p.CentralOverlay.OverlayType
	end)

	React.useEffect(function()
		if entryPoint ~= PromptsEntryPoint.HomepageLaunch or signalState == nil then
			return
		end
		if not isScreenFocused or result ~= nil then
			return
		end

		if signal(false) ~= signalState then
			return
		end

		if
			modalSignalStore.getHasShownGetter(hasShownKey)(false)
			or modalSignalStore.getMetadataGetter(hasShownKey)(false)
		then
			return
		end
		if signalState ~= LocalUserIdStore.getCurrentUserId(false) then
			fn(nil)
			return
		end

		fn(nil)
		modalSignalStore.setHasShown(hasShownKey, true)

		local v = if FFlagRobloxSubscriptionOnboardingSheet
			then {
				onFlowComplete = function(p)
					if p ~= RobloxSubscriptionFlowCompleteReason.UpsellPurchaseSucceeded then
						return
					end

					default:detectURL("roblox://navigation/plus_onboarding")
				end,
			}
			else nil

		initiateRobloxSubscriptionPurchase(
			{ sheetKind = RobloxPlusSheetKind.TT },
			v,
			nil,
			SurfaceName.HomepageLaunchPrompt,
			SurfaceContext.InApp
		)

		reportPromptImpression("PlusUpsellSheetHomeLaunch", "PlusUpsellSheetHomeLaunch"):catch(function()
			Logger:warning("Failed to report Plus upsell sheet prompt impression")
		end)
		sendModalImpressionEvent("PlusUpsellSheetHomeLaunch", "PlusUpsellSheetHomeLaunch")
	end, { entryPoint, signalState, isScreenFocused, result, modalSignalStore, hasShownKey })
end

local function resetForTests()
	table.clear(currentUserIdSet)
	fn(nil)
end

return {
	handlePromptsResponse = handlePromptsResponse,
	usePlusUpsellSheetPrompt = usePlusUpsellSheetPrompt,
	resetForTests = resetForTests,
}