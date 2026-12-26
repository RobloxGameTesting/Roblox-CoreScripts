local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local HttpService = game:GetService("HttpService")

local DataHydration = require(parent.DataHydration)
local Logging = require(parent.AppCommonLib).Logging

local FFlagSduiMarketplaceCatalogSortSupport = require(parent.SharedFlags).FFlagSduiMarketplaceCatalogSortSupport
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXSduiSeeAllPageRequestId = AvatarExperienceFlags.FFlagAXSduiSeeAllPageRequestId
local FFlagAXSduiSeeAllResponsiveColumns = AvatarExperienceFlags.FFlagAXSduiSeeAllResponsiveColumns
local WidgetListInfo = require(AvatarExperienceCatalog.Models.WidgetListInfo)

local function mapCardFootersToItemFooters(cardFooters)
	if not cardFooters then
		return nil
	end
	local result = {}

	for _, cardFooter in cardFooters do
		table.insert(result, { contentType = cardFooter.contentType })
	end
	return result
end

local function mapCardStyle(cardStyle) -- 1 equivalent call inferred from this helper
	if not cardStyle then
		return nil
	end
	return { thumbnailAspectRatio = cardStyle.thumbnailAspectRatio }
end

local function buildTemplate(data, p)
	local title = p.title or data.title
	local description = p.description or data.description

	local previewColumns = if data.previewColumns then { default = data.previewColumns } else nil

	if FFlagAXSduiSeeAllResponsiveColumns then
		local previewColumnsByScreenSize = data.previewColumnsByScreenSize
		if previewColumnsByScreenSize and next(previewColumnsByScreenSize) ~= nil then
			previewColumns = previewColumnsByScreenSize
		else
			previewColumns = nil
		end
	end
	return {
		type = "ItemGroup",
		title = nil,
		localizedTitle = title,
		description = nil,
		localizedDescription = description,
		itemFooters = mapCardFootersToItemFooters(data.cardFooters),
		cardStyle = mapCardStyle(data.cardStyle), -- inferred equivalent call
		previewColumns = previewColumns,
		previewRows = { default = 1 },
	}
end

local function buildFocusedSortWidgetInfo(id: string, key: string, direction, kind: string?)
	if id == nil or id == "" then
		Logging.warn("buildFocusedSortWidgetInfo: missing sortId; bailing")
		return nil
	end
	if key == nil or key == "" then
		Logging.warn("buildFocusedSortWidgetInfo: missing context for sortId=" .. id .. "; bailing")
		return nil
	end
	local marketplaceCatalogSortStore = DataHydration.MarketplaceCatalogSort.getMarketplaceCatalogSortStore(false)

	local marketplaceCatalogSort
	if FFlagSduiMarketplaceCatalogSortSupport then
		marketplaceCatalogSort = marketplaceCatalogSortStore.getNormalizedMarketplaceCatalogSort(id)
	else
		marketplaceCatalogSort = marketplaceCatalogSortStore.getMarketplaceCatalogSort(id)
	end
	local data
	if marketplaceCatalogSort and marketplaceCatalogSort.data then
		data = marketplaceCatalogSort.data(false)
	end
	if not data then
		Logging.warn("buildFocusedSortWidgetInfo: sort not in cache for sortId=" .. id .. " context=" .. key)
		return nil
	end

	local v = {
		id = id,
		type = data.type,

		content = data.content,
		template = buildTemplate(data, direction),
		tagId = data.tagId,
	}

	return {
		widgetInfo = { [key] = v },

		requestId = if FFlagAXSduiSeeAllPageRequestId and kind ~= nil and kind ~= ""
			then kind
			else HttpService:GenerateGUID(true),
	}
end

return buildFocusedSortWidgetInfo