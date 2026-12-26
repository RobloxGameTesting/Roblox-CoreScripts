local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useTokens = Foundation.Hooks.useTokens

local function BugReporterInExpBackdrop(props)
	local tokens = useTokens()

	return React.createElement("Frame", {
		BackgroundColor3 = tokens.Color.Common.Backdrop.Color3,
		BackgroundTransparency = tokens.Color.Common.Backdrop.Transparency,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Selectable = false,
		Active = true,
	}, props.children)
end

return BugReporterInExpBackdrop