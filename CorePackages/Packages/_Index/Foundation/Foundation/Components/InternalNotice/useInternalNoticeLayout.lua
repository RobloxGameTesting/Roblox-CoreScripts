local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Breakpoint = require(Foundation.Enums.Breakpoint)
local BreakpointConfig = require(Foundation.Utility.Responsive.BreakpointConfig)
local Types = require(Foundation.Components.Types)
local useAbsoluteSize = require(Foundation.Utility.useAbsoluteSize)

local width = BreakpointConfig.widths[Breakpoint.XSmall]

local function useInternalNoticeLayout(callback)
	local absoluteSize, onNoticeAbsoluteSizeChanged = useAbsoluteSize(callback)

	local state, setState = React.useState(0)
	local callback2 = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})

	local state2, setState2 = React.useState(0)
	local onStackedColumnAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.X)
	end, {})

	local flag = absoluteSize.X > 0 and absoluteSize.X <= width
	local v = absoluteSize.X * 0.30000000000000004
	local flag2 = v > 0 and v < state
	local isStacked = flag or flag2
	local measureInlineLink = if not isStacked then callback2 else nil

	local stackedLinkConstraint
	if isStacked and state2 > 0 then
		stackedLinkConstraint = { MaxSize = Vector2.new(state2, math.huge) }
	end

	return {
		isStacked = isStacked,
		onNoticeAbsoluteSizeChanged = onNoticeAbsoluteSizeChanged,
		onStackedColumnAbsoluteSizeChanged = onStackedColumnAbsoluteSizeChanged,
		measureInlineLink = measureInlineLink,
		stackedLinkConstraint = stackedLinkConstraint,
	}
end

return useInternalNoticeLayout