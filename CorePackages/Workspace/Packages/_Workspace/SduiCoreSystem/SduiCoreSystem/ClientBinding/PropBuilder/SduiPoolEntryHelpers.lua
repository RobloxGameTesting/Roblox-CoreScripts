local HttpService = game:GetService("HttpService")

local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Signals = require(parent.Signals)

local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiPoolStore = require(SduiCoreSystem.ClientBinding.SduiPoolStore)
local SduiPoolStoreTypes = require(SduiCoreSystem.ClientBinding.SduiPoolStoreTypes)
local SduiListEntryNormalizer = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiListEntryNormalizer)
local SduiListEntryRenderer = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiListEntryRenderer)
local SduiPropUtils = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPropUtils)
local analyticsConstants = require(SduiCoreSystem.Analytics.analyticsConstants)

local FFlagSduiCollectionGridRevealRows = require(parent.SharedFlags).FFlagSduiCollectionGridRevealRows
local FFlagSduiSkipFeedAnalyticsPosition = require(parent.SharedFlags).FFlagSduiSkipFeedAnalyticsPosition
local FFlagSduiPerSectionPoolSizing = require(parent.SharedFlags).FFlagSduiPerSectionPoolSizing

local FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui = require(parent.SharedFlags).FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui
local FFlagSduiSamePoolFeedItemSpacing = require(parent.SharedFlags).FFlagSduiSamePoolFeedItemSpacing

local v = if FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui then {} else nil

local function getOneByTwoTileFlowId(p, p2, value, kind)
	local native_ad_data = value.native_ad_data
	local text = string.format(
		"%s:%s:%s:%s",
		tostring(p),
		tostring(p2),
		tostring(value.universe_id or ""),
		if typeof(native_ad_data) == "string" then native_ad_data else ""
	)
	local v2 = v[text]
	if v2 == nil then
		v2 = HttpService:GenerateGUID(false):lower()
		v[text] = v2
	end
	local native_ad_data2 = if typeof(native_ad_data) == "string" and native_ad_data ~= "" then native_ad_data else nil
	local kind2 = kind and kind.type
	local text2 = kind2 == "universe" and "Game" or kind2 == "ad_link" and "AdLink" or nil
	return v2, native_ad_data2, text2
end

local function getOneByTwoTileFlowIdsFromPools(items)
	local one = {}
	if items == nil then
		return one
	end
	for k, item in items do
		if typeof(item) ~= "table" then
			continue
		end
		for k2, item2 in item.items or {} do
			if typeof(item2) ~= "table" then
				continue
			end
			local kind = item2.kind
			local value = kind and kind.value
			local layout = item2.layout
			if typeof(value) ~= "table" or typeof(layout) ~= "table" then
				continue
			end
			if (layout.col_span or layout.colSpan or 1) == 1 and (layout.row_span or layout.rowSpan or 1) == 2 then
				local one2, adId, contentType = getOneByTwoTileFlowId(k, k2, value, kind)
				table.insert(one, {
					oneByTwoTileFlowId = one2,
					contentType = contentType,
					adId = adId,
					alignmentType = layout.alignment_type or layout.alignmentType,
				})
			end
		end
	end
	return one
end

local fn = if FFlagSduiSkipFeedAnalyticsPosition
	then function(p): boolean
		if typeof(p) ~= "table" then
			return false
		end
		local value = p.kind and p.kind.value
		local Shared = value and value.shared
		local analytics_data = Shared and Shared.analytics_data
		local v = analytics_data and analytics_data[analyticsConstants.DoesNotAdvanceStartRow]
		local kind = v and v.kind
		if kind == nil or kind.type ~= "literal" or kind.value ~= "true" then
			return false
		end
		return true
	end
	else nil

local function resolvePoolDataGetter(kind: string?, p, p2, p3)
	if kind == nil or kind == "" then
		return nil
	end
	local dynamicBindingPropValue = SduiPropUtils.generateDynamicBindingPropValue(
		kind,
		p,
		p2,
		p3
	)
	return function(p)
		return dynamicBindingPropValue(p).data
	end
end

