local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local ExperienceGuidelinesStoreTypes = require(script.Parent.ExperienceGuidelinesStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local FetchRatingDisplay = {}

function FetchRatingDisplay.fetchBatchRatingDisplay(universeIds, options)
	local options2 = options or {}
	local fetched = fetch({
		network = options2.network,
		method = "POST",
		url = (options2.baseUrl or UrlBase.APIS) .. "/experience-guidelines-service/v2beta1/batch-rating-display",
		body = { universeIds = universeIds },
		analyticsKey = "experience-guidelines.rating-display.batch-get",
		decode = function(p)
			local result = {}

			for _, universeId in universeIds do
				result[tostring(universeId)] = {}
			end
			local displayRating = p.displayRating or {}
			for _, displayRating2 in displayRating do
				local universeId = tostring(tonumber(displayRating2.universeId))
				if result[universeId] ~= nil then
					result[universeId] = { displayRating = displayRating2 }
				end
			end
			return result
		end,
	})
	return asPromise(fetched)
end

return FetchRatingDisplay