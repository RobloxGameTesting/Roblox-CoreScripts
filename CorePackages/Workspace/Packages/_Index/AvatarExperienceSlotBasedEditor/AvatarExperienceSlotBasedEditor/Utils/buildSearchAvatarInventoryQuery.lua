local HttpService = game:GetService("HttpService")

local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")

local InventorySearchConstants = require(AvatarExperienceSlotBasedEditor.InventorySearchConstants)
local Types = require(AvatarExperienceSlotBasedEditor.Types)
local InventorySearchSortOption = require(AvatarExperienceSlotBasedEditor.Enums.InventorySearchSortOption)

local function isSortOption(sortOption: string): boolean -- 1 equivalent call inferred from this helper
	for _, v in InventorySearchSortOption do
		if v == sortOption then
			return true
		end
	end
	return false
end

local function isPositiveInteger(pageLimit): boolean -- 1 equivalent call inferred from this helper
	return type(pageLimit) == "number" and pageLimit >= 1 and pageLimit % 1 == 0
end

local function buildSearchAvatarInventoryQuery(data)
	if type(data.query) ~= "string" then
		return nil
	end
	local query = string.match(data.query, "^%s*(.-)%s*$")
	if query == "" then
		return nil
	end

	if not utf8.len(query) then
		return nil
	end

	local sortOption = data.sortOption or InventorySearchSortOption.Relevance
	if not isSortOption(sortOption) then -- inferred equivalent call
		return nil
	end

	local types = {
		query = query,
		sortOption = sortOption,
	}

	local itemCategories = data.itemCategories
	if itemCategories ~= nil then
		if #itemCategories == 0 then
			return nil
		end
		for i, itemCategory in itemCategories do
			local searchableSubtype = InventorySearchConstants.SearchableSubtypesByItemType[itemCategory.itemType]
			if not searchableSubtype or not searchableSubtype[itemCategory.itemSubType] then
				return nil
			end
			local v = i - 1
			types[`itemCategories[{v}].itemType`] = itemCategory.itemType
			types[`itemCategories[{v}].itemSubType`] = itemCategory.itemSubType
		end
	end

	if data.pageLimit ~= nil then
		if not isPositiveInteger(data.pageLimit) or data.pageLimit > InventorySearchConstants.MaxPageLimit then -- inferred equivalent call
			return nil
		end
		types.pageLimit = data.pageLimit
	end

	if data.pageToken ~= nil and data.pageToken ~= "" then
		types.pageToken = data.pageToken
	end

	local urlEncodes = {}
	for k, kind in types do
		urlEncodes[k] = HttpService:UrlEncode(tostring(kind))
	end
	return urlEncodes
end

return buildSearchAvatarInventoryQuery