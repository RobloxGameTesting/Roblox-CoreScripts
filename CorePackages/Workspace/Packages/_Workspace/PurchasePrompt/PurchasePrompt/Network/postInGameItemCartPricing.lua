local Package = script.Parent.Parent
local parent = Package.Parent

local PurchasePromptLite = require(parent.PurchasePromptLite)

local Promise = require(Package.Promise)
local types = require(Package.types)
local UnifiedPurchaseTelemetry = require(Package.Events.UnifiedPurchaseTelemetry)
local logUnifiedPurchaseTelemetryCounter = require(Package.Utils.logUnifiedPurchaseTelemetryCounter)

local function buildRequestBody(userId: number, featureKey: string, items, offerIds)
	local requestBody = {
		userId = userId,
		featureKey = featureKey,
		items = items,
	}

	if offerIds ~= nil and #offerIds > 0 then
		local offerSelections = {}
		for _, offerId in offerIds do
			table.insert(offerSelections, {
				offerId = offerId,
				selectionType = "OFFER_SELECTION_TYPE_EXCLUDED",
			})
		end
		requestBody.offerSelections = offerSelections
	end
	return requestBody
end

local function postInGameItemCartPricing(p, userId: number, featureKey: string, list, list2, p2, p3)
	if list == nil or #list == 0 or p.postInGameItemCartPricing == nil then
		return Promise.resolve(nil)
	end

	return p.postInGameItemCartPricing(buildRequestBody(userId, featureKey, list, list2))
		:andThen(function(p)
			logUnifiedPurchaseTelemetryCounter(
				UnifiedPurchaseTelemetry.UnifiedCartPricingFetchSucceededCounter,
				p2,
				p3
			)
			return p
		end)
		:catch(function(err)
			logUnifiedPurchaseTelemetryCounter(
				UnifiedPurchaseTelemetry.UnifiedCartPricingFetchFailedCounter,
				p2,
				p3
			)

			warn(string.format("postInGameItemCartPricing failed: %s", tostring(err)))
			return nil
		end)
end

return postInGameItemCartPricing