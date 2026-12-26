local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local function normalizeDates(p)
	local dates = if typeof(p.dates) == "table" then p.dates else { p.dates }
	local date = dates[2]
	if p.acceptsDateRange or date == nil then
		return dates
	end
	return { dates[1] }
end

local function selectRangeEndpoint(list, p)
	if not list or not list[1] or list[2] then
		return { p }
	end

	local item = list[1]
	if DateTimeUtilities.roundToStartOfDay(p) < DateTimeUtilities.roundToStartOfDay(item) then
		return { p, item }
	end
	return { item, p }
end

return {
	normalizeDates = normalizeDates,
	selectRangeEndpoint = selectRangeEndpoint,
}