local function buildPoolEntryConfigs(p)
	if typeof(p) ~= "table" then
		return nil
	end
	local entries = p.entries
	if typeof(entries) ~= "table" then
		return nil
	end
	local dict = {}
	local flag = false
	for k, entry in entries do
		if typeof(k) ~= "string" or typeof(entry) ~= "table" then
			continue
		end
		local collection_item_size = entry.collection_item_size
		local collectionItemSize
		if typeof(collection_item_size) == "string" and collection_item_size ~= "" then
			collectionItemSize = collection_item_size
		end
		if collectionItemSize ~= nil then
			dict[k] = { collectionItemSize = collectionItemSize }
			flag = true
		end
	end
	return if flag then dict else nil
end

local function normalizePoolData(items)
	if items == nil or next(items) == nil then
		return nil
	end
	local result = {}
	for k, item in items do
		local items2 = {}
		local dict = {}
		local flag = false
		if typeof(item.items) == "table" then
			for k2, item2 in item.items do
				if typeof(item2) ~= "table" then
					continue
				end
				local kind = item2.kind
				local value = if typeof(kind) == "table" then kind.value else nil
				if typeof(value) == "table" then
					items2[k2] = value
				end
				local layout = item2.layout
				if typeof(layout) ~= "table" then
					continue
				end
				local colSpan = layout.colSpan or layout.col_span
				local rowSpan = layout.rowSpan or layout.row_span
				local alignmentType = layout.alignmentType or layout.alignment_type
				local minRowPadding = tonumber(layout.minRowPadding or layout.min_row_padding)
				local flag2 = colSpan ~= nil and colSpan ~= 1
					or rowSpan ~= nil and rowSpan ~= 1
					or alignmentType ~= nil and alignmentType ~= ""
					or minRowPadding ~= nil and minRowPadding > 0
				if not flag2 then
					continue
				end
				dict[k2] = {
					colSpan = colSpan,
					rowSpan = rowSpan,
					alignmentType = alignmentType,
					minRowPadding = minRowPadding,
				}
				flag = true

				if
					not FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui
					or typeof(value) ~= "table"
					or (colSpan or 1) ~= 1
					or (rowSpan or 1) ~= 2
				then
					continue
				end

				local one, adId, contentType = getOneByTwoTileFlowId(k, k2, value, kind)
				local clone = table.clone(value)
				clone.oneByTwoTileFlowId = one
				if adId ~= nil then
					clone.adId = adId
				end
				if contentType ~= nil then
					clone.contentType = contentType
				end
				items2[k2] = clone
			end
		end

		local collection_item_size = item.collection_item_size

		local collectionItemSize
		if typeof(collection_item_size) == "string" and collection_item_size ~= "" then
			collectionItemSize = collection_item_size
		end

		result[k] = {
			items = items2,
			layouts = if flag then dict else nil,
			collectionItemSize = collectionItemSize,
		}
	end
	return result
end

local function poolSectionFromEntry(data, by_pool_id)
	local identifier = data.identifier
	if typeof(identifier) ~= "string" then
		return nil
	end
	local pool_id
	local max_visible_rows
	local collection_item_size
	local v
	local item = data.item
	if typeof(item) == "table" then
		local v2 = item
		local input_data = v2.input_data
		if input_data and input_data.kind and input_data.kind.value then
			v2 = input_data.kind.value
		end
		pool_id = v2.pool_id
		max_visible_rows = v2.max_visible_rows
		if FFlagSduiPerSectionPoolSizing then
			if typeof(v2.collection_item_size) == "string" and v2.collection_item_size ~= "" then
				collection_item_size = v2.collection_item_size
			else
				collection_item_size = nil
			end
		end
		if FFlagSduiSamePoolFeedItemSpacing then
			v = if v2.continues_previous_section == true then true else nil
		end
	end

	local collectionItemSize
	if FFlagSduiPerSectionPoolSizing and pool_id ~= nil and by_pool_id ~= nil then
		local entry = by_pool_id[pool_id]
		if entry ~= nil then
			collectionItemSize = entry.collectionItemSize
		end
	end

	local numberOfRows
	if max_visible_rows == -1 and pool_id ~= nil then
		numberOfRows = -1
	elseif typeof(max_visible_rows) == "number" and max_visible_rows > 0 then
		numberOfRows = max_visible_rows
	else
		numberOfRows = 1
	end

	local v2 = if FFlagSduiSkipFeedAnalyticsPosition then fn(data.template) else nil

	return {
		sectionId = identifier,
		poolId = pool_id,
		numberOfRows = numberOfRows,
		doesNotAdvanceStartRow = if FFlagSduiSkipFeedAnalyticsPosition then v2 else nil,
		entryCollectionItemSize = if FFlagSduiPerSectionPoolSizing then collection_item_size else nil,
		templateCollectionItemSize = if FFlagSduiPerSectionPoolSizing then collectionItemSize else nil,
		continuesPreviousSection = if FFlagSduiSamePoolFeedItemSpacing then v else nil,
	}
