local Foundation = script:FindFirstAncestor("Foundation")

local DateTimeCalendarViewUtilities = require(script.Parent.DateTimeCalendarViewUtilities)
local DateTimePickerRangeBandRole = require(Foundation.Enums.DateTimePickerRangeBandRole)
local DateTimeRangeSelectionUtilities = require(script.Parent.DateTimeRangeSelectionUtilities)
local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local function isDaySelected(p, list, flag: boolean): boolean
	local localTime = DateTimeUtilities.toLocalTime(p)

	local list2 = if flag then list elseif list[1] ~= nil then { list[1] } else {}

	for _, item in list2 do
		if item.Day == localTime.Day and item.Month == localTime.Month and item.Year == localTime.Year then
			return true
		end
	end
	return false
end

local function resolveHighlightDates(options, p)
	if not options or not options[1] then
		return options or {}
	end
	if options[2] or not p then
		return options
	end
	return DateTimeRangeSelectionUtilities.selectRangeEndpoint(options, p)
end

local function isDayHighlighted(p, list, flag: boolean) -- 2 equivalent calls inferred from this helper
	if not flag then
		return false
	end
	if not list[1] or not list[2] then
		return false
	end
	return DateTimeUtilities.isDateWithinRange(p, { startDate = list[1], endDate = list[2] })
end

local function getRangeBand(p, dates, flag: boolean, daySelected: boolean?)
	local startDate = dates[1]
	local endDate = dates[2]
	if not flag or not startDate or not endDate then
		return nil, nil, nil
	end
	local dates2 = { startDate = startDate, endDate = endDate }
	local rangeDayBounds, v = DateTimeCalendarViewUtilities.getRangeDayBounds(dates2)
	if rangeDayBounds == v then
		return nil, nil, nil
	end
	local rounded = DateTimeUtilities.roundToStartOfDay(p)
	local flag2 = daySelected ~= false

	local function fullCellBand()
		return
			nil,
			nil,
			DateTimeCalendarViewUtilities.getRangeBandRadiusTag(p, dates2, DateTimePickerRangeBandRole.Full)
	end

	if rounded == rangeDayBounds then
		if flag2 then
			return
				UDim2.fromScale(0.5, 0),
				UDim2.fromScale(0.5, 1),
				DateTimeCalendarViewUtilities.getRangeBandRadiusTag(
					p,
					dates2,
					DateTimePickerRangeBandRole.Start
				)
		end
		return fullCellBand()
	elseif rounded == v then
		if flag2 then
			return UDim2.fromScale(0, 0), UDim2.fromScale(0.5, 1), DateTimeCalendarViewUtilities.getRangeBandRadiusTag(
				p,
				dates2,
				DateTimePickerRangeBandRole.End
			)
		end
		return fullCellBand()
	elseif isDayHighlighted(p, dates, flag) then -- inferred equivalent call
		return fullCellBand()
	end
	return nil, nil, nil
end

local function isDaySelectable(p, p2): boolean -- 1 equivalent call inferred from this helper
	if p2 and not DateTimeUtilities.isDateWithinRange(p, p2) then
		return false
	end
	return true
end

local function getDayCellAppearance(p, list, list2, flag: boolean, p2)
	local daySelected = isDaySelected(p, list, flag)
	local rangeBand, bandSize, bandRadiusTag = getRangeBand(p, list2, flag, daySelected)
	return {
		bandPosition = rangeBand,
		bandRadiusTag = bandRadiusTag,
		bandSize = bandSize,
		isHighlighted = isDayHighlighted(p, list2, flag), -- inferred equivalent call
		isSelectable = isDaySelectable(p, p2), -- inferred equivalent call
		isSelected = daySelected,
	}
end

return {
	getDayCellAppearance = getDayCellAppearance,
	getRangeBand = getRangeBand,
	isDayHighlighted = isDayHighlighted,
	isDaySelectable = isDaySelectable,
	isDaySelected = isDaySelected,
	resolveHighlightDates = resolveHighlightDates,
}