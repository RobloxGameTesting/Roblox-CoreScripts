local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Icon = BuilderIcons.Icon

local DateTimeCalendarViewUtilities = require(script.Parent.Parent.Utilities.DateTimeCalendarViewUtilities)
local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local ButtonVariant = require(Foundation.Enums.ButtonVariant)
local Dropdown = require(Foundation.Components.Dropdown)
local IconButton = require(Foundation.Components.IconButton)
local InputSize = require(Foundation.Enums.InputSize)
local InputVariant = require(Foundation.Enums.InputVariant)
local View = require(Foundation.Components.View)
local useScaledValue = require(Foundation.Utility.useScaledValue)
local useScrollToSelectedRef = require(script.Parent.useScrollToSelectedRef)
local useTextSize = require(Foundation.Utility.useTextSize)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function CalendarHeader(props)
	local viewDate = props.viewDate
	local tokens = useTokens()

	local month = DateTimeUtilities.monthMap[viewDate.month]
	local year = tostring(viewDate.year)
	local textSize = useTextSize(month, tokens.Typography.BodySmall)
	local textSize2 = useTextSize(year, tokens.Typography.BodySmall)
	local scaledValue = useScaledValue(44)
	local maxHeight = useScaledValue(200)
	local offset = if textSize then math.ceil(textSize.X) + scaledValue else 110
	local offset2 = if textSize2 then math.ceil(textSize2.X) + scaledValue else 70

	local items = React.useMemo(function()
		local result = {}
		for id, text in DateTimeUtilities.monthMap do
			table.insert(result, {
				id = id,
				text = text,
			})
		end
		return result
	end, {})

	local items2 = React.useMemo(function()
		local start, limit

		if props.selectableDateRange then
			local localTime = DateTimeUtilities.toLocalTime(props.selectableDateRange.startDate)
			local localTime2 = DateTimeUtilities.toLocalTime(props.selectableDateRange.endDate)
			start = localTime.Year
			limit = localTime2.Year
		else
			start = viewDate.year - 50
			limit = viewDate.year + 50
		end

		local result = {}
		for i = start, limit do
			table.insert(result, {
				id = i,
				text = tostring(i),
			})
		end
		return result
	end, { props.selectableDateRange, viewDate.year })

	local onItemChanged = React.useCallback(function(p)
		local month = tonumber(p)
		if month then
			props.onViewDateChanged({ month = month, year = viewDate.year })
		end
	end, { props.onViewDateChanged, viewDate.year })

	local onItemChanged2 = React.useCallback(function(p)
		local year = tonumber(p)
		if year then
			props.onViewDateChanged({ month = viewDate.month, year = year })
		end
	end, { props.onViewDateChanged, viewDate.month })

	local scrollingFrameRef = useScrollToSelectedRef(items, viewDate.month)
	local scrollingFrameRef2 = useScrollToSelectedRef(items2, viewDate.year)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row align-y-center gap-small size-full-0 auto-y padding-y-small",
	}, {
		PreviousMonthButton = React.createElement(IconButton, {
			icon = Icon.ChevronSmallLeft,
			LayoutOrder = 1,
			onActivated = props.onPreviousMonth,
			size = InputSize.Small,
			testId = `{props.testId}--previous-month-button`,
			variant = ButtonVariant.Utility,
		}),
		MonthYearDropdowns = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "row align-x-center align-y-center grow gap-small auto-y" },
			{
				MonthDropdown = React.createElement(Dropdown.Root, {
					items = items,
					label = "",
					LayoutOrder = 1,
					maxHeight = maxHeight,
					onItemChanged = onItemChanged,
					scrollingFrameRef = scrollingFrameRef,
					size = InputSize.XSmall,
					testId = `{props.testId}--month-dropdown`,
					value = viewDate.month,
					variant = InputVariant.Utility,
					width = UDim.new(0, offset),
				}),
				YearDropdown = React.createElement(Dropdown.Root, {
					items = items2,
					label = "",
					LayoutOrder = 2,
					maxHeight = maxHeight,
					onItemChanged = onItemChanged2,
					scrollingFrameRef = scrollingFrameRef2,
					size = InputSize.XSmall,
					testId = `{props.testId}--year-dropdown`,
					value = viewDate.year,
					variant = InputVariant.Utility,
					width = UDim.new(0, offset2),
				}),
			}
		),
		NextMonthButton = React.createElement(IconButton, {
			icon = Icon.ChevronSmallRight,
			LayoutOrder = 3,
			onActivated = props.onNextMonth,
			size = InputSize.Small,
			testId = `{props.testId}--next-month-button`,
			variant = ButtonVariant.Utility,
		}),
	})
end

return CalendarHeader