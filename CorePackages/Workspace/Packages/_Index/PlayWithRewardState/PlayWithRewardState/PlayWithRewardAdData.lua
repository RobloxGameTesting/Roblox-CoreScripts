local PlayWithRewardState = script:FindFirstAncestor("PlayWithRewardState")
local PlayWithRewardExperimentData = require(PlayWithRewardState.PlayWithRewardExperimentData)

local PlayWithRewardAdData = {}

function PlayWithRewardAdData.new(adAvailabilityResult, productId, productName, productImageAssetId, p)
	local v = {}

	v.adAvailabilityResult = adAvailabilityResult
	v.productId = productId
	v.productName = productName
	v.productImageAssetId = productImageAssetId
	v.experimentVariantData = PlayWithRewardExperimentData.fromJsonData(p)

	return v
end

return PlayWithRewardAdData