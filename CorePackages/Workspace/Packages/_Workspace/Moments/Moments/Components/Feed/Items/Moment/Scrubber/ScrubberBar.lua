local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local MomentsCommon = require(parent.MomentsCommon)
local ReactOtter = require(parent.ReactOtter)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function Scrubber(props)
	local tokens = useTokens()

	local isHovering = props.isHovering or props.isPressed

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)
	React.useEffect(function()
		fn(ReactOtter.ease(if isHovering then 1 else 0, {
			duration = if isHovering then 0.12 else 0.08,
			easingStyle = Enum.EasingStyle.Quad,
		}))
	end, { isHovering })

	local backgroundStyle = animatedBinding:map(function(value: number)
		return {
			Color3 = MomentsCommon.Utils.Oklab.lerp(
				tokens.Color.System.Neutral.Color3,
				tokens.Color.System.Emphasis.Color3,
				value
			),
			Transparency = math.lerp(
				tokens.Color.System.Neutral.Transparency,
				tokens.Color.System.Emphasis.Transparency,
				value
			),
		}
	end)

	local size = animatedBinding:map(function(value: number): UDim2
		local yOffset = math.lerp(tokens.Size.Size_100, tokens.Size.Size_150, value)
		return UDim2.new(1, 0, 0, yOffset)
	end)

	local animatedBindingSize = animatedBinding:map(function(value: number): UDim2
		local v = math.lerp(0, tokens.Size.Size_300, value)
		return UDim2.fromOffset(v, v)
	end)

	return React.createElement(View, {
		tag = "position-center-center anchor-center-center radius-circle bg-shift-100",
		Size = size,
	}, {
		ProgressSegment = React.createElement(View, {
			tag = "radius-circle clip",
			Size = props.progressRatio:map(function(xScale: number)
				return UDim2.fromScale(xScale, 1)
			end),
			backgroundStyle = backgroundStyle,
		}, {
			EndCap = React.createElement(View, {
				tag = "position-center-right anchor-center-right size-250-full",
				backgroundStyle = backgroundStyle,
			}),
		}),

		Handle = React.createElement(View, {
			tag = "anchor-center-center radius-circle bg-contrast",
			Size = animatedBindingSize,
			Position = props.progressRatio:map(function(xScale: number)
				return UDim2.fromScale(xScale, 0.5)
			end),
			ZIndex = 2,
		}),
	})
end

return React.memo(Scrubber)