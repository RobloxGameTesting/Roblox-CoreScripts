local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent

local Signals = require(parent.Signals)
local CollectionViews = require(parent.CollectionViews)

local SduiErrors = require(SduiCoreSystem.SduiErrors)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local SduiParseHelpers = require(SduiCoreSystem.SduiParseHelpers)
local SduiPoolStoreTypes = require(SduiCoreSystem.ClientBinding.SduiPoolStoreTypes)
local SduiPoolStoreLayout = require(SduiCoreSystem.ClientBinding.SduiPoolStoreLayout)

local getMainCollectionLayoutStore = CollectionViews.getMainCollectionLayoutStore
local processOneGrid = CollectionViews.processOneGrid
local makePoolGetSpanConfig = SduiPoolStoreLayout.makePoolGetSpanConfig
local layoutToCells = SduiPoolStoreLayout.layoutToCells
local cellsEqual = SduiPoolStoreLayout.cellsEqual
local EMPTY_CELLS = SduiPoolStoreLayout.EMPTY_CELLS

local FFlagLuaAppEnableNxMRoduxApportioning = require(parent.SharedFlags).FFlagLuaAppEnableNxMRoduxApportioning
local FFlagSduiCollectionGridRevealRows = require(parent.SharedFlags).FFlagSduiCollectionGridRevealRows
local FFlagSduiSkipFeedAnalyticsPosition = require(parent.SharedFlags).FFlagSduiSkipFeedAnalyticsPosition
local FFlagSduiPerSectionPoolSizing = require(parent.SharedFlags).FFlagSduiPerSectionPoolSizing

local FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui = require(parent.SharedFlags).FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui

local pendingSpanTiles = table.freeze({})

local function logSkipped(data, p, p2: string)
	local onSkipped = p and p.onSkipped
	local oneByTwoTileFlowId = data and data.oneByTwoTileFlowId
	if onSkipped and data and typeof(oneByTwoTileFlowId) == "string" then
		local success, result = pcall(function()
			onSkipped({
				oneByTwoTileFlowId = oneByTwoTileFlowId,
				contentType = data.contentType,
				adId = data.adId,
				componentType = "OneByTwoTile",
				isSdui = true,
			})
			return nil
		end)
		if not success then
			SduiLogger.reportError(SduiErrors.SduiErrorType.CodeError, {
				name = "OneByTwoTileSkipped",
				message = SduiParseHelpers.stringifyValue(result),
			}, p2)
		end
	end
end

local function sectionConfigsEqual(a, b)
	if a == b then
		return true
	end
	if a == nil or b == nil then
		return false
	end
	local flag = a.poolId == b.poolId
		and a.numberOfRows == b.numberOfRows
		and (not FFlagSduiSkipFeedAnalyticsPosition or a.doesNotAdvanceStartRow == b.doesNotAdvanceStartRow)
		and (not FFlagSduiPerSectionPoolSizing or a.entryCollectionItemSize == b.entryCollectionItemSize)
	if flag then
		flag = (not FFlagSduiPerSectionPoolSizing or a.templateCollectionItemSize == b.templateCollectionItemSize)
			and a.prevSectionInPoolId == b.prevSectionInPoolId
			and a.prevSectionId == b.prevSectionId
	end
	return flag
end

local function getSectionCollectionItemSize(p, p2, p3) -- 1 equivalent call inferred from this helper
	local collectionItemSize = p2.collectionItemSize

	if typeof(collectionItemSize) == "string" and p.getItemsPerRow[collectionItemSize] ~= nil then
		return collectionItemSize
	end

	local entryCollectionItemSize = p3.entryCollectionItemSize

	if typeof(entryCollectionItemSize) == "string" and p.getItemsPerRow[entryCollectionItemSize] ~= nil then
		return entryCollectionItemSize
	end

	local templateCollectionItemSize = p3.templateCollectionItemSize

	if typeof(templateCollectionItemSize) == "string" and p.getItemsPerRow[templateCollectionItemSize] ~= nil then
		return templateCollectionItemSize
	end

	return "Medium"
end

