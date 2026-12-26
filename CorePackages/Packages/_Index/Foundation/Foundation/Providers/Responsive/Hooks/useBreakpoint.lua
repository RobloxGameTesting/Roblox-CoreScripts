local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local usePrevious = ReactUtils.usePrevious
local Wrappers = require(Foundation.Utility.Wrappers)
local Instance = Wrappers.Instance

local Breakpoint = require(Foundation.Enums.Breakpoint)
local Constants = require(Foundation.Constants)
local ResponsiveContext = require(Foundation.Providers.Responsive.ResponsiveContext)
local useResponsive = require(Foundation.Providers.Responsive.useResponsive)
local withDefaults = require(Foundation.Utility.withDefaults)

local function calculateBreakpointFromWidth(breakpoint, x: number) -- 1 equivalent call inferred from this helper
	local breakpointFromWidth = breakpoint.order[#breakpoint.order]

	for _, v in breakpoint.order do
		if x <= breakpoint.widths[v] then
			breakpointFromWidth = v
			break
		end
	end

	return breakpointFromWidth
end

local function getBreakpointIndex(breakpoint, key) -- 2 equivalent calls inferred from this helper
	return Dash.findIndex(breakpoint.order, function(key2)
		return key2 == key
	end)
end

local function shouldChangeBreakpoint(breakpoint, x: number, breakpointFromWidth, previous): boolean -- 1 equivalent call inferred from this helper
	if not previous then
		return true
	end

	if breakpointFromWidth == previous then
		return false
	end

	if getBreakpointIndex(breakpoint, previous) < getBreakpointIndex(breakpoint, breakpointFromWidth) then -- inferred equivalent call
		local width = breakpoint.widths[previous]
		return x > width + 5
	end
	local width = breakpoint.widths[breakpointFromWidth]
	return x < width - 5
end

local function useBreakpoint(guiObject, options)
	local result = withDefaults(options or {}, { throttleTime = Constants.DEFAULT_DELAY_TIME })

	local breakpoint = useResponsive().config.breakpoint

	local state, setState = React.useState(Vector2.zero)
	local breakpointFromWidth = calculateBreakpointFromWidth(breakpoint, state.X) -- inferred equivalent call

	local state2, setState2 = React.useState(breakpointFromWidth)
	local previous = usePrevious(state2)

	local throttle = React.useMemo(function()
		return Dash.throttle(setState, result.throttleTime, { leading = true, trailing = true })
	end, { result.throttleTime })

	React.useEffect(function()
		local connection

		if guiObject then
			connection = Instance.GetPropertyChangedSignal(guiObject, "AbsoluteSize"):Connect(function()
				throttle(guiObject.AbsoluteSize)
			end)
			setState(guiObject.AbsoluteSize)
		end

		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, { guiObject })

	React.useEffect(function()
		if shouldChangeBreakpoint(breakpoint, state.X, breakpointFromWidth, previous) then -- inferred equivalent call
			setState2(breakpointFromWidth)
		end
	end, { breakpoint, state.X, breakpointFromWidth, previous })

	return state2, state
end

return useBreakpoint