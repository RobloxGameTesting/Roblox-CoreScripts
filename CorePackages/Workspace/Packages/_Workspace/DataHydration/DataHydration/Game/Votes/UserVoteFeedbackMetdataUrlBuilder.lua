local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local Url = Http.Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local GetFStringEdpPlayerFeedbackServiceRoute = require(parent.SharedFlags).GetFStringEdpPlayerFeedbackServiceRoute

local _ = { ExperienceDiscoveryPage = "experience-discovery-page" }

local result = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "{serviceRoute}/v1/channels/{channel}/assets",
})({
	serviceRoute = GetFStringEdpPlayerFeedbackServiceRoute(),
	channel = "experience-discovery-page",
})

local function buildUserVoteFeedbackMetadataUrl(rootPlaceId: string)
	return UrlBuilder.new({
		base = Url.APIS_URL,
		path = "{serviceRoute}/v1/channels/{channel}/assets/{rootPlaceId}",
	})({
		serviceRoute = GetFStringEdpPlayerFeedbackServiceRoute(),
		channel = "experience-discovery-page",
		rootPlaceId = rootPlaceId,
	})
end

return {
	USER_VOTE_FEEDBACK_METADATA_URL = result,
	buildUserVoteFeedbackMetadataUrl = buildUserVoteFeedbackMetadataUrl,
}