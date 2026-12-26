local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.1, 1),
	NumberSequenceKeypoint.new(0.9, 1),
	NumberSequenceKeypoint.new(1, 0),
})

local numberSequence2 = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.6, 1),
	NumberSequenceKeypoint.new(0.85, 0.15),
	NumberSequenceKeypoint.new(1, 0),
})

local function Gradient(props)
	local tokens = useTokens()

	return React.createElement("Frame", {
		BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		ZIndex = 1,
	}, {
		UIGradient = React.createElement("UIGradient", {
			Rotation = props.Rotation,
			Transparency = props.Transparency,
		}),
	})
end

local function BackgroundHighlight(props)
	return React.createElement("Frame", {
		Size = UDim2.fromScale(1.2, 1.2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = props.highlightColor.Transparency,
		BackgroundColor3 = props.highlightColor.Color3,
		BorderSizePixel = 0,

		ZIndex = props.ZIndex or 0,
	}, {
		TriangleGradientBottom = React.createElement(Gradient, {
			Rotation = 90,
			Transparency = numberSequence2,
		}),
		TriangleGradientLeft = React.createElement(Gradient, {
			Rotation = 210,
			Transparency = numberSequence2,
		}),
		TriangleGradientRight = React.createElement(Gradient, {
			Rotation = 330,
			Transparency = numberSequence2,
		}),
		EdgeGradientHorizontal = React.createElement(Gradient, {
			Rotation = 0,
			Transparency = numberSequence,
		}),
		EdgeGradientVertical = React.createElement(Gradient, {
			Rotation = 90,
			Transparency = numberSequence,
		}),
	})
end

return BackgroundHighlight