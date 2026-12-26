local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local function VideoProgressBar(props)
	local tokens = useTokens()

	local muted = tokens.DarkMode.Content.Muted
	local emphasis = tokens.Color.Content.Emphasis

	return React.createElement("Frame", {
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Size = props.Size,
		BackgroundColor3 = muted.Color3,
		BackgroundTransparency = muted.Transparency,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),

		ProgressFill = React.createElement("Frame", {
			Size = props.progressBinding:map(function(xScale: number)
				return UDim2.fromScale(xScale, 1)
			end),
			BackgroundColor3 = emphasis.Color3,
			BackgroundTransparency = emphasis.Transparency,
			BorderSizePixel = 0,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		}),
	})
end

return VideoProgressBar