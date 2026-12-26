local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local completeRobloxSubscriptionUpsellFlow = require(RobloxSubscriptionPurchaseApp.Actions.completeRobloxSubscriptionUpsellFlow)

local function useHeadlessSubscriptionErrorCompletion()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local signalState = SignalsReact.useSignalState(robloxSubscriptionStore.getPromptState)

	React.useEffect(function()
		if signalState == PromptState.Error then
			completeRobloxSubscriptionUpsellFlow()
		end
	end, { signalState })
end

return useHeadlessSubscriptionErrorCompletion