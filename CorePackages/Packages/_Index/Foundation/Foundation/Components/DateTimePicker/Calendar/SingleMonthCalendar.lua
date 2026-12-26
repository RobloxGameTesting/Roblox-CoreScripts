local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local CalendarGrid = require(script.Parent.CalendarGrid).CalendarGrid
local CalendarHeader = require(script.Parent.CalendarHeader)
local DateTimeCalendarConstants = require(script.Parent.Parent.Utilities.DateTimeCalendarConstants)
local DateTimeCalendarViewUtilities = require(script.Parent.Parent.Utilities.DateTimeCalendarViewUtilities)
local DateTimeLayoutUtilities = require(script.Parent.Parent.Utilities.DateTimeLayoutUtilities)
local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local TimeList = require(script.Parent.Parent.Time.TimeList)
local View = require(Foundation.Components.View)
local useSingleMonthCalendarState = require(script.Parent.useSingleMonthCalendarState)

local useScaledValue = require(Foundation.Utility.useScaledValue)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = { testId = "--foundation-calendar" }

local function CalendarPane(props)
	local state = props.state

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		Size = props.Size,
		tag = {
			["col gap-small padding-large"] = props.showTimeList == true,
			["col auto-y"] = props.showTimeList ~= true,
		},
		testId = props.rootTestId,
	}, {
		CalendarHeader = React.createElement(CalendarHeader, {
			LayoutOrder = 1,
			onNextMonth = state.navigateToNextMonth,
			onPreviousMonth = state.navigateToPreviousMonth,
			onViewDateChanged = state.onViewDateChanged,
			selectableDateRange = props.selectableDateRange,
			testId = props.testId,
			viewDate = state.currViewDate,
		}),
		WeekAndDates = React.createElement(CalendarGrid, {
			currViewDate = state.currViewDate,
			handleDateActivated = state.handleDateActivated,
			highlightDates = state.highlightDates,
			isDateRange = state.isDateRange,
			localSelectedDateTimes = state.localSelectedDateTimes,
			LayoutOrder = 2,
			onHoverEnter = state.onHoverEnter,
			onHoverLeave = state.onHoverLeave,
			scaledCalendarWidth = props.scaledCalendarWidth,
			selectableDateRange = props.selectableDateRange,
			Size = props.gridSize,
			testId = props.testId,
		}),
	})
end

local function SingleMonthCalendar(p)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local scaledCalendarWidth = useScaledValue(DateTimeLayoutUtilities.CALENDAR_WIDTH)
	local scaledValue = useScaledValue(DateTimeLayoutUtilities.TIME_LIST_WIDTH)

	local state = useSingleMonthCalendarState({
		isDateRange = result.isDateRange,
		onSelectedDateChanged = result.onSelectedDateChanged,
		referenceDate = result.referenceDate,
		selectableDateRange = result.selectableDateRange,
		selectedDates = result.selectedDates,
		showTimeList = result.showTimeList,
		viewAnchorDate = result.viewAnchorDate,
	})

	if result.showTimeList then
		local singleWithTimeLayout = DateTimeLayoutUtilities.computeSingleWithTimeLayout(
			scaledCalendarWidth,
			scaledValue,
			tokens,
			DateTimeCalendarConstants.NUM_CALENDAR_GRID_ROWS
		)

		return React.createElement(View, {
			LayoutOrder = result.LayoutOrder,
			tag = "row align-y-top auto-xy",
			testId = result.testId,
		}, {
			CalendarPane = React.createElement(CalendarPane, {
				gridSize = UDim2.fromOffset(scaledCalendarWidth, singleWithTimeLayout.gridHeight),
				LayoutOrder = 1,
				scaledCalendarWidth = scaledCalendarWidth,
				selectableDateRange = result.selectableDateRange,
				showTimeList = true,
				Size = UDim2.fromOffset(singleWithTimeLayout.calendarColumnWidth, singleWithTimeLayout.bodyHeight),
				state = state,
				testId = result.testId,
			}),
			Divider = React.createElement(View, {
				backgroundStyle = tokens.Color.Stroke.Default,
				LayoutOrder = 2,
				Size = UDim2.fromOffset(tokens.Stroke.Standard, singleWithTimeLayout.bodyHeight),
			}),
			TimeListColumn = React.createElement(View, {
				LayoutOrder = 3,
				Size = UDim2.fromOffset(singleWithTimeLayout.timeListColumnWidth, singleWithTimeLayout.bodyHeight),
				tag = "col padding-large",
			}, {
				TimeList = React.createElement(TimeList, {
					dateTime = state.selectedDateTimes[1],
					dayAnchor = DateTimeCalendarViewUtilities.resolveAnchorDate(
						state.selectedDateTimes,
						result.viewAnchorDate or result.referenceDate
					),
					height = singleWithTimeLayout.timeListHeight,
					LayoutOrder = 1,
					onItemChanged = state.onTimeListItemChanged,
					testId = `{result.testId}--time-list`,
					width = UDim.new(0, scaledValue),
				}),
			}),
		})
	end

	return React.createElement(CalendarPane, {
		LayoutOrder = result.LayoutOrder,
		rootTestId = result.testId,
		scaledCalendarWidth = scaledCalendarWidth,
		selectableDateRange = result.selectableDateRange,
		Size = UDim2.fromOffset(scaledCalendarWidth, 0),
		state = state,
		testId = result.testId,
	})
end

return SingleMonthCalendar