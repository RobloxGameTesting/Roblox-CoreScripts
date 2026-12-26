local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local PlaceMediaStoreTypes = require(script.Parent.PlaceMediaStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function mediaUrl(baseUrl: string, p: number): string -- 1 equivalent call inferred from this helper
	return ("%s/v1/places/%d/media"):format(baseUrl, p)
end

local FetchPlaceMedia = {}

function FetchPlaceMedia.fetchMedia(p: number, options)
	local options2 = options or {}
	local baseUrl = options2.baseUrl or UrlBase.new("develop")
	local fetched = fetch({
		network = options2.network,
		method = "GET",
		url = mediaUrl(baseUrl, p), -- inferred equivalent call
		analyticsKey = "place-media.get",
		legacy = true,
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

return FetchPlaceMedia