local AppStorageService = game:GetService("AppStorageService")

local PurchasePromptLite = script:FindFirstAncestor("PurchasePromptLite")
local parent = PurchasePromptLite.Parent
local Url = require(parent.Http).Url
local Promise = require(parent.Promise)

local function APIGetRobloxSubscriptionMetadata(callback)
	if callback == nil then
		return Promise.reject()
	end

	local text = string.format("%sroblox-subscriptions/v1/metadata", Url.APIS_URL)

	return callback(text, "GET"):andThen(function(p)
		return Promise.resolve(p.responseBody)
	end, function(err)
		return Promise.reject(err)
	end)
end

local function getUnifiedPurchaseFlowIsUserEligibleFromStorage(): boolean -- 1 equivalent call inferred from this helper
	local unifiedPurchaseFlowIsUserEligible = AppStorageService:GetItem("UnifiedPurchaseFlowIsUserEligible")
	return unifiedPurchaseFlowIsUserEligible == "true"
end

local function getUnifiedPurchaseFlowExpirationTimeSecondsUTCFromStorage(): number -- 1 equivalent call inferred from this helper
	local unifiedPurchaseFlowExpirationTimeSecondsUTC = AppStorageService:GetItem("UnifiedPurchaseFlowExpirationTimeSecondsUTC")
	return tonumber(unifiedPurchaseFlowExpirationTimeSecondsUTC) or -1
end

local function persistUnifiedPurchaseFlowMetadata(isUserEligibleForUnifiedPurchaseFlow: boolean, p: number) -- 1 equivalent call inferred from this helper
	if isUserEligibleForUnifiedPurchaseFlow then
		AppStorageService:SetItem("UnifiedPurchaseFlowIsUserEligible", "true")
	else
		AppStorageService:SetItem("UnifiedPurchaseFlowIsUserEligible", "false")
	end

	AppStorageService:SetItem("UnifiedPurchaseFlowExpirationTimeSecondsUTC", tostring(p))

	AppStorageService:Flush()
end

local function getIsUserEligibleForUnifiedPurchaseFlow(callback, userId: string?)
	if userId == "DeveloperSubscription" then
		return Promise.resolve(true)
	end

	local result = os.time(os.date("!*t"))
	local unifiedPurchaseFlowExpirationTimeSecondsUTC = getUnifiedPurchaseFlowExpirationTimeSecondsUTCFromStorage() -- inferred equivalent call
	if unifiedPurchaseFlowExpirationTimeSecondsUTC ~= -1 and result < unifiedPurchaseFlowExpirationTimeSecondsUTC then
		local unifiedPurchaseFlowIsUserEligible = getUnifiedPurchaseFlowIsUserEligibleFromStorage() -- inferred equivalent call
		return Promise.resolve(unifiedPurchaseFlowIsUserEligible)
	end

	return APIGetRobloxSubscriptionMetadata(callback):andThen(function(p)
		local unifiedPurchaseFlowMetadata = p.unifiedPurchaseFlowMetadata
		local isUserEligibleForUnifiedPurchaseFlow = unifiedPurchaseFlowMetadata.isUserEligibleForUnifiedPurchaseFlow
		local expiresInSeconds = unifiedPurchaseFlowMetadata.expiresInSeconds or 0

		persistUnifiedPurchaseFlowMetadata(isUserEligibleForUnifiedPurchaseFlow, result + expiresInSeconds) -- inferred equivalent call

		return Promise.resolve(isUserEligibleForUnifiedPurchaseFlow)
	end):catch(function(_)
		return Promise.resolve(false)
	end)
end

return getIsUserEligibleForUnifiedPurchaseFlow