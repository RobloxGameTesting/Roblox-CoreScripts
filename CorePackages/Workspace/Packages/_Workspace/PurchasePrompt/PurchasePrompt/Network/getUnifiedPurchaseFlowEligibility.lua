local AppStorageService = game:GetService("AppStorageService")
local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local Promise = require(PurchasePrompt.Promise)
local types = require(PurchasePrompt.types)

local ProductTypeEnum = types.ProductTypeEnum

local FFlagShipUnifiedPurchaseInExperience = require(parent.SharedFlags).FFlagShipUnifiedPurchaseInExperience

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

local function getUnifiedPurchaseFlowEligibility(player, p)
	if p == ProductTypeEnum.DeveloperSubscription then
		return Promise.resolve(true)
	end

	if p == ProductTypeEnum.VIPServer then
		return Promise.resolve(true)
	end

	if FFlagShipUnifiedPurchaseInExperience then
		return Promise.resolve(true)
	end

	local result = os.time(os.date("!*t"))
	local unifiedPurchaseFlowExpirationTimeSecondsUTC = getUnifiedPurchaseFlowExpirationTimeSecondsUTCFromStorage() -- inferred equivalent call
	if unifiedPurchaseFlowExpirationTimeSecondsUTC ~= -1 and result < unifiedPurchaseFlowExpirationTimeSecondsUTC then
		local unifiedPurchaseFlowIsUserEligible = getUnifiedPurchaseFlowIsUserEligibleFromStorage() -- inferred equivalent call
		return Promise.resolve(unifiedPurchaseFlowIsUserEligible)
	end

	return player.getUnifiedPurchaseFlowUserEligibility()
		:andThen(function(p)
			if not p then
				return Promise.reject(false)
			end

			local unifiedPurchaseFlowMetadata = p.unifiedPurchaseFlowMetadata
			local isUserEligibleForUnifiedPurchaseFlow = unifiedPurchaseFlowMetadata.isUserEligibleForUnifiedPurchaseFlow
			local expiresInSeconds = unifiedPurchaseFlowMetadata.expiresInSeconds or 0

			persistUnifiedPurchaseFlowMetadata(isUserEligibleForUnifiedPurchaseFlow, result + expiresInSeconds) -- inferred equivalent call

			return Promise.resolve(isUserEligibleForUnifiedPurchaseFlow)
		end, function(_)
			return Promise.resolve(false)
		end)
		:catch(function(_)
			return Promise.resolve(false)
		end)
end

return getUnifiedPurchaseFlowEligibility