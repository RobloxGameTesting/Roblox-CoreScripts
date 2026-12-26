local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local DiscoveryUtils = require(parent.DiscoveryUtils)
local SharedFlags = require(parent.SharedFlags)

local ApportioningDiagnosticTelemetry = DiscoveryUtils.ApportioningDiagnosticTelemetry
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes
local GameCollectionItemType = GameCollectionItemTypes.GameCollectionItemType
local SpanForItemType = GameCollectionItemTypes.SpanForItemType

local FFlagLuaAppEnableNxMRoduxApportioning = SharedFlags.FFlagLuaAppEnableNxMRoduxApportioning
local FFlagLuaAppEnableNxMApportioningExtraLogging = SharedFlags.FFlagLuaAppEnableNxMApportioningExtraLogging

local dict = { [GameCollectionItemType.TwoByOneTile] = { colSpan = 2, rowSpan = 1 } }

local function defaultGetSpanConfig(data)
	local v = data
	if v then
		if FFlagLuaAppEnableNxMRoduxApportioning then
			v = SpanForItemType[data.componentType]
		else
			v = dict[data.componentType]
		end
	end
	if not v then
		return nil
	end
	return {
		colSpan = v.colSpan,

		rowSpan = if FFlagLuaAppEnableNxMRoduxApportioning then v.rowSpan else 1,
		minRowPadding = tonumber(data.minRowPadding) or 0,
		alignmentType = data.alignmentType,
	}
end

