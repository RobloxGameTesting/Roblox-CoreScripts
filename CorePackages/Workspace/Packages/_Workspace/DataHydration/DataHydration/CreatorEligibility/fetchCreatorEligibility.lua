local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local CreatorEligibilityStoreTypes = require(script.Parent.CreatorEligibilityStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local FetchCreatorEligibility = {}

function FetchCreatorEligibility.fetchEligibility(p: number, options)
	local options2 = options or {}
	local baseUrl = options2.baseUrl or UrlBase.APIS
	local fetched = fetch({
		network = options2.network,
		method = "GET",
		url = ("%s/core-content/v1/creator-eligibility/%d"):format(baseUrl, p),
		analyticsKey = "creator-eligibility.get",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

function FetchCreatorEligibility.isFlagPresent(p, p2): boolean
	return table.find(p.creatorEligibility, p2) ~= nil
end

return FetchCreatorEligibility