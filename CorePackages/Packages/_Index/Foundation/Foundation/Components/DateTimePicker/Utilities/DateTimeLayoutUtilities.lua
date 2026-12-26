local Foundation = script:FindFirstAncestor("Foundation")

local DateTimeCalendarConstants = require(script.Parent.DateTimeCalendarConstants)
local Tokens = require(Foundation.Providers.Style.Tokens)

local DAYS_PER_WEEK = DateTimeCalendarConstants.DAYS_PER_WEEK

local function computeSingleWithTimeLayout(p: number, p2: number, props, p3: number)
	local large = props.Padding.Large
	local gridHeight = p3 * (p / DAYS_PER_WEEK)
	local sum = props.Size.Size_800 + 2 * props.Padding.Small
	local bodyHeight = 2 * large + sum + props.Gap.Small + gridHeight

	local calendarColumnWidth = p + 2 * large
	local timeListColumnWidth = p2 + 2 * large

	return {
		bodyHeight = bodyHeight,
		calendarColumnWidth = calendarColumnWidth,
		contentWidth = calendarColumnWidth + props.Stroke.Standard + timeListColumnWidth,
		gridHeight = gridHeight,
		timeListColumnWidth = timeListColumnWidth,
		timeListHeight = bodyHeight - 2 * large,
	}
end

return {
	CALENDAR_WIDTH = 272,
	PANE_WIDTH = 280,
	TIME_LIST_WIDTH = 132,
	computeSingleWithTimeLayout = computeSingleWithTimeLayout,
}