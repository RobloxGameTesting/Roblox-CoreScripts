local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local Url = Http.Url

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "virtual-events/v1/virtual-events/rsvps",
})

local function buildRsvpUpdateUrl(id: string)
	return UrlBuilder.new({
		base = Url.APIS_URL,
		path = "virtual-events/v1/virtual-events/{id}/rsvps",
	})({ id = id })
end

return {
	buildRsvpUpdateUrl = buildRsvpUpdateUrl,
	RSVP_UPDATE_URL = urlBuilder,
}