local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)

local Image = Foundation.Image
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens

local function RadialProgressBar(props)
	local tokens = useTokens()
	local background = tokens.Color.ActionSubtle.Background
	local foreground = tokens.Color.ActionSubtle.Foreground

	local numberSequence = NumberSequence.new({
		NumberSequenceKeypoint.new(0, foreground.Transparency),
		NumberSequenceKeypoint.new(0.4999, foreground.Transparency),
		NumberSequenceKeypoint.new(0.5, background.Transparency),
		NumberSequenceKeypoint.new(1, background.Transparency),
	})

	local colorSequence = ColorSequence.new({
		ColorSequenceKeypoint.new(0, foreground.Color3),
		ColorSequenceKeypoint.new(0.4999, foreground.Color3),
		ColorSequenceKeypoint.new(0.5, background.Color3),
		ColorSequenceKeypoint.new(1, background.Color3),
	})

	return React.createElement(
		View,
		{ BackgroundTransparency = 1, tag = "anchor-center-center bg-action-subtle position-center-center size-full" },
		{
			LeftGradient = React.createElement(View, {
				Size = UDim2.fromScale(0.5, 1),
				tag = "bg-action-subtle clip",
			}, {
				Image = React.createElement(Image, {
					Image = "rbxasset://textures/ui/Controls/RadialFill.png",
					Size = UDim2.fromScale(2, 1),
				}, {
					Gradient = React.createElement("UIGradient", {
						Transparency = numberSequence,
						Color = colorSequence,
						Rotation = props.progress:map(function(value: number)
							return math.clamp(value * 360, 180, 360)
						end),
					}),
				}),
			}),

			RightGradient = React.createElement(View, {
				Size = UDim2.fromScale(0.5, 1),
				tag = "bg-action-subtle clip position-top-center",
			}, {
				Image = React.createElement(Image, {
					Image = "rbxasset://textures/ui/Controls/RadialFill.png",
					Size = UDim2.fromScale(2, 1),
					Position = UDim2.fromScale(-1, 0),
				}, {
					Gradient = React.createElement("UIGradient", {
						Transparency = numberSequence,
						Color = colorSequence,
						Rotation = props.progress:map(function(value: number)
							return math.clamp(value * 360, 0, 180)
						end),
					}),
				}),
			}),
		}
	)
end

return React.memo(React.forwardRef(RadialProgressBar))