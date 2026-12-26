local function getFormatTime(x: number): string
	local clamped = math.max(0, math.floor(x))
	local minutes = math.floor(clamped / 60)
	return string.format("%d:%02d", minutes, clamped % 60)
end

return getFormatTime