end

local function computePoolSections(items, p)
	local poolSections = {}
	for _, item in items do
		local poolSection = poolSectionFromEntry(item, if FFlagSduiPerSectionPoolSizing then p else nil)
		if poolSection ~= nil then
			table.insert(poolSections, poolSection)
		end
	end
	return poolSections
end

local function sectionsHaveMultiRow(items): boolean
	for _, item in items do
		if item.numberOfRows ~= 1 then
			return true
		end
	end
	return false
end

local function applyPoolEntryConfigs(poolData, items)
	if FFlagSduiPerSectionPoolSizing or items == nil then
		return
	end
	for k, item in items do
		local entry = poolData[k]
		if entry ~= nil and entry.collectionItemSize == nil and item.collectionItemSize ~= nil then
			entry.collectionItemSize = item.collectionItemSize
		end
	end
end

local function ingestPoolSections(sections, items, p, items2)
	local configKey = p.configKey
	if configKey == nil or #sections == 0 then
		return nil
	end
	local sduiPoolStore = SduiPoolStore.getSduiPoolStore(configKey)
	sduiPoolStore.setSections(sections)
	local poolData = if items ~= nil then normalizePoolData(items) else nil
	if poolData ~= nil then
		applyPoolEntryConfigs(poolData, items2)
		sduiPoolStore.setPools(poolData)
	end
	return sduiPoolStore
end

local function createPoolEntryFns(items, p, p2, p3, p4, items2, items3)
	local sduiPoolStore = ingestPoolSections(items, items2, p3, items3)
	local fn
	local entryConfigExtrasFn
	if sduiPoolStore ~= nil then
		local sectionIdSet = {}
		for _, item in items do
			if item.poolId ~= nil then
				sectionIdSet[item.sectionId] = true
			end
		end

		local sectionIdSet2 = {}
		if FFlagSduiSamePoolFeedItemSpacing then
			for _, item in items do
				if item.continuesPreviousSection then
					sectionIdSet2[item.sectionId] = true
				end
			end
		end

		fn = function(p)
			local identifier = p.identifier
			if typeof(identifier) ~= "string" or not sectionIdSet[identifier] then
				return nil
			end
			return { _section = { cells = sduiPoolStore.getSectionCells(identifier) } }
		end

		entryConfigExtrasFn = function(p, _)
			local identifier = p.identifier
			if typeof(identifier) ~= "string" then
				return nil
			end
			return {
				startRowGetter = sduiPoolStore.getSectionStartRow(identifier),
				numberOfRowsGetter = sduiPoolStore.getSectionRowCount(identifier),
				setDisplayedRowCount = if FFlagSduiCollectionGridRevealRows
					then function(p: number?)
						sduiPoolStore.setSectionDisplayedRowCount(identifier, p)
					end
					else nil,

				continuesPreviousSection = if FFlagSduiSamePoolFeedItemSpacing then sectionIdSet2[identifier] else nil,
				_requiresDataBinding = true,
			}
		end
	end

	return {
		inputSlicer = SduiListEntryRenderer.createInputSlicer(p, p2, p3, p4, fn),
		entryConfigExtrasFn = entryConfigExtrasFn,
	}
end

return {
	resolvePoolDataGetter = resolvePoolDataGetter,
	buildPoolEntryConfigs = buildPoolEntryConfigs,
	applyPoolEntryConfigs = applyPoolEntryConfigs,
	normalizePoolData = normalizePoolData,
	getOneByTwoTileFlowIdsFromPools =
		if FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui then getOneByTwoTileFlowIdsFromPools else nil,

	poolSectionFromEntry = poolSectionFromEntry,
	computePoolSections = computePoolSections,
	sectionsHaveMultiRow = sectionsHaveMultiRow,
	ingestPoolSections = ingestPoolSections,
	createPoolEntryFns = createPoolEntryFns,
}