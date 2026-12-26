local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local SetPromptState = require(PurchasePrompt.Actions.SetPromptState)
local BalanceInfoRecieved = require(PurchasePrompt.Actions.BalanceInfoRecieved)
local PurchaseCompleteRecieved = require(PurchasePrompt.Actions.PurchaseCompleteRecieved)
local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local PromptNativeUpsellSuggestions = require(PurchasePrompt.Actions.PromptNativeUpsellSuggestions)

local types = require(PurchasePrompt.types)
local PurchaseFlow = require(PurchasePrompt.Enums.PurchaseFlow)
local UpsellFlow = require(PurchasePrompt.Enums.UpsellFlow)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local PromptState = require(PurchasePrompt.Enums.PromptState)
local RequestType = require(PurchasePrompt.Enums.RequestType)

local Counter = require(PurchasePrompt.Enums.Counter)
local sendCounter = require(PurchasePrompt.Thunks.sendCounter)

local RobuxUpsell = require(PurchasePrompt.Models.RobuxUpsell)
local getRobuxUpsellSuggestions = require(PurchasePrompt.Network.getRobuxUpsellSuggestions)
local getBalanceInfo = require(PurchasePrompt.Network.getBalanceInfo)
local Network = require(PurchasePrompt.Services.Network)
local Analytics = require(PurchasePrompt.Services.Analytics)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local completeRequest = require(PurchasePrompt.Thunks.completeRequest)
local getPlayerPrice = require(PurchasePrompt.Utils.getPlayerPrice)
local hasPendingRequest = require(PurchasePrompt.Utils.hasPendingRequest)
local getPaymentPlatform = require(PurchasePrompt.Utils.getPaymentPlatform)
local isEligibleForRobuxUpsellPlusButton = require(PurchasePrompt.Utils.isEligibleForRobuxUpsellPlusButton)
local selectPrice = require(PurchasePrompt.Selectors.selectPrice)
local getUpsellFlow = require(PurchasePrompt.NativeUpsell.getUpsellFlow)
local Thunk = require(PurchasePrompt.Thunk)

local purchaseItem = require(script.Parent.purchaseItem)

local defineFastInt = game:DefineFastInt("UpsellAccountBalanceRetryAttemps", 3)
local defineFastInt2 = game:DefineFastInt("UpsellAccountBalanceRetryIntervalSec", 1)

local defineFastFlag = game:DefineFastFlag("RetryAfterUpsellV2", false)
local retryAfterUpsellV2 = require(script.Parent.retryAfterUpsellV2)

local defineFastFlag2 = game:DefineFastFlag("AddUnifiedPurchaseRobuxUpsellCompletedTelemetry2", false)
local logUnifiedPurchaseTelemetryCounter = require(PurchasePrompt.Utils.logUnifiedPurchaseTelemetryCounter)
local UnifiedPurchaseTelemetry = require(PurchasePrompt.Events.UnifiedPurchaseTelemetry)
local FFlagAXMISWithBlackbird = require(PurchasePrompt.Parent.SharedFlags).FFlagAXMISWithBlackbird

local list = {
	Analytics,
	Network,
	ExternalSettings,
}

if defineFastFlag then
	return retryAfterUpsellV2
end

