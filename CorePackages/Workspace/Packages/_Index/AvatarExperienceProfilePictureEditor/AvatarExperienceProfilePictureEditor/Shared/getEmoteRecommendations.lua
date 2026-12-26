local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local Http = require(parent.Http)

local Constants = require(script.Parent.Parent.Constants)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local normalize = AvatarExperienceCommon.Utils.normalize

local Url = Http.Url
local normalizeNumber = normalize.normalizeNumber
local normalizeString = normalize.normalizeString

local emoteAnimation = tostring(Enum.AvatarAssetType.EmoteAnimation.Value)

local function buildEmoteRecommendationsUrl(numItems: number): string -- 1 equivalent call inferred from this helper
	local queryString = Url:makeQueryString({
		numItems = numItems,
		details = true,
	})
	return `{Url.CATALOG_URL}v2/recommendations/user-inventory?assetTypeId={emoteAnimation}&{queryString}`
end

local function parseEmoteRecommendationsResponse(p)
	local data = if p then p.data else nil
	if typeof(data) ~= "table" then
		return {}
	end

	local result = {}
	for _, value in data do
		if typeof(value) == "table" and value.id ~= nil then
			local name = value.name
			local str = normalizeString(value.priceStatus)
			table.insert(result, {
				id = tostring(value.id),
				label = if typeof(name) == "string" then name else "",
				priceInRobux = normalizeNumber(value.price),
				lowestPrice = normalizeNumber(value.lowestPrice),
				priceStatus = if str ~= nil and str ~= "" then str else nil,
			})
		end
	end
	return result
end

local function getEmoteRecommendationsUrl(options)
	local options2 = options or {}
	return buildEmoteRecommendationsUrl(options2.numItems or Constants.RecommendedEmoteCount) -- inferred equivalent call
end

return {
	EMOTE_ASSET_TYPE_ID = emoteAnimation,
	buildEmoteRecommendationsUrl = buildEmoteRecommendationsUrl,
	parseEmoteRecommendationsResponse = parseEmoteRecommendationsResponse,
	getEmoteRecommendationsUrl = getEmoteRecommendationsUrl,
}