local function processOneGrid(
	list,
	nextStartIndex: number,
	pendingSpanTiles,
	itemsPerRow: number,
	maxRows: number,
	callback,
	flag: boolean?
)
	local totalCells = maxRows * itemsPerRow
	local placedIndices = {}
	local pendingSpanTiles2 = {}

	local nextScanPosition = 0
	local nextAllowedRow = 1

	local list2 = {}

	local function nextFreePosition(nextScanPosition: number)
		repeat
			local index = math.floor(nextScanPosition / itemsPerRow) + 1
			local index2 = nextScanPosition % itemsPerRow + 1
			local flag = not list2[index] or list2[index][index2] ~= -1
			if not flag then
				nextScanPosition += 1
			end
		until flag
		return nextScanPosition
	end

	local function writeLayoutCell(row: number, col: number, value: number)
		if row > maxRows then
			DiscoveryEventErrorLogger.reportError(
				"CalculateSpanAwareGrids_LayoutWritePastMaxRows",
				"writeLayoutCell attempted to write past maxRows",
				{
					row = row,
					col = col,
					maxRows = maxRows,
					itemsPerRow = itemsPerRow,
				}
			)
			return
		end
		if not list2[row] then
			list2[row] = {}
		end
		list2[row][col] = value
	end

	local function tryPlaceSpanTile(originalIndex: number, spanConfig): boolean
		local colSpan = spanConfig.colSpan
		local rowSpan = if FFlagLuaAppEnableNxMRoduxApportioning or flag then spanConfig.rowSpan else nil
		local minRowPadding = spanConfig.minRowPadding
		local alignmentType = spanConfig.alignmentType

		local position
		if FFlagLuaAppEnableNxMRoduxApportioning or flag then
			position = nextFreePosition(nextScanPosition)
		else
			position = nextScanPosition
		end

		local currentRow
		if FFlagLuaAppEnableNxMRoduxApportioning or flag then
			currentRow = math.floor(position / itemsPerRow) + 1
		else
			currentRow = math.ceil((nextScanPosition + 1) / itemsPerRow)
		end
		local currentColumn = position % itemsPerRow + 1

		if currentRow < nextAllowedRow then
			if FFlagLuaAppEnableNxMApportioningExtraLogging then
				ApportioningDiagnosticTelemetry.log("SpanDeferred", {
					reason = "padding_constraint",
					originalIndex = originalIndex,
					colSpan = colSpan,
					rowSpan = rowSpan,
					alignmentType = alignmentType,
					minRowPadding = minRowPadding,
					currentRow = currentRow,
					currentColumn = currentColumn,
					nextAllowedRow = nextAllowedRow,
					nextScanPosition = nextScanPosition,
					itemsPerRow = itemsPerRow,
					maxRows = maxRows,
					nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
				})
			end
			return false
		end

		if not FFlagLuaAppEnableNxMRoduxApportioning and not flag and nextScanPosition + colSpan > totalCells then
			if FFlagLuaAppEnableNxMApportioningExtraLogging then
				ApportioningDiagnosticTelemetry.log("SpanDeferred", {
					reason = "totalcells_exceeded_legacy",
					originalIndex = originalIndex,
					colSpan = colSpan,
					rowSpan = rowSpan,
					alignmentType = alignmentType,
					minRowPadding = minRowPadding,
					nextScanPosition = nextScanPosition,
					totalCells = totalCells,
					itemsPerRow = itemsPerRow,
					maxRows = maxRows,
					nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
				})
			end
			return false
		end

		if alignmentType == "LeftPin" and currentColumn ~= 1 then
			if FFlagLuaAppEnableNxMApportioningExtraLogging then
				ApportioningDiagnosticTelemetry.log("SpanDeferred", {
					reason = "left_pin_misaligned",
					originalIndex = originalIndex,
					colSpan = colSpan,
					rowSpan = rowSpan,
					alignmentType = alignmentType,
					currentRow = currentRow,
					currentColumn = currentColumn,
					nextScanPosition = nextScanPosition,
					itemsPerRow = itemsPerRow,
					maxRows = maxRows,
					nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
				})
			end
			return false
		end

		if alignmentType == "RightPin" and currentColumn + colSpan - 1 ~= itemsPerRow then
			if FFlagLuaAppEnableNxMApportioningExtraLogging then
				ApportioningDiagnosticTelemetry.log("SpanDeferred", {
					reason = "right_pin_misaligned",
					originalIndex = originalIndex,
					colSpan = colSpan,
					rowSpan = rowSpan,
					alignmentType = alignmentType,
					currentRow = currentRow,
					currentColumn = currentColumn,
					nextScanPosition = nextScanPosition,
					itemsPerRow = itemsPerRow,
					maxRows = maxRows,
					nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
				})
			end
			return false
		end

		if currentColumn + colSpan - 1 > itemsPerRow then
			if FFlagLuaAppEnableNxMApportioningExtraLogging then
				ApportioningDiagnosticTelemetry.log("SpanDeferred", {
					reason = "horizontal_wrap",
					originalIndex = originalIndex,
					colSpan = colSpan,
					rowSpan = rowSpan,
					alignmentType = alignmentType,
					currentRow = currentRow,
					currentColumn = currentColumn,
					nextScanPosition = nextScanPosition,
					itemsPerRow = itemsPerRow,
					maxRows = maxRows,
					nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
				})
			end
			return false
		end

		if (FFlagLuaAppEnableNxMRoduxApportioning or flag) and currentRow + rowSpan - 1 > maxRows then
			if FFlagLuaAppEnableNxMApportioningExtraLogging then
				ApportioningDiagnosticTelemetry.log("SpanDeferred", {
					reason = "vertical_overflow",
					originalIndex = originalIndex,
					colSpan = colSpan,
					rowSpan = rowSpan,
					alignmentType = alignmentType,
					currentRow = currentRow,
					currentColumn = currentColumn,
					nextScanPosition = nextScanPosition,
					itemsPerRow = itemsPerRow,
					maxRows = maxRows,
					nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
				})
			end
			return false
		end

		if
			(FFlagLuaAppEnableNxMRoduxApportioning or flag)
			and rowSpan > 1
			and #list - originalIndex < currentColumn - 1
		then
			if FFlagLuaAppEnableNxMApportioningExtraLogging then
				ApportioningDiagnosticTelemetry.log("SpanDeferred", {
					reason = "insufficient_trailing_entries",
					originalIndex = originalIndex,
					colSpan = colSpan,
					rowSpan = rowSpan,
					alignmentType = alignmentType,
					currentRow = currentRow,
					currentColumn = currentColumn,
					allEntriesCount = #list,
					nextScanPosition = nextScanPosition,
					itemsPerRow = itemsPerRow,
					maxRows = maxRows,
					nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
				})
			end
			return false
		end

		if FFlagLuaAppEnableNxMRoduxApportioning or flag then
			for i = 0, rowSpan - 1 do
				for j = 0, colSpan - 1 do
					local collidingRow = currentRow + i
					local collidingCol = currentColumn + j
					if list2[collidingRow] and list2[collidingRow][collidingCol] ~= nil then
						if FFlagLuaAppEnableNxMApportioningExtraLogging then
							ApportioningDiagnosticTelemetry.log("SpanDeferred", {
								reason = "span_cell_collision",
								originalIndex = originalIndex,
								colSpan = colSpan,
								rowSpan = rowSpan,
								alignmentType = alignmentType,
								currentRow = currentRow,
								currentColumn = currentColumn,
								collidingRow = collidingRow,
								collidingCol = collidingCol,
								collidingValue = list2[collidingRow][collidingCol],
								itemsPerRow = itemsPerRow,
								maxRows = maxRows,
								nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
							})
						end
						return false
					end
				end
			end
		end

		if FFlagLuaAppEnableNxMRoduxApportioning or flag then
			for i = 0, rowSpan - 1 do
				for j = 0, colSpan - 1 do
					writeLayoutCell(currentRow + i, currentColumn + j, -1)
				end
			end
			writeLayoutCell(currentRow, currentColumn, originalIndex)
			nextScanPosition = position + colSpan
			nextAllowedRow = currentRow + rowSpan - 1 + minRowPadding
		else
			table.insert(placedIndices, originalIndex)
			nextScanPosition += colSpan
			nextAllowedRow = currentRow + minRowPadding
		end
		return true
	end

	local function tryPlaceDeferredSpanTiles()
		while #pendingSpanTiles2 > 0 do
			local pendingSpanTile = pendingSpanTiles2[1]
			local result = tryPlaceSpanTile(pendingSpanTile.index, pendingSpanTile.spanConfig)
			if not result then
				break
			end
			table.remove(pendingSpanTiles2, 1)
		end
	end

	for _, pendingSpanTile in pendingSpanTiles do
		if #pendingSpanTiles2 > 0 then
			table.insert(pendingSpanTiles2, pendingSpanTile)
		else
			local result = tryPlaceSpanTile(pendingSpanTile.index, pendingSpanTile.spanConfig)
			if not result then
				table.insert(pendingSpanTiles2, pendingSpanTile)
			end
		end
	end

	local nextStartIndex2 = nextStartIndex
	for i = nextStartIndex, #list do
		local item = list[i]
		if not item then
			DiscoveryEventErrorLogger.reportError(
				"CalculateSpanAwareGrids_InvalidEntry",
				"calculateSpanAwareGrids called with an invalid entry",
				{
					allEntriesCount = #list,
					indexInAllEntries = i,
					itemsPerRow = itemsPerRow,
				}
			)
		else
			if nextScanPosition >= totalCells then
				if not FFlagLuaAppEnableNxMApportioningExtraLogging then
					break
				end
				ApportioningDiagnosticTelemetry.log("GridFull", {
					nextScanPosition = nextScanPosition,
					totalCells = totalCells,
					itemsPerRow = itemsPerRow,
					maxRows = maxRows,
					remainingEntries = #list - i + 1,
					deferredCount = #pendingSpanTiles2,
					stoppedAtIndex = i,
					allEntriesCount = #list,
					nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
				})

				break
			end

			local spanConfig = if callback ~= nil then callback(item, i) else defaultGetSpanConfig(item)

			if spanConfig then
				if #pendingSpanTiles2 > 0 then
					table.insert(pendingSpanTiles2, { index = i, spanConfig = spanConfig })
				else
					local result = tryPlaceSpanTile(i, spanConfig)
					if not result then
						table.insert(pendingSpanTiles2, { index = i, spanConfig = spanConfig })
					end
				end
			else
				if FFlagLuaAppEnableNxMRoduxApportioning or flag then
					local freePosition = nextFreePosition(nextScanPosition)
					if freePosition >= totalCells then
						break
					end
					local row = math.floor(freePosition / itemsPerRow) + 1
					local col = freePosition % itemsPerRow + 1
					writeLayoutCell(row, col, i)
					nextScanPosition = freePosition + 1
				else
					table.insert(placedIndices, i)
					nextScanPosition += 1
				end
				tryPlaceDeferredSpanTiles()
			end
		end

		nextStartIndex2 = i + 1
	end

	return {
		placedIndices = placedIndices,
		pendingSpanTiles = pendingSpanTiles2,
		nextStartIndex = nextStartIndex2,
		layout = if FFlagLuaAppEnableNxMRoduxApportioning or flag then list2 else nil,
	}
