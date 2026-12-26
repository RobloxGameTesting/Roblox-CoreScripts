local Foundation = script:FindFirstAncestor("Foundation")

local DateTimePickerRangeBandRole = require(Foundation.Enums.DateTimePickerRangeBandRole)
local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)
local localizationService = require(Foundation.Utility.Wrappers).Services.LocalizationService

local function toViewDate(value)
	local localTime = DateTimeUtilities.toLocalTime(value)
	return { month = localTime.Month, year = localTime.Year }
end

local function roundUpToNearestHalfHour(value)
	local localTime = DateTimeUtilities.toLocalTime(value)
	if localTime.Second == 0 and (localTime.Minute == 0 or localTime.Minute == 30) then
		return DateTimeUtilities.roundDownToNearestMinute(value)
	end

	local rounded = DateTimeUtilities.roundToStartOfDay(value)
	local difference = value.UnixTimestamp - rounded
	local v = math.ceil(difference / 1800) * 1800
	v = math.min(v, 84600)

	return DateTime.fromUnixTimestamp(rounded + v)
end

local function resolveAnchorDate(list, p)
	if list and list[1] then
		return list[1]
	end
	if p then
		return p
	end
	return DateTime.now()
end

local function getTimeSlotsForDay(p)
	local result = roundUpToNearestHalfHour(p)
	local localTime = DateTimeUtilities.toLocalTime(result)
	local unixTimestamp = DateTime.fromLocalTime(
		localTime.Year,
		localTime.Month,
		localTime.Day,
		localTime.Hour,
		localTime.Minute,
		0
	).UnixTimestamp

	local result2 = {}

	for i = 0, 47 do
		local halfI = math.floor(i / 2)
		local v = i % 2 * 30

		local dateTime = DateTime.fromLocalTime(localTime.Year, localTime.Month, localTime.Day, halfI, v, 0)

		table.insert(result2, {
			id = dateTime.UnixTimestamp,
			text = dateTime:FormatLocalTime("LT", localizationService.RobloxLocaleId),
		})
	end

	return result2, unixTimestamp
end

local function getTimeSlotIndex(items, id: number?)
	if id == nil then
		return nil
	end
	for k, item in items do
		if item.id == id then
			return k
		end
	end
	return nil
end

local function getDayOfWeek(object): number -- 1 equivalent call inferred from this helper
	local formattedLocalTime = object:FormatLocalTime("d", "en-us")
	return tonumber(formattedLocalTime) or 0
end

local function getRangeDayBounds(p): (number, number) -- 1 equivalent call inferred from this helper
	local rounded = DateTimeUtilities.roundToStartOfDay(p.startDate)
	local rounded2 = DateTimeUtilities.roundToStartOfDay(p.endDate)
	return math.min(rounded, rounded2), math.max(rounded, rounded2)
end

local function getRangeBandRadiusTag(object, p, p2): string
	local rangeDayBounds, v = getRangeDayBounds(p) -- inferred equivalent call
	local rounded = DateTimeUtilities.roundToStartOfDay(object)
	local flag = rangeDayBounds < rounded
	local flag2 = v > rounded
	local dayOfWeek = getDayOfWeek(object) -- inferred equivalent call

	local flag3 = p2 ~= DateTimePickerRangeBandRole.Start and (dayOfWeek == 0 or not flag)
	local flag4 = p2 ~= DateTimePickerRangeBandRole.End and (dayOfWeek == 6 or not flag2)

	if flag3 and flag4 then
		return "radius-circle"
	elseif flag3 then
		return "radius-left-circle"
	elseif flag4 then
		return "radius-right-circle"
	end
	return ""
end

return {
	getDayOfWeek = getDayOfWeek,
	getRangeBandRadiusTag = getRangeBandRadiusTag,
	getRangeDayBounds = getRangeDayBounds,
	getTimeSlotIndex = getTimeSlotIndex,
	getTimeSlotsForDay = getTimeSlotsForDay,
	resolveAnchorDate = resolveAnchorDate,
	roundUpToNearestHalfHour = roundUpToNearestHalfHour,
	toViewDate = toViewDate,
}