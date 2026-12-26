local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local Url = Http.Url

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "game-passes/v1/universes/{universeId}/game-passes",
	query = "pageSize=50&passView=Full",
})

local urlBuilder2 = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "game-passes/v1/game-passes/{gamePassId}",
})

local function buildRevokeOwnershipUrl(gamePassId: string)
	return urlBuilder2({ gamePassId = gamePassId }) .. ":revokeOwnership"
end

return {
	buildGamePassesUrl = urlBuilder,
	buildRevokeOwnershipUrl = buildRevokeOwnershipUrl,
	REVOKE_OWNERSHIP_ENDPOINT = "game-passes/v1/game-passes/...:revokeOwnership",
}