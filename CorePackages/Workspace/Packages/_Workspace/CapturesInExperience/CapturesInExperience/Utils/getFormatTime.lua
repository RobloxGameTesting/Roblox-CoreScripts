local function getFormatTime(x: number): string
	local minutes = math.floor(x / 60)
	local seconds = math.floor(x % 60)
	return string.format("%01d:%02d", minutes, seconds)
end

return getFormatTime