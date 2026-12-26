local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local RecycledFeedTypes = require(parent.AvatarExperienceUIKit.RecycledFeedTypes)

local CatalogViewRecyclerTypes = require(script.Parent.CatalogViewRecyclerTypes)

local rowKind = table.freeze({
	Row = "row",
	ListHeader = "listHeader",
	ListFooter = "listFooter",
})

local function getOrganicRowKey(list, p: number)
	local item = list[1]
	if item and item.id ~= nil then
		return "organicContentRow_" .. tostring(item.type) .. ":" .. item.id
	end
	return "organicContentRow_" .. p
end

local function buildCatalogFeedItems(renderInfos, payload, payload2, p)
	local items = {}
	local uniqueKeySet = {}
	local rowPayloadsByKey = {}

	local function getUniqueKey(recyclerKey: string) -- 3 equivalent calls inferred from this helper
		local uniqueKey = recyclerKey
		local count = 1
		while uniqueKeySet[uniqueKey] do
			count += 1
			uniqueKey = recyclerKey .. "#" .. count
		end
		uniqueKeySet[uniqueKey] = true
		return uniqueKey
	end

	if payload ~= nil then
		table.insert(items, { key = getUniqueKey("listHeader"), kind = rowKind.ListHeader, payload = payload }) -- inferred equivalent call
	end
	for index, renderInfo in renderInfos do
		local uniqueKey = getUniqueKey(renderInfo.recyclerKey or renderInfo.key) -- inferred equivalent call
		local rowPayload = if p then p.rowPayloadsByKey[uniqueKey] else nil

		local payload3
		if rowPayload and rowPayload.renderInfo == renderInfo and rowPayload.index == index then
			payload3 = rowPayload
		else
			payload3 = table.freeze({ renderInfo = renderInfo, index = index })
		end
		rowPayloadsByKey[uniqueKey] = payload3
		table.insert(items, { key = uniqueKey, kind = rowKind.Row, payload = payload3 })
	end

	if payload2 ~= nil then
		table.insert(items, { key = getUniqueKey("listFooter"), kind = rowKind.ListFooter, payload = payload2 }) -- inferred equivalent call
	end

	return {
		items = items,
		rowPayloadsByKey = rowPayloadsByKey,
	}
end

return {
	RowKind = rowKind,
	LIST_HEADER_KEY = "listHeader",
	LIST_FOOTER_KEY = "listFooter",
	getOrganicRowKey = getOrganicRowKey,
	buildCatalogFeedItems = buildCatalogFeedItems,
}