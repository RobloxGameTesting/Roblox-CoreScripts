local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local DiscoveryTypes = require(parent.DiscoveryTypes)
local reportWarning = require(parent.DiscoveryAnalytics).Points.reportWarning

local LoggingProtocol = require(parent.LoggingProtocol)

local function removeFromAvailableCells(list, x: number, y: number)
	for i = 1, #list do
		local item = list[i]
		if item.X == x and item.Y == y then
			table.remove(list, i)
			return
		end
	end
end

local function markOccupiedCell(dict, x: number, y: number, p: number, p2: number, p3: number, list) -- 3 equivalent calls inferred from this helper
	dict[y] = dict[y] or {}
	dict[y][x] = p

	p2 = math.max(p2, y)
	p3 = math.max(p3, x)

	if list then
		removeFromAvailableCells(list, x, y)
	end

	return p2, p3
end

local function isCellOccupied(dict, key: number, key2: number): boolean -- 1 equivalent call inferred from this helper
	if dict[key2] then
		return dict[key2][key] ~= nil
	end
	return false
end

local function canInsertItem(layout, value: number, p: number, colSpan: number, rowSpan: number, p2: number): boolean
	if p2 < value + colSpan - 1 then
		return false
	end

	for i = 0, rowSpan - 1 do
		for j = 0, colSpan - 1 do
			if isCellOccupied(layout, value + j, p + i) then -- inferred equivalent call
				return false
			end
		end
	end

	return true
end

local function markItemCells(
	layout,
	x: number,
	y: number,
	p: number,
	colSpan: number,
	rowSpan: number,
	totalRows: number,
	totalCols: number,
	availableCells
)
	totalRows, totalCols = markOccupiedCell(layout, x, y, p, totalRows, totalCols, availableCells) -- inferred equivalent call

	for i = 0, rowSpan - 1 do
		for j = 0, colSpan - 1 do
			if j ~= 0 or i ~= 0 then
				totalRows, totalCols = markOccupiedCell(layout, x + j, y + i, -1, totalRows, totalCols, availableCells) -- inferred equivalent call
			end
		end
	end

	return totalRows, totalCols
end

local function findPinnedInsertionPointAndMarkOccupiedItem(
	layout,
	p: number,
	colSpan: number,
	rowSpan: number,
	p2: number,
	totalRows: number,
	totalCols: number,
	state,
	p3: number,
	value: number,
	p4: number
)
	local lastRow = value or 1

	if colSpan > p2 then
		reportWarning(
			LoggingProtocol.default,
			"InvalidGrid",
			`Item {p} has colSpan {colSpan} greater than itemsPerRow {p2}`
		)
		return totalRows, totalCols, nil
	end

	if p3 < 1 or p2 < p3 + colSpan - 1 then
		reportWarning(
			LoggingProtocol.default,
			"InvalidGrid",
			`Item {p} cannot be pinned at column {p3} with colSpan {colSpan} in grid with {p2} columns`
		)
		return totalRows, totalCols, nil
	end

	while lastRow <= p4 do
		if lastRow > state.lastRow then
			local lastRow2 = state.lastRow
			state.lastRow = lastRow

			for i = lastRow2 * p2 + 1, lastRow * p2 do
				table.insert(
					state.availableCells,
					Vector2.new((i - 1) % p2 + 1, math.floor((i - 1) / p2) + 1)
				)
			end
		end

		if canInsertItem(layout, p3, lastRow, colSpan, rowSpan, p2) then
			totalRows, totalCols = markItemCells(
				layout,
				p3,
				lastRow,
				p,
				colSpan,
				rowSpan,
				totalRows,
				totalCols,
				state.availableCells
			)
			return totalRows, totalCols, lastRow
		end

		lastRow += 1
	end

	reportWarning(
		LoggingProtocol.default,
		"InvalidGrid",
		`Item {p} at column {p3} with colSpan {colSpan} could not be placed within allowed rows`
	)
	return totalRows, totalCols, nil
