local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)

local FeedTypes = require(Moments.Components.Feed.FeedTypes)

local function getContentType(data): string -- 1 equivalent call inferred from this helper
	if data.postAsset ~= nil and data.postAsset.isAvatar == true or data.metadata.isMomentScene then
		return "Avatar"
	elseif data.entityType == "edpVideo" then
		return "GamePreviewVideo"
	elseif data.metadata.partnerUploadType == "influencer" then
		return "DynamicUpload"
	elseif data.metadata.captureType == Enum.CaptureType.Screenshot then
		return "Static"
	end
	return "Dynamic"
end

local function makeRecommendationAttribution(p, data, contentType)
	if p == nil then
		return nil
	end

	local feedItemId = p.feedItemId
	if feedItemId == nil or feedItemId == "" then
		return nil
	end
	return {
		itemId = feedItemId,
		tracingId = p.tracingId,
		contentType = contentType or (if data ~= nil then getContentType(data) else nil), -- inferred equivalent call
	}
end

return makeRecommendationAttribution