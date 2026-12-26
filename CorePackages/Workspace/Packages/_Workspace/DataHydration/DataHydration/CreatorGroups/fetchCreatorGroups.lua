local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local CreatorGroupsStoreTypes = require(script.Parent.CreatorGroupsStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function fetchCreatorGroups(p, options)
	local options2 = options or {}
	local baseUrl = options2.baseUrl or UrlBase.APIS
	local fetched = fetch({
		network = options2.network,
		method = "GET",
		url = ("%s/creator-home-api/v1/groups?surface=%s"):format(baseUrl, p),
		analyticsKey = "creator-home.groups",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

return fetchCreatorGroups