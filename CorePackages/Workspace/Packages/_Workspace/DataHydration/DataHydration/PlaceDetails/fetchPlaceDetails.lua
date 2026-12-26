local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Url = require(parent.Http).Url

local PlaceDetailsStoreTypes = require(script.Parent.PlaceDetailsStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function placeDetailsUrl(baseUrl: string, list): string -- 1 equivalent call inferred from this helper
	return ("%sv1/games/multiget-place-details?placeIds=%s"):format(baseUrl, table.concat(list, "&placeIds="))
end

local function fetchPlaceDetails(list, options)
	local options2 = options or {}
	local fetched = fetch({
		network = options2.network,
		method = "GET",
		url = placeDetailsUrl(options2.baseUrl or Url.GAME_URL, list), -- inferred equivalent call
		analyticsKey = "place-details.multiget",
		legacy = true,
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

return fetchPlaceDetails