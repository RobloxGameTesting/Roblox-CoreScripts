local Foundation = script:FindFirstAncestor("Foundation")

local localizationService = require(Foundation.Utility.Wrappers).Services.LocalizationService
local Translator = require(Foundation.Utility.Localization.Translator)

local monthMap = {
	[1] = Translator:FormatByKey("CommonUI.Controls.Label.January"),
	[2] = Translator:FormatByKey("CommonUI.Controls.Label.February"),
	[3] = Translator:FormatByKey("CommonUI.Controls.Label.March"),
	[4] = Translator:FormatByKey("CommonUI.Controls.Label.April"),
	[5] = Translator:FormatByKey("CommonUI.Controls.Label.May"),
	[6] = Translator:FormatByKey("CommonUI.Controls.Label.June"),
	[7] = Translator:FormatByKey("CommonUI.Controls.Label.July"),
	[8] = Translator:FormatByKey("CommonUI.Controls.Label.August"),
	[9] = Translator:FormatByKey("CommonUI.Controls.Label.September"),
	[10] = Translator:FormatByKey("CommonUI.Controls.Label.October"),
	[11] = Translator:FormatByKey("CommonUI.Controls.Label.November"),
	[12] = Translator:FormatByKey("CommonUI.Controls.Label.December"),
}

local weekdays = {
	[1] = Translator:FormatByKey("CommonUI.Controls.Label.SundayAbbreviated"),
	[2] = Translator:FormatByKey("CommonUI.Controls.Label.MondayAbbreviated"),
	[3] = Translator:FormatByKey("CommonUI.Controls.Label.TuesdayAbbreviated"),
	[4] = Translator:FormatByKey("CommonUI.Controls.Label.WednesdayAbbreviated"),
	[5] = Translator:FormatByKey("CommonUI.Controls.Label.ThursdayAbbreviated"),
	[6] = Translator:FormatByKey("CommonUI.Controls.Label.FridayAbbreviated"),
	[7] = Translator:FormatByKey("CommonUI.Controls.Label.SaturdayAbbreviated"),
}

local function getDaysInMonth(key: number, p: number)
	local list = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
	if key == 2 and (p % 4 == 0 and p % 100 ~= 0 or p % 400 == 0) then
		return 29
	end

	return list[key]
end

local function toLocalTime(object) -- 2 equivalent calls inferred from this helper
	return (object:ToLocalTime())
end

local function getFirstDayOfWeek(a: number, b: number): number
	local dateTime = DateTime.fromLocalTime(b, a, 1)

	if dateTime then
		local formattedLocalTime = dateTime:FormatLocalTime("d", "en-us")
		return tonumber(formattedLocalTime) or 0
	end

	return 0
end

local function getLastDayOfWeek(a: number, b: number): number
	local dateTime = DateTime.fromLocalTime(b, a, getDaysInMonth(a, b))

	if dateTime then
		local formattedLocalTime = dateTime:FormatLocalTime("d", "en-us")
		return tonumber(formattedLocalTime) or 0
	end

	return 0
end

local function roundToStartOfDay(object) -- 3 equivalent calls inferred from this helper
	local localTime = toLocalTime(object) -- inferred equivalent call
	return DateTime.fromLocalTime(localTime.Year, localTime.Month, localTime.Day).UnixTimestamp
end

local function roundDownToNearestMinute(object)
	local localTime = toLocalTime(object) -- inferred equivalent call
	return DateTime.fromLocalTime(localTime.Year, localTime.Month, localTime.Day, localTime.Hour, localTime.Minute, 0)
end

local function isDateWithinRange(object, p): boolean
	local unixTimestamp = roundToStartOfDay(p.startDate) -- inferred equivalent call
	local unixTimestamp2 = roundToStartOfDay(p.endDate) -- inferred equivalent call
	local unixTimestamp3 = roundToStartOfDay(object) -- inferred equivalent call

	return unixTimestamp3 >= unixTimestamp and unixTimestamp3 <= unixTimestamp2
