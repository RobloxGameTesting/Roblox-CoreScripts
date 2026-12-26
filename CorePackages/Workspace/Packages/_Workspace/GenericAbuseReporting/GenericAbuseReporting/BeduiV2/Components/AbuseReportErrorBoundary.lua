local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local forwardErrorToScriptContext = require(GenericAbuseReporting.BeduiV2.Analytics.forwardErrorToScriptContext)

local AbuseReportErrorBoundary = React.Component:extend("AbuseReportErrorBoundary")

function AbuseReportErrorBoundary:getDerivedStateFromError()
	return { hasError = true }
end
function AbuseReportErrorBoundary:init()
	self.state = { hasError = false }
end

function AbuseReportErrorBoundary:componentDidCatch(p, p2)
	local onError = self.props.onError
	if onError then
		onError(p, p2)
	end

	forwardErrorToScriptContext(p, p2 and p2.componentStack or nil)
end

function AbuseReportErrorBoundary:render()
	local props = self.props
	if self.state.hasError then
		return props.fallback
	end
	return props.children
end

return AbuseReportErrorBoundary