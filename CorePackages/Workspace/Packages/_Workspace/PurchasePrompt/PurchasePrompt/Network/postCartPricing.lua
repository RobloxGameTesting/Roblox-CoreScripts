local Package = script.Parent.Parent
local parent = Package.Parent

local PurchasePromptLite = require(parent.PurchasePromptLite)

local Promise = require(Package.Promise)
local types = require(Package.types)
local UnifiedPurchaseTelemetry = require(Package.Events.UnifiedPurchaseTelemetry)
local logUnifiedPurchaseTelemetryCounter = require(Package.Utils.logUnifiedPurchaseTelemetryCounter)

local function buildCartPricingRequestBody(items, unselectedOffers) -- 1 equivalent call inferred from this helper
	local cartPricingRequestBody = {
		featureKey = "MARKETPLACE_CART",
		items = items,
	}
	if unselectedOffers ~= nil then
		cartPricingRequestBody.unselectedOffers = unselectedOffers
	end
	return cartPricingRequestBody
end

local function postCartPricing(p, list, unselectedOffers, p2, p3)
	if list == nil or #list == 0 or p.postCartPricing == nil then
		return Promise.resolve(nil)
	end

	return p.postCartPricing(buildCartPricingRequestBody(list, unselectedOffers)) -- inferred equivalent call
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

			warn(string.format("postCartPricing failed: %s", tostring(err)))
			return nil
		end)
end

return postCartPricing