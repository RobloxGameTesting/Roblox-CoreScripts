local Foundation = script:FindFirstAncestor("Foundation")

local DateTimeCalendarViewUtilities = require(script.Parent.DateTimeCalendarViewUtilities)
local DateTimePickerDateRangePreset = require(Foundation.Enums.DateTimePickerDateRangePreset)
local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local function toStartOfDay(dateTime) -- 5 equivalent calls inferred from this helper
	local localTime = DateTimeUtilities.toLocalTime(dateTime)
	return DateTime.fromLocalTime(localTime.Year, localTime.Month, localTime.Day)
end

local function shiftDays(y, p: number)
	local localTime = DateTimeUtilities.toLocalTime(y)
	local dateTime = DateTime.fromLocalTime(localTime.Year, localTime.Month, localTime.Day, 12, 0, 0)
	return toStartOfDay(DateTime.fromUnixTimestamp(dateTime.UnixTimestamp + p * 86400))
end

local function resolvePresetRange(p, p2)
	local v = p2 or DateTime.now()
	local localTime = DateTimeUtilities.toLocalTime(v)
	local startOfDay = toStartOfDay(v) -- inferred equivalent call
	if p == DateTimePickerDateRangePreset.Today then
		return { startDate = startOfDay, endDate = startOfDay }
	elseif p == DateTimePickerDateRangePreset.ThisWeek then
		local v2 = -DateTimeCalendarViewUtilities.getDayOfWeek(v)
		local localTime2 = DateTimeUtilities.toLocalTime(startOfDay)
		local dateTime = DateTime.fromLocalTime(localTime2.Year, localTime2.Month, localTime2.Day, 12, 0, 0)
		local startDate = toStartOfDay(DateTime.fromUnixTimestamp(dateTime.UnixTimestamp + v2 * 86400)) -- inferred equivalent call
		local localTime3 = DateTimeUtilities.toLocalTime(startDate)
		return {
			startDate = startDate,
			endDate = toStartOfDay(DateTime.fromUnixTimestamp( -- inferred equivalent call
				DateTime.fromLocalTime(localTime3.Year, localTime3.Month, localTime3.Day, 12, 0, 0).UnixTimestamp
					+ 518400
			)),
		}
	elseif p == DateTimePickerDateRangePreset.LastWeek then
		local v2 = -DateTimeCalendarViewUtilities.getDayOfWeek(v) - 7
		local localTime2 = DateTimeUtilities.toLocalTime(startOfDay)
		local dateTime = DateTime.fromLocalTime(localTime2.Year, localTime2.Month, localTime2.Day, 12, 0, 0)
		local startDate = toStartOfDay(DateTime.fromUnixTimestamp(dateTime.UnixTimestamp + v2 * 86400)) -- inferred equivalent call
		local localTime3 = DateTimeUtilities.toLocalTime(startDate)
		return {
			startDate = startDate,
			endDate = toStartOfDay(DateTime.fromUnixTimestamp( -- inferred equivalent call
				DateTime.fromLocalTime(localTime3.Year, localTime3.Month, localTime3.Day, 12, 0, 0).UnixTimestamp
					+ 518400
			)),
		}
	elseif p == DateTimePickerDateRangePreset.ThisMonth then
		return {
			startDate = DateTime.fromLocalTime(localTime.Year, localTime.Month, 1),
			endDate = DateTime.fromLocalTime(
				localTime.Year,
				localTime.Month,
				DateTimeUtilities.getDaysInMonth(localTime.Month, localTime.Year)
			),
		}
	elseif p == DateTimePickerDateRangePreset.ThisYear then
		return {
			startDate = DateTime.fromLocalTime(localTime.Year, 1, 1),
			endDate = DateTime.fromLocalTime(localTime.Year, 12, 31),
		}
	end
	return {
		startDate = DateTime.fromLocalTime(localTime.Year - 1, 1, 1),
		endDate = DateTime.fromLocalTime(localTime.Year - 1, 12, 31),
	}
end

return { resolvePresetRange = resolvePresetRange }