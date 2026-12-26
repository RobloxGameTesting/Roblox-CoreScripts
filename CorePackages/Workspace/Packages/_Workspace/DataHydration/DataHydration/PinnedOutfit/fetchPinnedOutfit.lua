local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)

local PinnedOutfitStoreTypes = require(script.Parent.PinnedOutfitStoreTypes)

local function parsePinnedOutfitResponse(p)
	if typeof(p) ~= "table" then
		error("PinnedOutfit: the pinned outfit response isn't an object")
	end
	local pinned_outfit = p.pinned_outfit
	if pinned_outfit == nil then
		return { outfitId = nil }
	end
	local outfitModel = if typeof(pinned_outfit) == "table" then pinned_outfit.outfitModel else nil
	local id = if typeof(outfitModel) == "table" then outfitModel.id else nil
	if id == nil or id == "" then
		error("PinnedOutfit: the pinned outfit response has no outfit id")
	end
	return { outfitId = tostring(id) }
end

local function fetchPinnedOutfit(p: string, options)
	local options2 = options or {}
	local text = string.gsub(options2.baseUrl or Http.Url.AVATAR_URL, "/$", "")
	local fetched = HttpClient.fetch({
		network = options2.network,
		method = "GET",
		url = `{text}/v4/outfits/pinned-outfit?universeId={p}`,
		analyticsKey = "avatar.pinned-outfit.get",
		decode = parsePinnedOutfitResponse,
	})
	return HttpClient.asPromise(fetched)
end

return fetchPinnedOutfit