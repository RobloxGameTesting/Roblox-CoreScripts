local Foundation = script:FindFirstAncestor("Foundation")

local DateTimeEqualityUtilities = require(script.Parent.DateTimeEqualityUtilities)
local DateTimePickerVariant = require(Foundation.Enums.DateTimePickerVariant)
local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local function parseTimeFromText(text: string)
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

local function adjustForDaylightSaving(result)
	local result2 = os.date("*t", result.UnixTimestamp)
	if result2 and result2.isdst then
		return DateTime.fromUnixTimestamp(result.UnixTimestamp - 3600)
	end
	return result
end

local function parseDateTimeFromText(trimmedInputText: string)
	local v, match

	if string.find(trimmedInputText, ",") then
		v, match = trimmedInputText:match("^([^,]+),%s*(.+)$")
	else
		v = trimmedInputText
		match = "00:00"
	end

	if not v or not match then
		return nil
	end

	local text = v:gsub("%s+", "")
	local timeFromText, v2 = parseTimeFromText(match)
	if timeFromText == nil or v2 == nil then
		return nil
	end

	local result = text:find("[/%.%-]")

	local success, result2 = pcall(function()
		if result == 3 then
			local match, match2, match3 = text:match("^(%d%d)[/%.%-](%d%d)[/%.%-](%d%d%d%d)$")
			return DateTime.fromLocalTime(tonumber(match3), tonumber(match), tonumber(match2), timeFromText, v2, 0)
		elseif result == 5 then
			local match, match2, match3 = text:match("^(%d%d%d%d)[/%.%-](%d%d)[/%.%-](%d%d)$")
			return DateTime.fromLocalTime(tonumber(match), tonumber(match2), tonumber(match3), timeFromText, v2, 0)
		end
		error("Invalid date format: " .. text)
	end)

	if success and result2 then
		return adjustForDaylightSaving(result2)
	end

	return nil
end

local function trimInputText(text: string): string -- 2 equivalent calls inferred from this helper
	return (text:gsub("^%s*(.-)%s*$", "%1"))
end

local function parseDualInputEndpoints(text: string) -- 1 equivalent call inferred from this helper
	local parts = text:split(" - ")
	local dateTimeFromText = if parts[1] then parseDateTimeFromText(trimInputText(parts[1])) else nil -- inferred equivalent call
	local dateTimeFromText2 = if parts[2] then parseDateTimeFromText(trimInputText(parts[2])) else nil -- inferred equivalent call
	return dateTimeFromText, dateTimeFromText2
end

local function parseInputToDraftDates(text: string, p)
	local parts = text:split(" - ")
	if #parts ~= 2 then
		return nil
	end
	local startDate, endDate = parseDualInputEndpoints(text) -- inferred equivalent call
	if not startDate or not endDate then
		return nil
	end

	if DateTimeUtilities.roundToStartOfDay(startDate) > DateTimeUtilities.roundToStartOfDay(endDate) then
		startDate, endDate = endDate, startDate
	end

	if p and not DateTimeEqualityUtilities.isRangeWithinSelectableRange({
		startDate = startDate,
		endDate = endDate,
	}, p) then
		return nil
	end

	return { startDate, endDate }
end

local function formatInputText(input)
	local date = input.dates[1]
	if not date then
		return ""
	end

	local isDual = input.variant == DateTimePickerVariant.Dual or input.variant == DateTimePickerVariant.DualWithPresets
	if isDual then
		local date2 = input.dates[2]
		return `{DateTimeUtilities.formatLocalTime(date)} - {if date2 then DateTimeUtilities.formatLocalTime(date2) else ""}`
	end

	local isSingleWithTime = input.variant == DateTimePickerVariant.SingleWithTime
	return DateTimeUtilities.formatLocalTime(date, isSingleWithTime)
end

return {
	adjustForDaylightSaving = adjustForDaylightSaving,
	formatInputText = formatInputText,
	parseDateTimeFromText = parseDateTimeFromText,
	parseDualInputEndpoints = parseDualInputEndpoints,
	parseInputToDraftDates = parseInputToDraftDates,
	trimInputText = trimInputText,
}