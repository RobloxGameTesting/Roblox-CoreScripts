local AdPlayer = script:FindFirstAncestor("AdPlayer")
local parent = AdPlayer.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local function LinearProgressComponent(props)
	local tokens = useTokens()

	return React.createElement("Frame", {
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Size = props.Size,
		ZIndex = props.ZIndex,

		BackgroundColor3 = tokens.Color.Extended.White.White_30.Color3,
		BackgroundTransparency = tokens.Color.Extended.White.White_30.Transparency,
		BorderSizePixel = 0,
	}, {
		progressFill = React.createElement("Frame", {
			BorderSizePixel = 0,
			Size = props.alpha:map(function(xScale)
				return UDim2.fromScale(xScale, 1)
			end),
			BackgroundColor3 = tokens.Color.Extended.White.White_100.Color3,
		}),
	})
end

return LinearProgressComponent