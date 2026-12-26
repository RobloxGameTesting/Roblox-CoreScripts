local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")

local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)

local AvatarInventoryStoreTypes = require(script.Parent.AvatarInventoryStoreTypes)

local InventoryOutfitTypeToInventoryTypeId = AvatarExperienceModel.Constants.InventoryOutfitTypeToInventoryTypeId

local function parseAvatarInventoryResponse(p)
	local avatarInventoryItems
	if typeof(p) == "table" and typeof(p.avatarInventoryItems) == "table" then
		avatarInventoryItems = p.avatarInventoryItems
	else
		avatarInventoryItems = {}
	end
	local nextPageToken = if typeof(p) == "table" then p.nextPageToken else nil
	return {
		items = avatarInventoryItems,
		nextPageToken = if typeof(nextPageToken) == "string" and nextPageToken ~= "" then nextPageToken else nil,
	}
end

local function buildQueryString(options, p: string?)
	local dict = {
		pageLimit = options.pageLimit or 25,
		sortOption = options.sortOption or "recentAdded",

		pageToken = if p then HttpService:UrlEncode(p) else nil,
	}
	local count = 0
	local function addCategory(p: string, p2: number) -- 2 equivalent calls inferred from this helper
		dict[`itemCategories[{count}].itemType`] = p
		dict[`itemCategories[{count}].itemSubType`] = p2
		count += 1
	end
	local assetTypeIds = options.assetTypeIds or {}
	for _, assetTypeId in assetTypeIds do
		addCategory("asset", assetTypeId) -- inferred equivalent call
	end

	local outfitInventoryTypes = options.outfitInventoryTypes or {}

	for _, outfitInventoryType in outfitInventoryTypes do
		local entry = InventoryOutfitTypeToInventoryTypeId[outfitInventoryType]
		if entry == nil then
			error(`AvatarInventory: unknown outfit inventory type {outfitInventoryType}`)
		end
		addCategory("outfit", entry) -- inferred equivalent call
	end

	return Http.Url:makeQueryString(dict)
end

local function fetchAvatarInventoryPage(options, p: string?, options2)
	local options3 = options2 or {}
	local text = string.gsub(options3.baseUrl or Http.Url.AVATAR_URL, "/$", "")
	local fetched = HttpClient.fetch({
		network = options3.network,
		method = "GET",
		url = `{text}/v1/avatar-inventory?{buildQueryString(options, p)}`,
		analyticsKey = "avatar.avatar-inventory.get",
		decode = parseAvatarInventoryResponse,
	})
	return HttpClient.asPromise(fetched)
end

return fetchAvatarInventoryPage