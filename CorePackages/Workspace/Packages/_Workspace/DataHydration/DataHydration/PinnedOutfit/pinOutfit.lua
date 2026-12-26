local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)

local function decodeNothing()
	return nil
end

local function pinOutfit(universeId: string, outfitId: string, options)
	local options2 = options or {}
	local text = string.gsub(options2.baseUrl or Http.Url.AVATAR_URL, "/$", "")
	local fetched = HttpClient.fetch({
		network = options2.network,
		method = "PUT",
		url = `{text}/v4/outfits/pin`,
		body = { universeId = universeId, outfitId = outfitId },
		analyticsKey = "avatar.pinned-outfit.pin",
		decode = decodeNothing,
	})
	return HttpClient.asPromise(fetched)
end

return pinOutfit