local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local React = require(parent.React)

local ReportAdErrorBoundary = React.Component:extend("ReportAdErrorBoundary")

function ReportAdErrorBoundary:getDerivedStateFromError()
	return { hasError = true }
end
function ReportAdErrorBoundary:init()
	self.state = { hasError = false }
end

function ReportAdErrorBoundary:componentDidCatch()
	self.props.onError()
end

function ReportAdErrorBoundary:render()
	if self.state.hasError then
		return nil
	end
	return self.props.children
end

return ReportAdErrorBoundary