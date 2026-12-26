local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local DateTimeCalendarDayAppearanceUtilities = require(script.Parent.Parent.Utilities.DateTimeCalendarDayAppearanceUtilities)
local DateTimeCalendarViewUtilities = require(script.Parent.Parent.Utilities.DateTimeCalendarViewUtilities)
local DateTimeParsingUtilities = require(script.Parent.Parent.Utilities.DateTimeParsingUtilities)
local DateTimeRangeSelectionUtilities = require(script.Parent.Parent.Utilities.DateTimeRangeSelectionUtilities)
local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local function useSingleMonthCalendarState(data)
	local isDateRange = data.isDateRange == true

	local result = React.useMemo(
		function()
			if data.selectedDates then
				return DateTimeRangeSelectionUtilities.normalizeDates({
					acceptsDateRange = isDateRange,
					dates = data.selectedDates,
				})
			end

			return {}
		end,
		{
			data.selectedDates,
			isDateRange,
		}
	)

	local selectedDateTimes, setSelectedDateTimes = React.useState(result)

	React.useEffect(function()
		setSelectedDateTimes(result)
	end, { result })

	React.useEffect(function()
		if data.selectedDates then
			return
		end
		data.onSelectedDateChanged(result)
	end, { data.selectedDates, result, data.onSelectedDateChanged })

	local localSelectedDateTimes = React.useMemo(function()
		local localTimes = {}
		for _, selectedDateTime in selectedDateTimes do
			table.insert(localTimes, DateTimeUtilities.toLocalTime(selectedDateTime))
		end
		return localTimes
	end, { selectedDateTimes })

	local currViewDate, setCurrViewDate = React.useState(
		DateTimeCalendarViewUtilities.toViewDate(
			DateTimeCalendarViewUtilities.resolveAnchorDate(data.selectedDates, data.referenceDate)
		)
	)

	React.useEffect(function()
		if not data.viewAnchorDate then
			return
		end
		setCurrViewDate(DateTimeCalendarViewUtilities.toViewDate(data.viewAnchorDate))
	end, { data.viewAnchorDate })

	local navigateToNextMonth = React.useCallback(function()
		local nextMonthInfo, year = DateTimeUtilities.getNextMonthInfo(currViewDate.month, currViewDate.year)
		setCurrViewDate({ month = nextMonthInfo, year = year })
	end, { currViewDate })

	local navigateToPreviousMonth = React.useCallback(function()
		local prevMonthInfo, year = DateTimeUtilities.getPrevMonthInfo(currViewDate.month, currViewDate.year)
		setCurrViewDate({ month = prevMonthInfo, year = year })
	end, { currViewDate })

	local onViewDateChanged = React.useCallback(function(p)
		setCurrViewDate(p)
	end, {})

	local state, setState = React.useState(function()
		return nil
	end)

	local highlightDates = React.useMemo(function()
		if not isDateRange then
			return selectedDateTimes
		end
		return DateTimeCalendarDayAppearanceUtilities.resolveHighlightDates(selectedDateTimes, state)
	end, { isDateRange, selectedDateTimes, state })

	local onHoverEnter = React.useCallback(function(p)
		if not isDateRange then
			return
		end
		setState(p)
	end, { isDateRange })

	local onHoverLeave = React.useCallback(function()
		setState(nil)
	end, {})

	React.useEffect(function()
		if not isDateRange then
			return
		end
		if not selectedDateTimes[1] or selectedDateTimes[2] then
			setState(nil)
		end
	end, { isDateRange, selectedDateTimes })

	local handleDateActivated = React.useCallback(
		function(p: number, month: number, year: number)
			local hour, minute = 0, 0
			local selectedDateTime = selectedDateTimes[1]
			if selectedDateTime then
				local localTime = DateTimeUtilities.toLocalTime(selectedDateTime)
				hour = localTime.Hour
				minute = localTime.Minute
			end
			local dateTime = DateTime.fromLocalTime(year, month, p, hour, minute)
			if data.showTimeList then
				dateTime = DateTimeCalendarViewUtilities.roundUpToNearestHalfHour(dateTime)
			end

			setCurrViewDate({ month = month, year = year })
			setState(nil)

			local rangeEndpoint
			if isDateRange then
				rangeEndpoint = DateTimeRangeSelectionUtilities.selectRangeEndpoint(selectedDateTimes, dateTime)
			else
				rangeEndpoint = { dateTime }
			end
			setSelectedDateTimes(rangeEndpoint)
			data.onSelectedDateChanged(rangeEndpoint)
		end,
		{
			isDateRange,
			data.showTimeList,
			data.onSelectedDateChanged,
			selectedDateTimes,
		}
	)

	local onTimeListItemChanged = React.useCallback(function(p: number)
		local adjustForDaylightSaving = DateTimeParsingUtilities.adjustForDaylightSaving(DateTime.fromUnixTimestamp(p))
		setSelectedDateTimes({ adjustForDaylightSaving })
		data.onSelectedDateChanged({ adjustForDaylightSaving })
	end, { data.onSelectedDateChanged })

	return {
		currViewDate = currViewDate,
		handleDateActivated = handleDateActivated,
		highlightDates = highlightDates,
		isDateRange = isDateRange,
		localSelectedDateTimes = localSelectedDateTimes,
		navigateToNextMonth = navigateToNextMonth,
		navigateToPreviousMonth = navigateToPreviousMonth,
		onHoverEnter = onHoverEnter,
		onHoverLeave = onHoverLeave,
		onTimeListItemChanged = onTimeListItemChanged,
		onViewDateChanged = onViewDateChanged,
		selectedDateTimes = selectedDateTimes,
	}
end

return useSingleMonthCalendarState