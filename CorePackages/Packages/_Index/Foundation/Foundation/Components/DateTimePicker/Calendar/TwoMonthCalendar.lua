local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local DateTimeCalendarViewUtilities = require(script.Parent.Parent.Utilities.DateTimeCalendarViewUtilities)
local DateTimeLayoutUtilities = require(script.Parent.Parent.Utilities.DateTimeLayoutUtilities)
local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local Divider = require(Foundation.Components.Divider)
local TwoMonthCalendarHeader = require(script.Parent.TwoMonthCalendarHeader)
local TwoMonthCalendarPane = require(script.Parent.TwoMonthCalendarPane)
local View = require(Foundation.Components.View)
local useScaledValue = require(Foundation.Utility.useScaledValue)

local function TwoMonthCalendar(props)
	local paneWidth = useScaledValue(DateTimeLayoutUtilities.PANE_WIDTH)
	local cellSize = paneWidth / 7

	local currViewDate, setCurrViewDate = React.useState(
		DateTimeCalendarViewUtilities.toViewDate(
			DateTimeCalendarViewUtilities.resolveAnchorDate(props.selectedDates, props.referenceDate)
		)
	)

	local hoveredDate, setHoveredDate = React.useState(function()
		return nil
	end)
	local ref = React.useRef(nil)

	React.useEffect(function()
		if not props.viewAnchorDate then
			return
		end
		setCurrViewDate(DateTimeCalendarViewUtilities.toViewDate(props.viewAnchorDate))
	end, { props.viewAnchorDate })

	React.useEffect(function()
		if props.viewAnchorDate or props.selectedDates and props.selectedDates[1] then
			return
		end

		if props.referenceDate then
			setCurrViewDate(DateTimeCalendarViewUtilities.toViewDate(props.referenceDate))
		end
	end, { props.viewAnchorDate, props.referenceDate, props.selectedDates })

	React.useEffect(function()
		local selectedDates = props.selectedDates
		if not selectedDates or not selectedDates[1] or selectedDates[2] then
			setHoveredDate(nil)
		end
	end, { props.selectedDates })

	React.useEffect(function()
		local current = ref.current
		if current == nil then
			return
		end
		local mouseLeaveConnection = current.MouseLeave:Connect(function()
			setHoveredDate(nil)
		end)
		return function()
			mouseLeaveConnection:Disconnect()
		end
	end, {})

	local onPreviousMonth = React.useCallback(function()
		setCurrViewDate(function(p)
			local prevMonthInfo, year = DateTimeUtilities.getPrevMonthInfo(p.month, p.year)
			return { month = prevMonthInfo, year = year }
		end)
	end, {})

	local onNextMonth = React.useCallback(function()
		setCurrViewDate(function(p)
			local nextMonthInfo, year = DateTimeUtilities.getNextMonthInfo(p.month, p.year)
			return { month = nextMonthInfo, year = year }
		end)
	end, {})

	local onHoverEnter = React.useCallback(function(p)
		setHoveredDate(p)
	end, {})

	local onDayActivated = React.useCallback(function(p)
		setHoveredDate(nil)
		props.onDayActivated(p)
	end, { props.onDayActivated })

	local nextMonthInfo, v = DateTimeUtilities.getNextMonthInfo(currViewDate.month, currViewDate.year)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col size-full-0 auto-y",
		testId = props.testId,
	}, {
		Header = React.createElement(TwoMonthCalendarHeader, {
			currViewDate = currViewDate,
			onNextMonth = onNextMonth,
			onPreviousMonth = onPreviousMonth,
			secondMonth = nextMonthInfo,
			secondYear = v,
			testId = props.testId,
		}),
		HeaderDivider = React.createElement(Divider, { LayoutOrder = 2 }),
		Panes = React.createElement(View, {
			LayoutOrder = 3,
			ref = ref,
			tag = "row align-y-top gap-large auto-xy padding-x-large padding-y-small",
		}, {
			FirstPane = React.createElement(TwoMonthCalendarPane, {
				cellSize = cellSize,
				hoveredDate = hoveredDate,
				LayoutOrder = 1,
				month = currViewDate.month,
				onDayActivated = onDayActivated,
				onHoverEnter = onHoverEnter,
				paneWidth = paneWidth,
				selectableDateRange = props.selectableDateRange,
				selectedDates = props.selectedDates,
				testId = props.testId,
				year = currViewDate.year,
			}),
			SecondPane = React.createElement(TwoMonthCalendarPane, {
				cellSize = cellSize,
				hoveredDate = hoveredDate,
				LayoutOrder = 2,
				month = nextMonthInfo,
				onDayActivated = onDayActivated,
				onHoverEnter = onHoverEnter,
				paneWidth = paneWidth,
				selectableDateRange = props.selectableDateRange,
				selectedDates = props.selectedDates,
				testId = props.testId,
				year = v,
			}),
		}),
	})
end

return TwoMonthCalendar