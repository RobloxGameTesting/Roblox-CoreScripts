local function getCollectionSlotsLayout(p: number, data)
	local clamped = math.max(p, 1)
	local sideMargin = data.sideMargin
	local columnGap = data.columnGap
	local function getColumnStep(numColumns: number) -- 2 equivalent calls inferred from this helper
		return (clamped - sideMargin * 2 - data.carouselPeek + (data.fractionalItemAmount + 1) * columnGap)
			/ (numColumns + data.fractionalItemAmount)
	end

	local function getSlotLayout(p: number, p2: number, p3: number, p4: number, yScale: number)
		local clamped2 = math.max(p2 - p, 1)
		return {
			clipPosition = UDim2.fromScale(p / clamped, 0),
			clipSize = UDim2.fromScale(clamped2 / clamped, yScale),
			position = UDim2.fromScale((p3 - p) / clamped2, 0),
			size = UDim2.fromScale(math.max(p4, 0) / clamped2, yScale),
		}
	end

	local product = data.leadingColumns * getColumnStep(data.leadingNumColumns) -- inferred equivalent call
	local product2 = data.trailingColumns * getColumnStep(data.trailingNumColumns) -- inferred equivalent call
	local sum = sideMargin + product
	local difference = clamped - sideMargin - product2

	local slotLayout
	if data.leadingColumns > 0 then
		slotLayout = getSlotLayout(sideMargin - columnGap / 2, sum - columnGap / 2, sideMargin, product - columnGap, 1)
	end

	local slotLayout2
	if data.trailingColumns > 0 then
		slotLayout2 = getSlotLayout(
			difference + columnGap / 2,
			clamped - sideMargin + columnGap / 2,
			difference + columnGap,
			product2 - columnGap,
			1
		)
	end

	local slotLayout3 = getSlotLayout(
		if slotLayout then sum - data.hoverOverflow else -data.bleed,
		if slotLayout2 then difference + data.hoverOverflow else clamped + data.bleed,
		sum,
		difference - sum,
		0
	)

	return {
		leading = slotLayout,
		content = slotLayout3,
		trailing = slotLayout2,
	}
end

return getCollectionSlotsLayout