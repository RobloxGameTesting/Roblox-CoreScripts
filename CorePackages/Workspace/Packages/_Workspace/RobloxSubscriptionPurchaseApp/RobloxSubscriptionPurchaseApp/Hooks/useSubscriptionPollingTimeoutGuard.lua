local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local finalizeRobloxSubscriptionUpsellFlow = require(RobloxSubscriptionPurchaseApp.Actions.finalizeRobloxSubscriptionUpsellFlow)
local transitionToError = require(RobloxSubscriptionPurchaseApp.Actions.transitionToError)
local ErrorReason = require(RobloxSubscriptionPurchaseApp.Enums.ErrorReason)
local FFlagPlusMembershipConfigChangeCheck = require(parent.SharedFlags).FFlagPlusMembershipConfigChangeCheck
local FIntPlusUpgradePollingTimeoutSeconds = require(RobloxSubscriptionPurchaseApp.Flags.FIntPlusUpgradePollingTimeoutSeconds)

local defineFastInt = game:DefineFastInt("RobloxSubscriptionPurchasePollingTimeoutSeconds", 4)

local function useSubscriptionPollingTimeoutGuard()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local ref = React.useRef(robloxSubscriptionStore)

	local signalState = SignalsReact.useSignalState(robloxSubscriptionStore.getPromptState)
	local signalState2 = SignalsReact.useSignalState(robloxSubscriptionStore.getIsNativePurchase)

	React.useEffect(function()
		if signalState ~= PromptState.SubscriptionStatusPolling then
			return
		end

		local flag = false

		local duration
		if FFlagPlusMembershipConfigChangeCheck and ref.current.getMembershipConfigSnapshot() ~= nil then
			duration = FIntPlusUpgradePollingTimeoutSeconds
		else
			duration = defineFastInt
		end

		task.delay(duration, function()
			if flag then
				return
			end

			local current = ref.current

			if current.getPromptState() == PromptState.SubscriptionStatusPolling then
				if current.getIsNativePurchase() then
					transitionToError(ErrorReason.GenericError, "useSubscriptionPollingTimeoutGuard")
				else
					finalizeRobloxSubscriptionUpsellFlow(false)
				end
			end
		end)

		return function()
			flag = true
		end
	end, { signalState, signalState2 })
end

return useSubscriptionPollingTimeoutGuard