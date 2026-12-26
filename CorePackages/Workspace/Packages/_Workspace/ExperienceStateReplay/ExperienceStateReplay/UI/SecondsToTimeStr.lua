local SecondsToTimeStr = {}

function SecondsToTimeStr.convertSecondsToTimeStr(value: number): string
	local remainder = math.round(value) % 60
	local minutes = math.round(value) // 60 % 60
	local v = math.round(value) // 60 // 60 // 24
	return string.format("%02d", v) .. ":" .. string.format("%02d", minutes) .. ":" .. string.format("%02d", remainder)
end

return SecondsToTimeStr