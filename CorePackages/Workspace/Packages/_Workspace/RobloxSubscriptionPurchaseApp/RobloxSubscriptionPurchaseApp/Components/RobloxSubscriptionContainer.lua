local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)

local completeRobloxSubscriptionUpsellFlow = require(RobloxSubscriptionPurchaseApp.Actions.completeRobloxSubscriptionUpsellFlow)

local SignalsReact = require(parent.SignalsReact)

local useNativePurchaseFinishedListener = require(RobloxSubscriptionPurchaseApp.Hooks.useNativePurchaseFinishedListener)
local useRobloxSubscriptionChangedListener = require(RobloxSubscriptionPurchaseApp.Hooks.useRobloxSubscriptionChangedListener)
local useSubscriptionPollingTimeoutGuard = require(RobloxSubscriptionPurchaseApp.Hooks.useSubscriptionPollingTimeoutGuard)
local useMembershipConfigChangePoller = require(RobloxSubscriptionPurchaseApp.Hooks.useMembershipConfigChangePoller)
local FFlagPlusMembershipConfigChangeCheck = require(parent.SharedFlags).FFlagPlusMembershipConfigChangeCheck
local FFlagOnboardingSheetLayout = require(parent.SharedFlags).FFlagOnboardingSheetLayout
local FFlagRobloxPlusSheetLayoutOptions = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusSheetLayoutOptions)

local Sheet = Foundation.Sheet
local DialogSize = Foundation.Enums.DialogSize

local BlackbirdSheetContent = require(script.Parent.BlackbirdSheetContent)
local ErrorSheetContent = require(script.Parent.ErrorSheetContent)

local signalStateSet = { [PromptState.Error] = true }

local signalStateSet2 = {
	[PromptState.SubscriptionPurchaseUIReady] = true,
	[PromptState.SubscriptionPurchaseInProgress] = true,
	[PromptState.SubscriptionStatusPolling] = true,
	[PromptState.Error] = true,
}

local function RobloxSubscriptionContainer()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local signalState = SignalsReact.useSignalState(robloxSubscriptionStore.getPromptState)

	useNativePurchaseFinishedListener()
	useRobloxSubscriptionChangedListener()
	useSubscriptionPollingTimeoutGuard()
	if FFlagPlusMembershipConfigChangeCheck then
		useMembershipConfigChangePoller()
	end

	local signalState2
	if FFlagRobloxPlusSheetLayoutOptions then
		signalState2 = SignalsReact.useSignalState(robloxSubscriptionStore.getPurchaseUIOptions)
	end

	local blackbirdSheetContent = BlackbirdSheetContent()
	local result = ErrorSheetContent()

	local v = if signalStateSet[signalState] == true then result else blackbirdSheetContent

	return signalStateSet2[signalState] == true and React.createElement(Sheet.Root, {
		onClose = function()
			completeRobloxSubscriptionUpsellFlow()
		end,
		preferCenterSheet = true,

		size = if FFlagRobloxPlusSheetLayoutOptions and signalState2 and signalState2.sheetSize and not signalStateSet[signalState]
			then signalState2.sheetSize
			else DialogSize.Medium,
	}, {
		Header = v.Header,
		FullBleed = if FFlagOnboardingSheetLayout then v.FullBleed else nil,
		Content = v.Content,
		Actions = v.Actions,
	}) or nil
end

return RobloxSubscriptionContainer