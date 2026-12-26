local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)
local MomentsTypes = require(parent.MomentsTypes)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)

local url = Http.Url.APIS_URL .. "deeplinks/v2/get-or-create-static"

local ShareLinkTargetIdType = MomentsTypes.Enums.ShareLinkTargetIdType

local function decodeShareLink(p)
	if p.link and type(p.link) == "string" then
		return p.link
	end

	return nil
end

local function fetchShareLink(data, network)
	local value = { momentId = data.momentId }
	local feedItemId = data.feedItemId
	assert(feedItemId ~= nil and feedItemId ~= "", "feedItemId is required to create a Moments share link")

	value.targetIdType = ShareLinkTargetIdType.FeedItemId
	return HttpClient.fetch({
		method = "POST",
		url = url,
		body = {
			linkType = 6,
			targetId = feedItemId,
			linkPreviewTitle = data.title,
			linkPreviewDescription = data.description or "",
			linkPreviewAssetId = 0,
			customData = HttpService:JSONEncode(value),
		},
		analyticsKey = "moments.get-or-create-static-share-link",
		network = network,
		decode = decodeShareLink,
	})
end

return fetchShareLink