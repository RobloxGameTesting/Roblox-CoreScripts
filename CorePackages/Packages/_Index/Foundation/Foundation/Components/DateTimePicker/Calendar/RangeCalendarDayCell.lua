local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local CalendarGridDayLabel = require(script.Parent.CalendarGridDayLabel)

local DateTimeCalendarDayAppearanceUtilities = require(script.Parent.Parent.Utilities.DateTimeCalendarDayAppearanceUtilities)
local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function RangeCalendarDayCell(props)
	local tokens = useTokens()
	local dateTime = DateTime.fromLocalTime(props.year, props.month, props.day)
	local selectedDates = props.selectedDates or {}

	local localTimes = {}
	for _, selectedDate in selectedDates do
		table.insert(localTimes, DateTimeUtilities.toLocalTime(selectedDate))
	end

	local highlightDates = DateTimeCalendarDayAppearanceUtilities.resolveHighlightDates(
		selectedDates,
		props.hoveredDate
	)
	local daySelectable = DateTimeCalendarDayAppearanceUtilities.isDaySelectable(dateTime, props.selectableDateRange)
	local daySelected = DateTimeCalendarDayAppearanceUtilities.isDaySelected(dateTime, localTimes, true)
	local dayHighlighted = DateTimeCalendarDayAppearanceUtilities.isDayHighlighted(dateTime, highlightDates, true)

	local rangeBand, v, v2 = DateTimeCalendarDayAppearanceUtilities.getRangeBand(
		dateTime,
		highlightDates,
		true,
		daySelected
	)

	local onHoverEnter = React.useMemo(function()
		if props.onHoverEnter == nil then
			return nil
		end
		return function()
			props.onHoverEnter(dateTime)
		end
	end, { props.onHoverEnter, dateTime })

	local flag = v2 ~= nil and v2 ~= ""
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromOffset(props.cellSize, props.cellSize),
	}, {
		RangeFill = if dayHighlighted and not daySelected
			then React.createElement(View, {
				backgroundStyle = tokens.Color.ActionStandard.Background,
				tag = {
					["size-full"] = true,
					[v2] = flag,
				},
				ZIndex = 0,
			})
			else nil,

		Day = React.createElement(CalendarGridDayLabel, {
			bandPosition = if daySelected then rangeBand else nil,
			bandRadiusTag = if daySelected then v2 else nil,
			bandSize = if daySelected then v else nil,
			emphasizeText = daySelectable and not daySelected,
			highlight = false,
			isSelectable = daySelectable,
			isSelected = daySelected,
			LayoutOrder = 1,
			label = tostring(props.day),
			onActivated = function()
				props.onDayActivated(dateTime)
			end,
			onHoverEnter = onHoverEnter,
			testId = `{props.testId}--day-{props.year}-{props.month}-{props.day}`,
		}),
	})
end

return RangeCalendarDayCell