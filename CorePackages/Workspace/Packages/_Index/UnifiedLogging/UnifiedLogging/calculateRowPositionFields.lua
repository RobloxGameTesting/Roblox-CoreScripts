local function calculateRowOnPage(rowInSort: number, value) -- 1 equivalent call inferred from this helper
	if not value or typeof(value) ~= "number" then
		return -1
	end

	return value + rowInSort - 1
end

local function calculateRowPositionFields(value, value2, value3)
	if
		not value
		or typeof(value) ~= "number"
		or value <= 0
		or not value2
		or typeof(value2) ~= "number"
		or value2 <= 0
	then
		return {
			positionInRow = -1,
			rowInSort = -1,
			rowOnPage = -1,
		}
	end

	local positionInRow = (value - 1) % value2 + 1

	local rowInSort = math.ceil(value / value2)
	local rowOnPage = calculateRowOnPage(rowInSort, value3) -- inferred equivalent call
	return {
		positionInRow = positionInRow,
		rowInSort = rowInSort,
		rowOnPage = rowOnPage,
	}
end

return calculateRowPositionFields