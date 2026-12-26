local function getStatsCardColumns(x: number): number
	return if x >= 292 then 2 else 1
end

return getStatsCardColumns