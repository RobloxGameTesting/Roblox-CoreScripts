local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local HttpRequest = require(script.Parent.HttpRequest)

local featureNames = game:DefineFastString("RobloxPlusAmpFeatureName", "IsRobloxPlusSubscribed")
local namespace = game:DefineFastString("RobloxPlusAmpNamespace", "subscriptions/PlusSubscription")

local function getAmpFeatureAccess()
	local text = Url.APIS_URL .. "access-management/v1/feature-access?" .. Url:makeQueryString({
		featureNames = featureNames,
		namespace = namespace,
	})
	local httpRequest = HttpRequest.new()

	return httpRequest:get(text)
		:andThen(function(p)
			local features = p and p.features
			if type(features) == "table" and #features > 0 then
				return features[1].access
			end
			return nil
		end)
		:catch(function()
			return Promise.resolve(nil)
		end)
end

return getAmpFeatureAccess