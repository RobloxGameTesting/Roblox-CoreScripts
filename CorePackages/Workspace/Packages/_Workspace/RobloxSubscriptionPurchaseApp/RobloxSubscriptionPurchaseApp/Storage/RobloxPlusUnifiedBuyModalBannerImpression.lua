local AppStorageService = game:GetService("AppStorageService")

local RobloxPlusUnifiedBuyModalBannerImpression = {}

function RobloxPlusUnifiedBuyModalBannerImpression.canUseAppStorage()
	return game:GetEngineFeature("RobloxPlusImpressionStorageKey")
end

function RobloxPlusUnifiedBuyModalBannerImpression.getImpressionCount(): number
	if not RobloxPlusUnifiedBuyModalBannerImpression.canUseAppStorage() then
		return math.huge
	end
	local success, result = pcall(function()
		return AppStorageService:GetItem("RobloxPlusUpsellBannerUnifiedBuyModalImpressionCount")
	end)
	if success and typeof(result) == "string" and result ~= "" then
		return tonumber(result) or 0
	end
	return 0
end

function RobloxPlusUnifiedBuyModalBannerImpression.incrementImpressionCount()
	if not RobloxPlusUnifiedBuyModalBannerImpression.canUseAppStorage() then
		return
	end
	pcall(function()
		local impressionCount = RobloxPlusUnifiedBuyModalBannerImpression.getImpressionCount()
		AppStorageService:SetItem("RobloxPlusUpsellBannerUnifiedBuyModalImpressionCount", tostring(impressionCount + 1))
		AppStorageService:Flush()
	end)
end

return RobloxPlusUnifiedBuyModalBannerImpression