local function retryAfterUpsell(n)
	n = n or defineFastInt

	return Thunk.new(script.Name, list, function(object, analytics)
		local analytics2 = analytics[Analytics]
		local network = analytics[Network]
		local externalSettings = analytics[ExternalSettings]
		local state = object:getState()
		local requestType = state.promptRequest.requestType
		local promptState = state.promptState
		local purchaseFlow = state.purchaseFlow

		local upsellFlow = getUpsellFlow(externalSettings.getPlatform())

		if requestType == RequestType.None then
			return
		end

		if promptState ~= PromptState.UpsellInProgress and promptState ~= PromptState.PollingBalance then
			return
		end

		if
			requestType == RequestType.Subscription
			or FFlagAXMISWithBlackbird and requestType == RequestType.RobuxUpsell
		then
			if promptState == PromptState.UpsellInProgress then
				object:dispatch(PurchaseCompleteRecieved())
				object:dispatch(completeRequest())
			end
		else
			if purchaseFlow == PurchaseFlow.RobuxUpsellV2 or purchaseFlow == PurchaseFlow.LargeRobuxUpsell then
				object:dispatch(SetPromptState(PromptState.PollingBalance))
			end

			return getBalanceInfo(network, externalSettings, false)
				:andThen(function(p)
					local state = object:getState()
					local flag = state.accountInfo.membershipType == 4
					local playerPrice = getPlayerPrice(state.productInfo, flag)

					if not hasPendingRequest(object:getState()) then
						return
					end

					local balance = state.accountInfo.balance
					local robux = p.robux
					object:dispatch(BalanceInfoRecieved(p))
					local state2 = object:getState()

					if balance ~= robux then
						if playerPrice ~= nil and playerPrice > robux then
							if purchaseFlow == PurchaseFlow.LargeRobuxUpsell then
								local platform = externalSettings.getPlatform()
								local paymentPlatform = getPaymentPlatform(platform)

								return getRobuxUpsellSuggestions(
									playerPrice,
									robux,
									paymentPlatform,
									isEligibleForRobuxUpsellPlusButton(
										state2.isUserEligibleForUnifiedPurchaseFlow,
										state2.robloxSubscriptionProducts,
										state2.productPayload,
										selectPrice(state2),
										state2.promptRequest.requestType
									)
								):andThen(
									function(data)
										if not hasPendingRequest(object:getState()) then
											return
										end
										object:dispatch(
											PromptNativeUpsellSuggestions(
												data.products,
												1,
												data.virtualItemBadgeType,
												data.experimentVariant
											)
										)
										object:dispatch(sendCounter(Counter.UpsellModalShownAgain))
									end,
									function()
										if not hasPendingRequest(object:getState()) then
											return
										end

										object:dispatch(SetPromptState(PromptState.LargeRobuxUpsell))
										object:dispatch(sendCounter(Counter.UpsellGenericModalShownAgain))
									end
								)
							end
							if upsellFlow == UpsellFlow.Web then
								object:dispatch(ErrorOccurred(PurchaseError.InvalidFundsUnknown))
							else
								object:dispatch(ErrorOccurred(PurchaseError.InvalidFunds))
							end
							object:dispatch(sendCounter(Counter.UpsellFailedNotEnoughRobux))
						else
							if defineFastFlag2 and state.purchaseAnalyticsMetadata then
								local purchaseAnalyticsMetadata = state.purchaseAnalyticsMetadata
								logUnifiedPurchaseTelemetryCounter(
									UnifiedPurchaseTelemetry.UnifiedRobuxUpsellRobuxPurchaseCompletedCounter,
									purchaseAnalyticsMetadata.surface,
									purchaseAnalyticsMetadata.productType
								)
							end

							object:dispatch(purchaseItem())
						end
					elseif n > 0 then
						delay(defineFastInt2, function()
							object:dispatch(retryAfterUpsell(n - 1))
						end)
					else
						analytics2.signalFailedPurchasePostUpsell()
						if upsellFlow == UpsellFlow.Web then
							object:dispatch(ErrorOccurred(PurchaseError.InvalidFundsUnknown))
						else
							object:dispatch(ErrorOccurred(PurchaseError.InvalidFunds))
						end
						if defineFastFlag2 and state.purchaseAnalyticsMetadata then
							local purchaseAnalyticsMetadata = state.purchaseAnalyticsMetadata
							logUnifiedPurchaseTelemetryCounter(
								UnifiedPurchaseTelemetry.UnifiedRobuxUpsellRobuxPurchaseFailedCounter,
								purchaseAnalyticsMetadata.surface,
								purchaseAnalyticsMetadata.productType
							)
						end
					end
				end)
				:catch(function(err)
					object:dispatch(ErrorOccurred(err))
				end)
		end
	end)
end

return retryAfterUpsell