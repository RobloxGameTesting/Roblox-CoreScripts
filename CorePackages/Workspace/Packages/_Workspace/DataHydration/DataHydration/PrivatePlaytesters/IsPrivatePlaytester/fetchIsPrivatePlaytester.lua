local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local IsPrivatePlaytesterStoreTypes = require(script.Parent.IsPrivatePlaytesterStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function isPrivatePlaytesterUrl(baseUrl: string, p: number): string -- 1 equivalent call inferred from this helper
	return ("%s/universes/v1/universes/%d/is-private-playtester"):format(baseUrl, p)
end

local function fetchIsPrivatePlaytester(p: number, options)
	local options2 = options or {}
	local baseUrl = options2.baseUrl or UrlBase.APIS

	local fetched = fetch({
		network = options2.network,
		method = "GET",
		url = isPrivatePlaytesterUrl(baseUrl, p), -- inferred equivalent call
		analyticsKey = "universe-private-playtester.get",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

return fetchIsPrivatePlaytester