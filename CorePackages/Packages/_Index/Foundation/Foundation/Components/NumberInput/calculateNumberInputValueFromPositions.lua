local function calculateNumberInputValueFromPositions(
	size: number,
	p: number,
	p2: number,
	p3: number,
	value: number?
): number
	local rounded = math.floor((p2 - p) * (value or 1))
	return size + rounded * p3
end

return calculateNumberInputValueFromPositions