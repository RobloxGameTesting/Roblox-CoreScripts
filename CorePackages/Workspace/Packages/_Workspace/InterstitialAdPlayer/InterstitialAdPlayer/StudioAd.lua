local parent = script.Parent

local types = require(parent.types)

local function createStudioAd(skipAfterSeconds: number)
	return {
		video = "StudioPrerollAdPlaceholder",
		creativeAssetId = "StudioPrerollAd",
		skipAfterSeconds = skipAfterSeconds,
		advertiserName = "Roblox Studio",
		trackingData = {
			encryptedAdTrackingData = "StudioPrerollAd",
			encryptionMetadata = "StudioPrerollAd",
		},
	}
end

return { createStudioAd = createStudioAd }