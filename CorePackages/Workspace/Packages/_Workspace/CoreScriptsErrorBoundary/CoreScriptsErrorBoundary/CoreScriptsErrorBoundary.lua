local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local LoggingProtocol = require(parent2.LoggingProtocol)

local ReactTreeCrashedConfig = require(parent.ReactTreeCrashedConfig)
local reportCaughtError = require(parent.reportCaughtError)

local CoreScriptsErrorBoundary = React.Component:extend("CoreScriptsErrorBoundary")

function CoreScriptsErrorBoundary:getDerivedStateFromError()
	return { hasError = true }
end
function CoreScriptsErrorBoundary:init()
	self.state = { hasError = false }
end

function CoreScriptsErrorBoundary:componentDidCatch(p, p2)
	local props = self.props
	LoggingProtocol.default:logRobloxTelemetryCounter(ReactTreeCrashedConfig, 1, {
		surface = props.surface,
	})

	reportCaughtError(p, {
		surface = props.surface,
		componentStack = p2 and p2.componentStack or nil,
	})
end

function CoreScriptsErrorBoundary:render()
	if self.state.hasError then
		return nil
	end
	return self.props.children
end

return CoreScriptsErrorBoundary