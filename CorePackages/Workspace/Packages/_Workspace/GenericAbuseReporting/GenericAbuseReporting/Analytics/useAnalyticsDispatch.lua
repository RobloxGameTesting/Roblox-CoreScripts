local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local React = require(parent.React)
local AnalyticsDispatchContext = require(script.Parent.AnalyticsDispatchContext)

local function useAnalyticsDispatch()
	local analyticsDispatch = React.useContext(AnalyticsDispatchContext)
	return analyticsDispatch
end

return useAnalyticsDispatch