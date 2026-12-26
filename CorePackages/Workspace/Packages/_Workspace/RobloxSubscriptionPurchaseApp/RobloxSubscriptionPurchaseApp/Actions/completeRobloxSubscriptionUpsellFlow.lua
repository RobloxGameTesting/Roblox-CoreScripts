local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local MarketplaceService = game:GetService("MarketplaceService")

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local GetRobloxSubscriptionProductsModel = require(RobloxSubscriptionPurchaseApp.Models.GetRobloxSubscriptionProductsModel)
local finalizeRobloxSubscriptionUpsellFlow = require(RobloxSubscriptionPurchaseApp.Actions.finalizeRobloxSubscriptionUpsellFlow)
local FFlagFixSignalFinishedOnError = require(RobloxSubscriptionPurchaseApp.Flags.FFlagFixSignalFinishedOnError)

local enablePromptSignalRobloxSubscriptionPurchaseFinished = game:GetEngineFeature("EnablePromptSignalRobloxSubscriptionPurchaseFinished")

local function completeRobloxSubscriptionUpsellFlow()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local didTryPurchasing = robloxSubscriptionStore.getDidTryPurchasing()
	local robloxSubscriptionProductId = robloxSubscriptionStore.getRobloxSubscriptionProductId()
	local skipWaitingForPurchaseResult = robloxSubscriptionStore.getPurchaseFlowOptions().skipWaitingForPurchaseResult
	local promptState = robloxSubscriptionStore.getPromptState()

	if promptState == PromptState.Error or promptState == PromptState.SubscriptionStatusPolling then
		if
			promptState == PromptState.Error
			and FFlagFixSignalFinishedOnError
			and enablePromptSignalRobloxSubscriptionPurchaseFinished
		then
			MarketplaceService:signalPromptRobloxSubscriptionPurchaseFinished(
				robloxSubscriptionProductId,
				didTryPurchasing
			)
		end

		finalizeRobloxSubscriptionUpsellFlow(false)
		return
	end
	robloxSubscriptionStore.setPromptState(PromptState.SubscriptionPurchaseCompleted)

	if enablePromptSignalRobloxSubscriptionPurchaseFinished then
		MarketplaceService:signalPromptRobloxSubscriptionPurchaseFinished(robloxSubscriptionProductId, didTryPurchasing)
	end

	if skipWaitingForPurchaseResult or not didTryPurchasing then
		finalizeRobloxSubscriptionUpsellFlow(false)
		return
	end

	robloxSubscriptionStore.setPromptState(PromptState.SubscriptionStatusPolling)
end

return completeRobloxSubscriptionUpsellFlow