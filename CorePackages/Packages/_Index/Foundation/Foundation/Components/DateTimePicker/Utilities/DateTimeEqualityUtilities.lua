local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local function isRangeWithinSelectableRange(p, p2)
	return DateTimeUtilities.isDateWithinRange(p.startDate, p2) and DateTimeUtilities.isDateWithinRange(p.endDate, p2)
end

local function isSameDay(item, date): boolean -- 2 equivalent calls inferred from this helper
	return DateTimeUtilities.roundToStartOfDay(item) == DateTimeUtilities.roundToStartOfDay(date)
end

local function areDatesSameDayAsRange(list, p)
	if not list or not list[1] or not list[2] then
		return false
	end
	return isSameDay(list[1], p.startDate) and isSameDay(list[2], p.endDate) -- inferred equivalent call
end

local function areDatesEqual(a, b): boolean
	if a == nil and b == nil then
		return true
	end
	if a == nil or b == nil then
		return false
	end

	local entry = a[1]
	local entry2 = b[1]
	if (entry == nil) ~= (entry2 == nil) then
		return false
	end
	if entry and entry2 and entry.UnixTimestamp ~= entry2.UnixTimestamp then
		return false
	end

	local entry3 = a[2]
	local entry4 = b[2]
	if (entry3 == nil) ~= (entry4 == nil) then
		return false
	end
	if entry3 and entry4 and entry3.UnixTimestamp ~= entry4.UnixTimestamp then
		return false
	end

	return true
end

return {
	areDatesEqual = areDatesEqual,
	areDatesSameDayAsRange = areDatesSameDayAsRange,
	isRangeWithinSelectableRange = isRangeWithinSelectableRange,
	isSameDay = isSameDay,
}