local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local ExperienceGuidelinesStoreTypes = require(script.Parent.ExperienceGuidelinesStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local FetchExperienceGuidelines = {}

function FetchExperienceGuidelines.fetchDetailedGuidelines(universeId: number, options)
	local options2 = options or {}
	local baseUrl = options2.baseUrl or UrlBase.APIS
	local fetched = fetch({
		network = options2.network,
		method = "POST",
		url = baseUrl .. "/experience-guidelines-service/v1beta1/detailed-guidelines",
		body = { universeId = universeId },
		analyticsKey = "experience-guidelines.get",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

return FetchExperienceGuidelines