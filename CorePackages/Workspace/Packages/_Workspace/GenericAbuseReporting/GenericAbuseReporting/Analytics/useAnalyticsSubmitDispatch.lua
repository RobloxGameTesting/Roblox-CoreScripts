local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local React = require(parent.React)
local AnalyticsSubmitContext = require(script.Parent.AnalyticsSubmitContext)

local function useAnalyticsDispatch()
	local analyticsSubmit = React.useContext(AnalyticsSubmitContext)
	return analyticsSubmit
end

return useAnalyticsDispatch