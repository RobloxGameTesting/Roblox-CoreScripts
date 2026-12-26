local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes

local calculateGridLayout = require(GameCollections.calculateGridLayout)
local renderEmphasisTile = require(GameCollections.renderEmphasisTile)
local SponsoredTiles = require(parent.SponsoredTiles)
local renderTwoByOneTile = SponsoredTiles.renderTwoByOneTile
local renderOneByTwoTile = SponsoredTiles.renderOneByTwoTile
local renderBlankTile = require(GameCollections.renderBlankTile)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local GridLayoutTelemetry = require(GameCollections.GridLayoutTelemetry)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger
local ApportioningDiagnosticTelemetry = require(parent.DiscoveryUtils).ApportioningDiagnosticTelemetry

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppEnableNxMRoduxApportioning = SharedFlags.FFlagLuaAppEnableNxMRoduxApportioning
local FFlagLuaAppEnableNxMApportioningExtraLogging = SharedFlags.FFlagLuaAppEnableNxMApportioningExtraLogging

local renderOneByTwoTilesByOneByTwoTile = {
	[GameCollectionItemTypes.GameCollectionItemType.EmphasisTile] = renderEmphasisTile,
	[GameCollectionItemTypes.GameCollectionItemType.TwoByOneTile] = renderTwoByOneTile,
	[GameCollectionItemTypes.GameCollectionItemType.Blank] = renderBlankTile,
}

if FFlagLuaAppEnableNxMRoduxApportioning then
	renderOneByTwoTilesByOneByTwoTile[GameCollectionItemTypes.GameCollectionItemType.OneByTwoTile] = renderOneByTwoTile
end

local spanForItemType = if FFlagLuaAppEnableNxMRoduxApportioning then GameCollectionItemTypes.SpanForItemType else nil

local GameCollectionItemBuilder = {}