end

local function getHoursAndMinutesFromString(text: string)
	local text2 = text:gsub("%s+", "")

	local result = string.match(text2, "^%d%d:%d%d$")
	local result2 = string.match(text2, "^%d%d?:%d%d[AP]M$")

	if not result and not result2 then
		return nil
	end

	local v, number

	if result2 then
		local match, match2 = string.match(text2, "^(%d%d?):(%d%d)[AP]M$")
		local number2 = tonumber(match)
		number = tonumber(match2)

		if not number2 or not number or number2 < 1 or number2 > 12 or number < 0 or number > 59 then
			return nil
		end

		if string.sub(text2, -2) == "PM" and number2 ~= 12 then
			v = number2 + 12
		elseif string.sub(text2, -2) == "AM" and number2 == 12 then
			v = 0
		else
			v = number2
		end
	else
		local match, match2 = string.match(text2, "^(%d%d?):(%d%d)$")
		v = tonumber(match)
		number = tonumber(match2)

		if not v or not number or v < 0 or v > 23 or number < 0 or number > 59 then
			return nil
		end
	end

	return v, number
end

local function getDateTimeFromText(text: string)
	local v, match

	if string.find(text, ",") then
		v, match = text:match("^([^,]+),%s*(.+)$")
	else
		v = text
		match = "00:00"
	end

	if not v or not match then
		return nil
	end

	local text2 = v:gsub("%s+", "")

	local hoursAndMinutes, v2 = getHoursAndMinutesFromString(match)

	if v then
		local result = text2:find("[/%.%-]")

		local success, v3 = pcall(function()
			if result == 3 then
				local match, match2, match3 = text2:match("^(%d%d)[/%.%-](%d%d)[/%.%-](%d%d%d%d)$")
				return DateTime.fromLocalTime(
					tonumber(match3), tonumber(match), tonumber(match2), hoursAndMinutes, v2, 0
				)
			elseif result == 5 then
				local match, match2, match3 = text2:match("^(%d%d%d%d)[/%.%-](%d%d)[/%.%-](%d%d)$")
				return DateTime.fromLocalTime(
					tonumber(match), tonumber(match2), tonumber(match3), hoursAndMinutes, v2, 0
				)
			end

			error("Invalid date format: " .. text2)
		end)

		if success and v3 then
			local isdst = os.date("*t", v3.UnixTimestamp).isdst
			if isdst then
				local unixTimestamp = v3.UnixTimestamp
				v3 = DateTime.fromUnixTimestamp(unixTimestamp - 3600)
			end
			return v3
		end
	end

	return nil
end

local function getPrevMonthInfo(p: number, p2: number): (number, number)
	if p == 1 then
		return 12, p2 - 1
	end
	return p - 1, p2
end

local function getNextMonthInfo(p: number, p2: number): (number, number)
	if p == 12 then
		return 1, p2 + 1
	end
	return p + 1, p2
end

local function formatLocalTime(object, flag: boolean?)
	local formattedLocalTime = object:FormatLocalTime("L", localizationService.RobloxLocaleId)
	if flag then
		formattedLocalTime ..= ", " .. object:FormatLocalTime("LT", localizationService.RobloxLocaleId)
	end

	return formattedLocalTime
end

return {
	formatLocalTime = formatLocalTime,
	getDateTimeFromText = getDateTimeFromText,
	getDaysInMonth = getDaysInMonth,
	getFirstDayOfWeek = getFirstDayOfWeek,
	getLastDayOfWeek = getLastDayOfWeek,
	getNextMonthInfo = getNextMonthInfo,
	getPrevMonthInfo = getPrevMonthInfo,
	isDateWithinRange = isDateWithinRange,
	monthMap = monthMap,
	roundDownToNearestMinute = roundDownToNearestMinute,
	roundToStartOfDay = roundToStartOfDay,
	toLocalTime = toLocalTime,
	weekdays = weekdays,
}