local Package = script.Parent.Parent
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local CoreGui = game:GetService("CoreGui")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local CompleteRequest = require(Package.Actions.CompleteRequest)
local PromptState = require(Package.Enums.PromptState)
local RequestType = require(Package.Enums.RequestType)
local PurchaseError = require(Package.Enums.PurchaseError)

local SelectedRobuxPackage = require(Package.Utils.SelectedRobuxPackage)

local Counter = require(Package.Enums.Counter)
local sendCounter = require(Package.Thunks.sendCounter)

local Analytics = require(Package.Services.Analytics)
local PublicBindables = require(Package.Services.PublicBindables)
local Thunk = require(Package.Thunk)

local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(Package.Parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs

local list = {
	Analytics,
	PublicBindables,
}

local function completeRequest()
	return Thunk.new(script.Name, list, function(object, analytics)
		local analytics2 = analytics[Analytics]
		local state = object:getState()
		local requestType = state.promptRequest.requestType
		local purchaseError = state.purchaseError
		local id = state.promptRequest.id
		local hasCompletedPurchase = state.hasCompletedPurchase

		local robuxProductId = SelectedRobuxPackage.getRobuxProductId(state)
		local productId = state.productInfo and state.productInfo.productId

		if state.promptState == PromptState.U13PaymentModal then
			analytics2.signalScaryModalCanceled(productId, "U13PaymentModal", robuxProductId)
		elseif state.promptState == PromptState.U13MonthlyThreshold1Modal then
			analytics2.signalScaryModalCanceled(productId, "U13MonthlyThreshold1Modal", robuxProductId)
		elseif state.promptState == PromptState.U13MonthlyThreshold2Modal then
			analytics2.signalScaryModalCanceled(productId, "U13MonthlyThreshold2Modal", robuxProductId)
		elseif state.promptState == PromptState.ParentalConsentWarningPaymentModal13To17 then
			analytics2.signalScaryModalCanceled(productId, "ParentalConsentWarningPaymentModal13To17", robuxProductId)
		end

		if state.promptState == PromptState.PurchaseComplete then
			object:dispatch(sendCounter(Counter.Success))
		elseif state.promptState == PromptState.Error then
			object:dispatch(sendCounter(Counter.Failed))
		else
			object:dispatch(sendCounter(Counter.Cancelled))
		end

		if requestType == RequestType.Product then
			local userId = Players.LocalPlayer.UserId

			MarketplaceService:SignalPromptProductPurchaseFinished(userId, id, hasCompletedPurchase)
		elseif requestType == RequestType.GamePass then
			MarketplaceService:SignalPromptGamePassPurchaseFinished(Players.LocalPlayer, id, hasCompletedPurchase)
		elseif requestType == RequestType.Bundle then
			MarketplaceService:SignalPromptBundlePurchaseFinished(Players.LocalPlayer, id, hasCompletedPurchase)
		elseif requestType == RequestType.Asset then
			MarketplaceService:SignalPromptPurchaseFinished(Players.LocalPlayer, id, hasCompletedPurchase)

			local assetTypeId = state.productInfo.assetTypeId
			if hasCompletedPurchase and assetTypeId then
				pcall(function()
					MarketplaceService:SignalAssetTypePurchased(Players.LocalPlayer, assetTypeId)
				end)
			end
		elseif requestType == RequestType.Subscription then
			MarketplaceService:SignalPromptSubscriptionPurchaseFinished(
				id,
				hasCompletedPurchase or purchaseError == PurchaseError.AlreadySubscribed
			)
		elseif FFlagEnableUnifiedPurchaseFlowForDevSubs and requestType == RequestType.DeveloperSubscription then
			MarketplaceService:SignalPromptSubscriptionPurchaseFinished(
				state.promptRequest.subscriptionId,
				hasCompletedPurchase or purchaseError == PurchaseError.AlreadySubscribed
			)
		end

		local publicBindables = analytics[PublicBindables]
		local windowStateChangedBindable = publicBindables.getWindowStateChangedBindable()
		if windowStateChangedBindable then
			windowStateChangedBindable:Fire({
				isShown = false,
				hasCompletedPurchase = hasCompletedPurchase,
			})
		end
		if state.purchaseCallbacks.onFlowComplete then
			state.purchaseCallbacks.onFlowComplete()
		end
		return object:dispatch(CompleteRequest())
	end)
end

return completeRequest