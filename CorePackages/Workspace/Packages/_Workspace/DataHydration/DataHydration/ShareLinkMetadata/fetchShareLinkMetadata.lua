local HttpService = game:GetService("HttpService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local ShareLinkMetadataStoreTypes = require(script.Parent.ShareLinkMetadataStoreTypes)

local function normalizeId(id): string? -- 2 equivalent calls inferred from this helper
	if id == nil then
		return nil
	end
	return tostring(id)
end

local function fetchShareLinkMetadata(linkId: string, linkType: string, options)
	local options2 = options or {}
	local fetched = HttpClient.fetch({
		network = options2.network,
		method = "POST",
		url = (options2.baseUrl or UrlBase.APIS) .. "/sharelinks/v1/get-metadata",
		body = {
			linkId = linkId,
			linkType = linkType,
		},
		analyticsKey = "share-link-metadata.get",
		decode = function(p)
			if p.data == nil then
				error("Share link metadata response is missing data")
			end
			local decoded = HttpService:JSONDecode(p.data)
			return {
				universeId = normalizeId(decoded.universeId), -- inferred equivalent call
				placeId = normalizeId(decoded.placeId), -- inferred equivalent call
			}
		end,
	})
	return HttpClient.asPromise(fetched)
end

return fetchShareLinkMetadata