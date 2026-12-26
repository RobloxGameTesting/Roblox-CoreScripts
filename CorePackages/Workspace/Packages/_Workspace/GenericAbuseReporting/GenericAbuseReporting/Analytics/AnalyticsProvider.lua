local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local submitAnalytics = require(script.Parent.submitAnalytics)
local AnalyticsSubmitContext = require(script.Parent.AnalyticsSubmitContext)
local AnalyticsStateContext = require(script.Parent.AnalyticsStateContext)
local AnalyticsDispatchContext = require(script.Parent.AnalyticsDispatchContext)
local AnalyticsReducer = require(script.Parent.AnalyticsReducer)

local function AnalyticsProvider(props)
	local value, value2 = React.useReducer(AnalyticsReducer.reducer, AnalyticsReducer.initialState)

	local value3 = React.useCallback(function(p)
		local v = if props.onBeforeSubmitAnalytics then props.onBeforeSubmitAnalytics(value) else value

		if v then
			if props.onSubmitAnalytics then
				props.onSubmitAnalytics(v, p)
			else
				submitAnalytics(v, p)
			end
		end
	end, { value, props.onBeforeSubmitAnalytics, props.onSubmitAnalytics })

	return React.createElement(AnalyticsSubmitContext.Provider, { value = value3 }, {
		stateProvider = React.createElement(AnalyticsStateContext.Provider, { value = value }, {
			dispatchProvider = React.createElement(
				AnalyticsDispatchContext.Provider,
				{ value = value2 },
				props.children
			),
		}),
	})
end

return AnalyticsProvider