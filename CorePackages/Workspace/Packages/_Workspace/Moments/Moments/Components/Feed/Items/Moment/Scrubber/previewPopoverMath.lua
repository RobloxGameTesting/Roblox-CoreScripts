local PreviewPopoverMath = {}

function PreviewPopoverMath.getCenterOffsetX(data)
	local position = data.containerPosition + data.ratio * data.containerWidth

	local sum = data.insetLeft + data.margin
	local difference = data.screenWidth - data.insetRight - data.margin
	local difference2 = difference - sum

	if difference2 <= 0 or data.popoverWidth <= 0 then
		return position - data.containerPosition
	end

	local min = sum + data.popoverWidth / 2
	local max = difference - data.popoverWidth / 2

	local v = if min > max then sum + difference2 / 2 else math.clamp(position, min, max)

	return v - data.containerPosition
end

return PreviewPopoverMath