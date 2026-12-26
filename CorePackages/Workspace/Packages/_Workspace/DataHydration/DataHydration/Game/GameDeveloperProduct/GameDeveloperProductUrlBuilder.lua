local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local Url = Http.Url

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "game-transactions/v1/receipts",
	query = "playerId={playerId}&placeId={placeId}&status=pending&locationType=ExperienceDetailPage",
})

return { buildStatusesUrl = urlBuilder }