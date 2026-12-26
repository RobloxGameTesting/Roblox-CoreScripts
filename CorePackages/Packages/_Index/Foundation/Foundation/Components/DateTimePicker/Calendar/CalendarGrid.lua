local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local CalendarGridDayLabel = require(script.Parent.CalendarGridDayLabel)
local DateTimeCalendarConstants = require(script.Parent.Parent.Utilities.DateTimeCalendarConstants)

local DateTimeCalendarDayAppearanceUtilities = require(script.Parent.Parent.Utilities.DateTimeCalendarDayAppearanceUtilities)
local DateTimeCalendarDayConfigUtilities = require(script.Parent.Parent.Utilities.DateTimeCalendarDayConfigUtilities)
local DateTimeCalendarViewUtilities = require(script.Parent.Parent.Utilities.DateTimeCalendarViewUtilities)
local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local Text = require(Foundation.Components.Text)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)

local buildCalendarDayConfigs = DateTimeCalendarDayConfigUtilities.buildCalendarDayConfigs
local DAYS_PER_WEEK = DateTimeCalendarConstants.DAYS_PER_WEEK
local getDayCellAppearance = DateTimeCalendarDayAppearanceUtilities.getDayCellAppearance

local function CalendarGridDayCell(props)
	local tokens = useTokens()

	local onHoverEnter = React.useMemo(function()
		if props.onHoverEnter == nil then
			return nil
		end
		return function()
			props.onHoverEnter(DateTime.fromLocalTime(props.year, props.month, props.day))
		end
	end, { props.onHoverEnter, props.year, props.month, props.day })

	local onActivated = React.useCallback(function()
		props.handleDateActivated(props.day, props.month, props.year)
	end, { props.handleDateActivated, props.day, props.month, props.year })

	local v = props.isHighlighted and not props.isSelected
	local flag = props.bandRadiusTag ~= nil and props.bandRadiusTag ~= ""

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "size-full",
	}, {
		RangeFill = if v
			then React.createElement(View, {
				backgroundStyle = tokens.Color.ActionStandard.Background,
				tag = {
					["size-full"] = true,
					[props.bandRadiusTag] = flag,
				},
				ZIndex = 0,
			})
			else nil,

		Day = React.createElement(CalendarGridDayLabel, {
			bandPosition = if props.isSelected then props.bandPosition else nil,
			bandRadiusTag = if props.isSelected then props.bandRadiusTag else nil,
			bandSize = if props.isSelected then props.bandSize else nil,
			emphasizeText = if props.applyEmphasis then props.isSelectable and not props.isSelected else nil,
			highlight = false,
			isSelectable = props.isSelectable,
			isSelected = props.isSelected,
			LayoutOrder = 1,
			onActivated = onActivated,
			onHoverEnter = onHoverEnter,
			testId = props.testId,
			label = tostring(props.day),
		}),
	})
end

local memo = React.memo(CalendarGridDayCell)

local function CalendarGrid(props)
	local tokens = useTokens()
	local none = tokens.Padding.None
	local ref = React.useRef(nil)

	React.useEffect(function()
		local current = ref.current
		local onHoverLeave = props.onHoverLeave
		if current == nil or onHoverLeave == nil then
			return
		end
		local mouseLeaveConnection = current.MouseLeave:Connect(onHoverLeave)
		return function()
			mouseLeaveConnection:Disconnect()
		end
	end, { props.onHoverLeave })

	local calendarDayConfigs = React.useMemo(function()
		return buildCalendarDayConfigs(props.currViewDate)
	end, { props.currViewDate })

	local dayCellAppearances = React.useMemo(
		function()
			local dayCellAppearances = {}
			for _, calendarDayConfig in calendarDayConfigs do
				local text = `{calendarDayConfig.keyPrefix}-{calendarDayConfig.day}`
				local dateTime = DateTime.fromLocalTime(
					calendarDayConfig.year,
					calendarDayConfig.month,
					calendarDayConfig.day
				)
				dayCellAppearances[text] = getDayCellAppearance(
					dateTime,
					props.localSelectedDateTimes,
					props.highlightDates,
					props.isDateRange,
					props.selectableDateRange
				)
			end
			return dayCellAppearances
		end,
		{
			calendarDayConfigs,
			props.highlightDates,
			props.isDateRange,
			props.localSelectedDateTimes,
			props.selectableDateRange,
		}
	)

	local children = {
		React.createElement("UIGridLayout", {
			CellPadding = UDim2.fromOffset(none, none),
			CellSize = UDim2.fromOffset(
				props.scaledCalendarWidth / DAYS_PER_WEEK,
				props.scaledCalendarWidth / DAYS_PER_WEEK
			),
			FillDirection = Enum.FillDirection.Horizontal,
			FillDirectionMaxCells = DAYS_PER_WEEK,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			key = "layout",
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
	}

	local layoutOrder = 1
	for _, text in DateTimeUtilities.weekdays do
		table.insert(
			children,
			React.createElement(Text, {
				key = text,
				LayoutOrder = layoutOrder,
				tag = "text-body-small text-align-x-center text-align-y-center",
				Text = text,
			})
		)

		layoutOrder += 1
	end

	for _, calendarDayConfig in calendarDayConfigs do
		local text = `{calendarDayConfig.keyPrefix}-{calendarDayConfig.day}`
		local dayCellAppearance = dayCellAppearances[text]
		table.insert(
			children,
			React.createElement(memo, {
				key = text,
				applyEmphasis = calendarDayConfig.applyEmphasis,
				bandPosition = dayCellAppearance.bandPosition,
				bandRadiusTag = dayCellAppearance.bandRadiusTag,
				bandSize = dayCellAppearance.bandSize,
				day = calendarDayConfig.day,
				handleDateActivated = props.handleDateActivated,
				isHighlighted = dayCellAppearance.isHighlighted,
				isSelectable = dayCellAppearance.isSelectable,
				isSelected = dayCellAppearance.isSelected,
				LayoutOrder = calendarDayConfig.LayoutOrder,
				month = calendarDayConfig.month,
				onHoverEnter = props.onHoverEnter,
				testId = `{props.testId}--{calendarDayConfig.keyPrefix}-calendar-day-{calendarDayConfig.day}`,
				year = calendarDayConfig.year,
			})
		)
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		ref = ref,
		Size = props.Size,
		tag = "size-full-0 auto-y",
		testId = `{props.testId}--weekAndDates`,
	}, children)
end

return { CalendarGrid = CalendarGrid }