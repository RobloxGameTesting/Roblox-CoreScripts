local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = Http.Url

local result = UrlBuilder.new({
	base = Url.BADGES_URL,
	path = "v1/user/badges/",
})()

local function buildBadgeRemoveUrl(assetId: string)
	return UrlBuilder.new({
		base = Url.BADGES_URL,
		path = "v1/user/badges/{assetId}",
	})({ assetId = assetId })
end

return {
	buildBadgeRemoveUrl = buildBadgeRemoveUrl,
	BADGE_REMOVE_URL = result,
}