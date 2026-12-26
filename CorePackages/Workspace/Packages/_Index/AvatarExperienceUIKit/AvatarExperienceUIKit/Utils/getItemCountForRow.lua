local function getItemCountForRow(p: number, p2: number): number
	local clamped = math.max(1, p2)
	return math.floor(p / clamped)
end

return getItemCountForRow