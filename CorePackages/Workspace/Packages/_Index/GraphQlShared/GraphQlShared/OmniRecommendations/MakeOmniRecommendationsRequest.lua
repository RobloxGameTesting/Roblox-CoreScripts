local parent = script:FindFirstAncestor("GraphQlShared").Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url
local HttpService = game:GetService("HttpService")
local DiscoveryUtils = require(parent.DiscoveryUtils)

local FFlagEnableContextFeaturesForOmniRecommendations = require(parent.SharedFlags).FFlagEnableContextFeaturesForOmniRecommendations
local GetFFlagHomePYMKUseProfileFrameThumbnail = require(parent.SharedFlags).GetFFlagHomePYMKUseProfileFrameThumbnail
local AddSystemInfoToArgs = DiscoveryUtils.AddSystemInfoToArgs
local OmniRecommendationsPageType = DiscoveryUtils.OmniRecommendationsPageType

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "/discovery-api/omni-recommendation",
})

return function(
	callback,
	p,
	sessionId,
	pageToken,
	supportedTreatmentTypes,
	requestIntent,
	topicIds,
	sduiTreatmentTypes,
	contextFeatures,
	includePymkSortProfileFrame
)
	local value = {}
	value.pageType = OmniRecommendationsPageType.fromAppPage(p)

	value.sessionId = sessionId
	value.pageToken = pageToken
	value.supportedTreatmentTypes = supportedTreatmentTypes
	value.requestIntent = requestIntent
	value.topicIds = topicIds
	value.sduiTreatmentTypes = sduiTreatmentTypes

	if FFlagEnableContextFeaturesForOmniRecommendations and contextFeatures then
		value.contextFeatures = contextFeatures
	end

	if GetFFlagHomePYMKUseProfileFrameThumbnail() and includePymkSortProfileFrame then
		value.includePymkSortProfileFrame = includePymkSortProfileFrame
	end

	AddSystemInfoToArgs(value)

	local result = urlBuilder()
	return callback(result, "POST", { postBody = HttpService:JSONEncode(value) })
end