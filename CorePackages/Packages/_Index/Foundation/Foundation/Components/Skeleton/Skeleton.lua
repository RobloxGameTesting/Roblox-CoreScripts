local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local useClock = ReactUtils.useClock

local Components = Foundation.Components
local Types = require(Components.Types)
local View = require(Components.View)

local Radius = require(Foundation.Enums.Radius)

local usePreferences = require(Foundation.Providers.Preferences.usePreferences)
local usePulseBinding = require(Foundation.Utility.usePulseBinding)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local lerp = require(Foundation.Utility.lerp)

local v = {
	radius = Radius.None,
	Size = UDim2.fromScale(1, 1),
	testId = "--foundation-skeleton",
}

local function Skeleton(p, ref)
	local result = withDefaults(p, v)
	local clock = useClock()
	local pulseBinding = usePulseBinding(2)
	local tokens = useTokens()
	local preferences = usePreferences()

	local udim = if result.radius ~= Radius.None then UDim.new(0, tokens.Radius[result.radius]) else nil
	local shimmer = tokens.Color.Common.Shimmer

	return React.createElement(
		View,
		withCommonProps(result, {
			cornerRadius = udim,
			backgroundStyle = if preferences.reducedMotion
				then pulseBinding:map(function(value: number)
					local transparency = shimmer.Transparency
					return {
						Color3 = shimmer.Color3,
						Transparency = lerp(transparency, transparency - 0.1, value),
					}
				end)
				else tokens.Color.Extended.White.White_100,
			Size = result.Size,
			ref = ref,
		}),
		{
			Gradient = if not preferences.reducedMotion
				then React.createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, shimmer.Color3),
						ColorSequenceKeypoint.new(0.5, tokens.Color.Extended.White.White_30.Color3),
						ColorSequenceKeypoint.new(1, shimmer.Color3),
					}),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, shimmer.Transparency),
						NumberSequenceKeypoint.new(0.5, tokens.Color.Extended.White.White_30.Transparency),
						NumberSequenceKeypoint.new(1, shimmer.Transparency),
					}),
					Offset = clock:map(function(value: number)
						return Vector2.new(value * 2 % 3 - 1.5, 0)
					end),
					Rotation = 15,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(Skeleton))