end

local function findInsertionPointAndMarkOccupiedItem(
	layout,
	p: number,
	colSpan: number,
	rowSpan: number,
	p2: number,
	totalRows: number,
	totalCols: number,
	state
)
	if colSpan > p2 then
		reportWarning(
			LoggingProtocol.default,
			"InvalidGrid",
			`Item {p} has colSpan {colSpan} greater than itemsPerRow {p2}`
		)
		return totalRows, totalCols
	end

	if totalRows + 1 > state.lastRow then
		local lastRow = state.lastRow
		local lastRow2 = totalRows + 1
		state.lastRow = lastRow2

		for i = lastRow * p2 + 1, lastRow2 * p2 do
			table.insert(
				state.availableCells,
				Vector2.new((i - 1) % p2 + 1, math.floor((i - 1) / p2) + 1)
			)
		end
	end

	local i = 1
	while i <= #state.availableCells do
		local availableCell = state.availableCells[i]
		local x = availableCell.X
		local y = availableCell.Y

		if canInsertItem(layout, x, y, colSpan, rowSpan, p2) then
			totalRows, totalCols = markItemCells(
				layout,
				x,
				y,
				p,
				colSpan,
				rowSpan,
				totalRows,
				totalCols,
				state.availableCells
			)
			break
		end

		i += 1
	end

	return totalRows, totalCols
end

local function calculateGridLayout(count: number, p: number, list)
	if not p or p <= 0 then
		return {
			layout = {},
			totalRows = 0,
			totalCols = 0,
		}
	end

	local layout = {}
	local totalRows = 0
	local totalCols = 0
	local state = {
		lastRow = 0,
		availableCells = {},
	}

	local flag = false
	local v = 1

	local sum = 0
	for i = 1, count do
		local item = list and list[i]
		sum += (item and item.colSpan or 1) * (item and item.rowSpan or 1)
	end
	local rounded = math.ceil(sum / p)

	local v2 = if sum % p == 0 then rounded else math.max(1, rounded - 1)

	for i = 1, count do
		local colSpan = list and list[i] and list[i].colSpan or 1
		local rowSpan = list and list[i] and list[i].rowSpan or 1
		local alignmentType = list and list[i] and list[i].alignmentType or nil
		local minRowPadding = list and list[i] and list[i].minRowPadding or 0

		if colSpan ~= 1 or rowSpan ~= 1 or alignmentType then
			flag = true
		end

		if flag then
			if alignmentType == "RightPin" then
				local v3 = p - colSpan + 1
				local lastRow
				totalRows, totalCols, lastRow = findPinnedInsertionPointAndMarkOccupiedItem(
					layout,
					i,
					colSpan,
					rowSpan,
					p,
					totalRows,
					totalCols,
					state,
					v3,
					v,
					v2
				)
				if lastRow and minRowPadding and minRowPadding > 0 then
					v = lastRow + minRowPadding
				end
			elseif alignmentType == "LeftPin" then
				local lastRow
				totalRows, totalCols, lastRow = findPinnedInsertionPointAndMarkOccupiedItem(
					layout,
					i,
					colSpan,
					rowSpan,
					p,
					totalRows,
					totalCols,
					state,
					1,
					v,
					rounded
				)
				if lastRow and minRowPadding and minRowPadding > 0 then
					v = lastRow + minRowPadding
				end
			else
				totalRows, totalCols = findInsertionPointAndMarkOccupiedItem(
					layout,
					i,
					colSpan,
					rowSpan,
					p,
					totalRows,
					totalCols,
					state
				)
			end
		else
			totalRows, totalCols = markOccupiedCell( -- inferred equivalent call
				layout,
				(i - 1) % p + 1,
				math.floor((i - 1) / p) + 1,
				i,
				totalRows,
				totalCols
			)
		end
	end

	return {
		layout = layout,
		totalRows = totalRows,
		totalCols = totalCols,
	}
end

return calculateGridLayout