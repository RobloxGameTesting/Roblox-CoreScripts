local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local DataHydration = require(parent.DataHydration)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore

local WidgetListInfo = require(AvatarExperienceCatalog.Models.WidgetListInfo)

local function asLegacyContent(content)
	if typeof(content) ~= "table" then
		return {}
	end
	local result = {}
	for _, item in content do
		if typeof(item) == "table" then
			table.insert(result, item)
		end
	end
	return result
end

local function buildOrderedWidgetsFromCatalogPage(p: string, p2: string?)
	local orderedWidgetsFromCatalogPage = {}

	local inputData = getSduiApiStore().getInputData(p, p2)
	if typeof(inputData) ~= "table" then
		return orderedWidgetsFromCatalogPage
	end

	local entry_order = inputData.entry_order
	local entry_map = inputData.entry_map
	if typeof(entry_order) ~= "table" or typeof(entry_map) ~= "table" then
		return orderedWidgetsFromCatalogPage
	end

	local marketplaceCatalogSortStore = DataHydration.MarketplaceCatalogSort.getMarketplaceCatalogSortStore(false)

	for _, value in entry_order do
		if typeof(value) ~= "string" or value == "" then
			continue
		end

		local entry = entry_map[value]
		if typeof(entry) ~= "table" then
			continue
		end

		local value2

		if
			typeof(entry.input_data) == "table"
			and typeof(entry.input_data.kind) == "table"
			and typeof(entry.input_data.kind.value) == "table"
		then
			value2 = entry.input_data.kind.value
		end

		local id
		if typeof(value2) == "table" and typeof(value2.id) == "string" then
			id = value2.id
		end

		if id == nil or id == "" then
			continue
		end

		local marketplaceCatalogSort = marketplaceCatalogSortStore.getMarketplaceCatalogSort(id)
		local data
		if marketplaceCatalogSort and marketplaceCatalogSort.data then
			data = marketplaceCatalogSort.data(false)
		end

		if data then
			table.insert(orderedWidgetsFromCatalogPage, {
				id = id,
				type = data.type,
				tagId = data.tagId,
				content = asLegacyContent(data.content),
			})
		else
			table.insert(orderedWidgetsFromCatalogPage, {
				id = id,
				type = nil,
				tagId = nil,
				content = {},
			})
		end
	end

	return orderedWidgetsFromCatalogPage
end

return buildOrderedWidgetsFromCatalogPage