local function createSduiPoolStore(p: string?)
	local poolSignals = {}
	local sectionConfigSignals = {}

	local v = if FFlagSduiCollectionGridRevealRows then {} else nil

	local dict = {}
	local dict2 = {}

	local v2 = if FFlagSduiCollectionGridRevealRows then {} else nil

	local dict3 = {}
	local dict4 = {}

	local signal, fn = Signals.createSignal(nil)
	local v3

	local function getOrCreatePoolSignal(key: string) -- 2 equivalent calls inferred from this helper
		local poolSignal = poolSignals[key]
		if poolSignal == nil then
			local signal, set = Signals.createSignal(nil)
			poolSignal = { get = signal, set = set }
			poolSignals[key] = poolSignal
		end
		return poolSignal
	end

	local function getOrCreateSectionConfigSignal(key: string) -- 6 equivalent calls inferred from this helper
		local sectionConfigSignal = sectionConfigSignals[key]
		if sectionConfigSignal == nil then
			local signal, set = Signals.createSignal(nil, sectionConfigsEqual)
			sectionConfigSignal = { get = signal, set = set }
			sectionConfigSignals[key] = sectionConfigSignal
		end
		return sectionConfigSignal
	end

	local fn2
	if FFlagSduiCollectionGridRevealRows then
		fn2 = function(key: string)
			local v4 = v[key]
			if v4 == nil then
				local signal, set = Signals.createSignal(nil)
				v4 = { get = signal, set = set }
				v[key] = v4
			end
			return v4
		end
	end

	local function fn3(prevSectionInPoolId: string)
		local entry = dict[prevSectionInPoolId]
		if entry ~= nil then
			return entry
		end
		local computed = Signals.createComputed(function(p2)
			local result = getOrCreateSectionConfigSignal(prevSectionInPoolId).get(p2) -- inferred equivalent call
			if result == nil or result.poolId == nil then
				return nil
			end
			local result2 = getOrCreatePoolSignal(result.poolId).get(p2) -- inferred equivalent call
			if result2 == nil or #result2.items == 0 then
				return nil
			end

			local v = signal(p2) or getMainCollectionLayoutStore(p2)

			local collectionItemSize
			if FFlagSduiPerSectionPoolSizing then
				collectionItemSize = getSectionCollectionItemSize(v, result2, result) -- inferred equivalent call
			elseif
				typeof(result2.collectionItemSize) == "string"
				and v.getItemsPerRow[result2.collectionItemSize] ~= nil
			then
				collectionItemSize = result2.collectionItemSize
			else
				collectionItemSize = "Medium"
			end

			local result3 = v.getItemsPerRow[collectionItemSize](p2)
			if result3 <= 0 then
				return nil
			end

			local nextStartIndex, pendingSpanTiles2 = 1, pendingSpanTiles
			if result.prevSectionInPoolId ~= nil then
				local result4 = fn3(result.prevSectionInPoolId)(p2)
				if result4 == nil then
					return nil
				end
				nextStartIndex = result4.nextStartIndex
				pendingSpanTiles2 = result4.pendingSpanTiles
			end

			local numberOfRows = result.numberOfRows
			if numberOfRows <= 0 then
				numberOfRows = math.huge
			end

			if result2.layouts == nil and #pendingSpanTiles2 == 0 then
				local clamped = math.max(0, #result2.items - nextStartIndex + 1)
				local v4 = if numberOfRows == math.huge then clamped else numberOfRows * result3
				local min = math.min(v4, clamped)
				if min == 0 then
					return {
						cells = EMPTY_CELLS,
						actualRowCount = 0,
						nextStartIndex = nextStartIndex,
						pendingSpanTiles = pendingSpanTiles,
					}
				end
				local actualRowCount = math.ceil(min / result3)
				local cells = {}
				for i = 0, min - 1 do
					local realIndex = nextStartIndex + i
					cells[i + 1] = { item = result2.items[realIndex], realIndex = realIndex }
				end
				for i = min + 1, actualRowCount * result3 do
					cells[i] = {}
				end
				return {
					cells = cells,
					actualRowCount = actualRowCount,
					nextStartIndex = nextStartIndex + min,
					pendingSpanTiles = pendingSpanTiles,
				}
			end

			local poolGetSpanConfig = if result2.layouts ~= nil then makePoolGetSpanConfig(result2.layouts) else nil
			local result4 = processOneGrid(
				result2.items,
				nextStartIndex,
				pendingSpanTiles2,
				result3,
				numberOfRows,
				poolGetSpanConfig,
				not FFlagLuaAppEnableNxMRoduxApportioning
			)

			local cells, actualRowCount = layoutToCells(result4.layout, result3, result2.items, result2.layouts)
			if FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui then
				local onPlaced = v3 and v3.onPlaced
				for i, cell in cells do
					local item = cell.item
					local oneByTwoTileFlowId = item and item.oneByTwoTileFlowId
					if onPlaced and item and typeof(oneByTwoTileFlowId) == "string" then
						local success, result5 = pcall(function()
							onPlaced({
								oneByTwoTileFlowId = oneByTwoTileFlowId,
								contentType = item.contentType,
								adId = item.adId,
								componentType = "OneByTwoTile",
								gridRow = math.ceil(i / result3),
								gridCol = (i - 1) % result3 + 1,
								isSdui = true,
							})
							return nil
						end)
						if not success then
							SduiLogger.reportError(SduiErrors.SduiErrorType.CodeError, {
								name = "OneByTwoTilePlaced",
								message = SduiParseHelpers.stringifyValue(result5),
							}, p)
						end
					end
				end

				local found = false
				for k, sectionConfigSignal in sectionConfigSignals do
					if k ~= prevSectionInPoolId then
						local result5 = sectionConfigSignal.get(false)
						if result5 and result5.prevSectionInPoolId == prevSectionInPoolId then
							found = true
							break
						end
					end
				end
				if not found then
					for _, pendingSpanTile in result4.pendingSpanTiles do
						logSkipped(result2.items[pendingSpanTile.index], v3, p)
					end
					local oneByTwoTileFlowIdSet = {}
					for _, cell in cells do
						local item = cell.item
						local oneByTwoTileFlowId = item and item.oneByTwoTileFlowId
						if typeof(oneByTwoTileFlowId) == "string" then
							oneByTwoTileFlowIdSet[oneByTwoTileFlowId] = true
						end
					end
					for i = result4.nextStartIndex, #result2.items do
						local item = result2.items[i]
						local oneByTwoTileFlowId = item and item.oneByTwoTileFlowId
						if typeof(oneByTwoTileFlowId) == "string" and not oneByTwoTileFlowIdSet[oneByTwoTileFlowId] then
							logSkipped(item, v3, p)
						end
					end
				end
			end
			return {
				cells = cells,
				actualRowCount = actualRowCount,
				nextStartIndex = result4.nextStartIndex,
				pendingSpanTiles = result4.pendingSpanTiles,
			}
		end)
		dict[prevSectionInPoolId] = computed
		return computed
	end

	local function getRowCountComputed(prevSectionInPoolId: string) -- 3 equivalent calls inferred from this helper
		local entry = dict2[prevSectionInPoolId]
		if entry ~= nil then
			return entry
		end
		local computed = Signals.createComputed(function(p)
			local result = getOrCreateSectionConfigSignal(prevSectionInPoolId).get(p) -- inferred equivalent call
			if result == nil then
				return 0
			end
			if result.poolId == nil or result.numberOfRows > 0 then
				return result.numberOfRows
			end
			local result2 = fn3(prevSectionInPoolId)(p)
			return if result2 ~= nil then result2.actualRowCount else 0
		end)
		dict2[prevSectionInPoolId] = computed
		return computed
	end

	local function getDisplayedRowCountComputed(prevSectionId: string) -- 1 equivalent call inferred from this helper
		local entry = v2[prevSectionId]
		if entry ~= nil then
			return entry
		end
		local computed = Signals.createComputed(function(p)
			local result = getRowCountComputed(prevSectionId)(p) -- inferred equivalent call
			local result2 = fn2(prevSectionId).get(p)
			if result2 == nil then
				return result
			end
			return math.min(math.max(math.floor(result2), 0), result)
		end)
		v2[prevSectionId] = computed
		return computed
	end

	local function getSectionStartRow(key: string)
		local entry = dict3[key]
		if entry ~= nil then
			return entry
		end
		local computed = Signals.createComputed(function(p)
			local result = getOrCreateSectionConfigSignal(key).get(p) -- inferred equivalent call
			if result == nil or result.prevSectionId == nil then
				return 1
			end
			local result2 = getSectionStartRow(result.prevSectionId)(p)

			local v
			if FFlagSduiSkipFeedAnalyticsPosition then
				v = getOrCreateSectionConfigSignal(result.prevSectionId).get(p) -- inferred equivalent call
			end

			local v4
			if FFlagSduiSkipFeedAnalyticsPosition and v ~= nil and v.doesNotAdvanceStartRow then
				v4 = 0
			elseif FFlagSduiCollectionGridRevealRows then
				v4 = getDisplayedRowCountComputed(result.prevSectionId)(p) -- inferred equivalent call
			else
				v4 = getRowCountComputed(result.prevSectionId)(p) -- inferred equivalent call
			end
			return result2 + v4
		end)
		dict3[key] = computed
		return computed
	end

	local function getSectionCells(prevSectionInPoolId: string) -- 1 equivalent call inferred from this helper
		local entry = dict4[prevSectionInPoolId]
		if entry ~= nil then
			return entry
		end
		local computed = Signals.createComputed(function(p)
			local result = fn3(prevSectionInPoolId)(p)
			return if result ~= nil then result.cells else EMPTY_CELLS
		end, cellsEqual)
		dict4[prevSectionInPoolId] = computed
		return computed
	end

	local function getSectionInfo(prevSectionInPoolId: string)
		return Signals.createComputed(function(p)
			local result = getOrCreateSectionConfigSignal(prevSectionInPoolId).get(p) -- inferred equivalent call
			if result == nil then
				return nil
			end
			return {
				cells = getSectionCells(prevSectionInPoolId)(p), -- inferred equivalent call
				startRow = getSectionStartRow(prevSectionInPoolId)(p),
				actualRowCount = getRowCountComputed(prevSectionInPoolId)(p), -- inferred equivalent call
			}
		end)
	end

	local function setPools(items)
		for k, item in items do
			getOrCreatePoolSignal(k).set(item) -- inferred equivalent call
		end
	end

	local function setSections(items)
		local sectionIdsByPoolId = {}
		local prevSectionId

		for _, item in items do
			local sectionId = item.sectionId
			local poolId = item.poolId
			local prevSectionInPoolId
			if poolId ~= nil then
				prevSectionInPoolId = sectionIdsByPoolId[poolId]
				sectionIdsByPoolId[poolId] = sectionId
			end
			getOrCreateSectionConfigSignal(sectionId).set({ -- inferred equivalent call
				poolId = poolId,
				numberOfRows = item.numberOfRows,
				doesNotAdvanceStartRow = if FFlagSduiSkipFeedAnalyticsPosition then item.doesNotAdvanceStartRow else nil,

				entryCollectionItemSize = item.entryCollectionItemSize,
				templateCollectionItemSize = item.templateCollectionItemSize,
				prevSectionInPoolId = prevSectionInPoolId,
				prevSectionId = prevSectionId,
			})
			prevSectionId = sectionId
		end
	end

	return {
		getSectionInfo = getSectionInfo,
		getSectionStartRow = getSectionStartRow,
		getSectionRowCount = getRowCountComputed,
		getSectionCells = getSectionCells,
		setSectionDisplayedRowCount = if FFlagSduiCollectionGridRevealRows
			then function(p: string, p2: number?)
				fn2(p).set(p2)
			end
			else nil,

		setPools = setPools,
		setSections = setSections,
		setLayoutStore = function(layoutStore)
			fn(layoutStore)
		end,
		setOneByTwoTileFunnelListener = if FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui
			then function(p)
				v3 = p
			end
			else nil,
	}
end

local object = setmetatable({}, { __mode = "v" })

local function getSduiPoolStore(key: string)
	local entry = object[key]
	if entry ~= nil then
		return entry
	end

	local sduiPoolStore
	if FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui then
		sduiPoolStore = createSduiPoolStore(key)
	else
		sduiPoolStore = createSduiPoolStore()
	end

	object[key] = sduiPoolStore
	return sduiPoolStore
end

return { getSduiPoolStore = getSduiPoolStore }