end

local function calculateSpanAwareGrids(list, list2, itemsPerRow: number, callback, flag: boolean?)
	if not list then
		DiscoveryEventErrorLogger.reportError(
			"CalculateSpanAwareGrids_MissingEntries",
			"calculateSpanAwareGrids called without entries",
			{
				gridConfigsCount = #list2,
				itemsPerRow = itemsPerRow,
			}
		)
		return {}
	end

	if #list == 0 then
		DiscoveryEventErrorLogger.reportError(
			"CalculateSpanAwareGrids_EmptyEntries",
			"calculateSpanAwareGrids called with empty entries",
			{
				allEntriesCount = #list,
				gridConfigsCount = #list2,
				itemsPerRow = itemsPerRow,
			}
		)
		return {}
	end

	if #list2 == 0 then
		return {}
	end

	if not itemsPerRow then
		DiscoveryEventErrorLogger.reportError(
			"CalculateSpanAwareGrids_MissingItemsPerRow",
			"calculateSpanAwareGrids called without itemsPerRow",
			{
				allEntriesCount = #list,
				gridConfigsCount = #list2,
			}
		)
		return {}
	end

	if itemsPerRow <= 0 then
		DiscoveryEventErrorLogger.reportError(
			"CalculateSpanAwareGrids_InvalidItemsPerRow",
			"calculateSpanAwareGrids called with invalid itemsPerRow",
			{
				allEntriesCount = #list,
				gridConfigsCount = #list2,
				itemsPerRow = itemsPerRow,
			}
		)
		return {}
	end

	local result = {}
	local nextStartIndex = 1
	local pendingSpanTiles = {}

	for _, item in list2 do
		local maxRows = item.maxRows
		if not maxRows or maxRows <= 0 then
			maxRows = math.huge
		end

		local result2 = processOneGrid(
			list,
			nextStartIndex,
			pendingSpanTiles,
			itemsPerRow,
			maxRows,
			callback,
			flag
		)
		result[item.sortKey] = {
			entryIndices = if FFlagLuaAppEnableNxMRoduxApportioning or flag then nil else result2.placedIndices,
			layout = if FFlagLuaAppEnableNxMRoduxApportioning or flag then result2.layout else nil,
		}
		nextStartIndex = result2.nextStartIndex
		pendingSpanTiles = result2.pendingSpanTiles
	end

	return result
end

return {
	calculateSpanAwareGrids = calculateSpanAwareGrids,
	processOneGrid = processOneGrid,
}