function GameCollectionItemBuilder.BuildCollectionEntries(
	list,
	itemsPerRow: number,
	p,
	p2,
	flag: boolean?,
	pageContext: string,
	sortIndex: number?,
	topicId: string?,
	list2
)
	local collectionEntries = {}
	local v, v2

	if FFlagLuaAppEnableNxMRoduxApportioning then
		local componentTypes = {}
		local dict = {}
		for k, item in list do
			if item and item.componentType then
				if renderOneByTwoTilesByOneByTwoTile[item.componentType] then
					componentTypes[k] = item.componentType
				end
				local entry = spanForItemType[item.componentType]
				if entry then
					dict[k] = {
						colSpan = entry.colSpan,
						rowSpan = entry.rowSpan,
						alignmentType = item.alignmentType,
						minRowPadding = tonumber(item.minRowPadding) or 0,
					}
				end
			end
		end
		v = componentTypes
		v2 = dict
	else
		v = p2
		v2 = p
	end

	local v3, totalRows
	local totalCols
	if FFlagLuaAppEnableNxMRoduxApportioning and list2 then
		v3 = list2
		totalRows = #list2
	else
		if FFlagLuaAppEnableNxMApportioningExtraLogging and v2 then
			local spanOverrideCount = 0
			local spanOverrideOutOfRangeCount = 0
			local spanOverrideMaxKey = 0
			for i, _ in v2 do
				spanOverrideCount += 1
				if i > spanOverrideMaxKey then
					spanOverrideMaxKey = i
				end
				if i > #list then
					spanOverrideOutOfRangeCount += 1
				end
			end
			if spanOverrideOutOfRangeCount > 0 then
				ApportioningDiagnosticTelemetry.log("LegacySpanOverridesMismatch", {
					entriesCount = #list,
					itemsPerRow = itemsPerRow,
					spanOverrideCount = spanOverrideCount,
					spanOverrideOutOfRangeCount = spanOverrideOutOfRangeCount,
					spanOverrideMaxKey = spanOverrideMaxKey,
					pageContext = pageContext,
					sortIndex = sortIndex,
					topicId = topicId,
					nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
				})
			end
		end
		local gridLayout = calculateGridLayout(#list, itemsPerRow, v2)
		v3 = gridLayout.layout
		totalRows = gridLayout.totalRows
		totalCols = gridLayout.totalCols
	end
	local entryIndexSet = {}

	local v4
	if FFlagLuaAppEnableNxMApportioningExtraLogging then
		v4 = { realTileCount = 0, blankStaleCount = 0, blankShadowOrEmptyCount = 0 }
	end

	for i = 1, totalRows do
		for j = 1, itemsPerRow do
			local entryIndex = v3[i] and v3[i][j]
			if entryIndex and entryIndex > 0 then
				local v5 = v and v[entryIndex] or nil

				local item = if FFlagLuaAppEnableNxMRoduxApportioning then list[entryIndex] else nil

				if v5 then
					entryIndexSet[entryIndex] = true

					if FFlagLuaAppEnableNxMRoduxApportioning then
						local v6 = #collectionEntries + 1
						GridLayoutTelemetry.logTilePlaced(
							item and item.adId,
							item and item.universeId,
							v5,
							pageContext,
							itemsPerRow,
							totalRows,
							entryIndex,
							v6,
							sortIndex,
							topicId,
							nil
						)
					else
						local item2 = list[entryIndex]

						local v6 = #collectionEntries + 1
						GridLayoutTelemetry.logTilePlaced(
							item2 and item2.adId,
							item2 and item2.universeId,
							v5,
							pageContext,
							itemsPerRow,
							totalRows,
							entryIndex,
							v6,
							sortIndex,
							topicId,
							totalCols
						)
					end
				end

				if FFlagLuaAppEnableNxMRoduxApportioning and not item then
					DiscoveryEventErrorLogger.reportError(
						"GameCollectionItemBuilder_StaleLayoutEntry",
						"layout entryIndex points past end of entries",
						{
							entryIndex = entryIndex,
							entriesCount = #list,
							pageContext = pageContext,
							sortIndex = sortIndex,
							topicId = topicId,
						}
					)
					table.insert(collectionEntries, {
						gameCollectionItemTypeOverride = GameCollectionItemTypes.GameCollectionItemType.Blank,
						customRenderFunction = renderBlankTile,
					})
					if FFlagLuaAppEnableNxMApportioningExtraLogging and v4 then
						v4.blankStaleCount += 1
					end
				else
					table.insert(
						collectionEntries,
						Cryo.Dictionary.join(
							if FFlagLuaAppEnableNxMRoduxApportioning then item else list[entryIndex],
							{
								spanOverride = v2 and v2[entryIndex] or nil,
								gameCollectionItemTypeOverride = v5,
								tileType = v5 or GameCollectionItemTypes.GameCollectionItemType.GameTile,
								showDescription = v5 == GameCollectionItemTypes.GameCollectionItemType.EmphasisTile
									and flag
									or nil,

								customRenderFunction = v5 and renderOneByTwoTilesByOneByTwoTile[v5] or nil,
							}
						)
					)

					if FFlagLuaAppEnableNxMApportioningExtraLogging and v4 then
						v4.realTileCount += 1
					end
				end
			else
				table.insert(collectionEntries, {
					gameCollectionItemTypeOverride = GameCollectionItemTypes.GameCollectionItemType.Blank,
					customRenderFunction = renderBlankTile,
				})
				if FFlagLuaAppEnableNxMApportioningExtraLogging and v4 then
					v4.blankShadowOrEmptyCount += 1
				end
			end
		end
	end

	if FFlagLuaAppEnableNxMApportioningExtraLogging and v4 then
		ApportioningDiagnosticTelemetry.log("DerivedEntriesComposed", {
			realTileCount = v4.realTileCount,
			blankStaleCount = v4.blankStaleCount,
			blankShadowOrEmptyCount = v4.blankShadowOrEmptyCount,
			entriesCount = #list,
			totalRows = totalRows,
			totalCols = totalCols,
			itemsPerRow = itemsPerRow,
			pageContext = pageContext,
			sortIndex = sortIndex,
			topicId = topicId,
			nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
		})
	end

	if v then
		for k, v5 in v do
			if not entryIndexSet[k] then
				local item = list[k]
				GridLayoutTelemetry.logTileSkipped(
					item and item.adId,
					item and item.universeId,
					v5,
					pageContext,
					itemsPerRow,
					totalRows,
					k,
					sortIndex,
					topicId
				)
			end
		end
	end

	return collectionEntries
end

return GameCollectionItemBuilder