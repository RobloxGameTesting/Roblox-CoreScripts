local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Radius = Foundation.Enums.Radius
local usePulseBinding = Foundation.Hooks.usePulseBinding
local useTokens = Foundation.Hooks.useTokens
local withCommonProps = Foundation.Utility.withCommonProps
local withDefaults = Foundation.Utility.withDefaults

local function lerp(transparency: number, p: number, t: number): number -- 1 equivalent call inferred from this helper
	return (1 - t) * transparency + p * t
end

local v = {
	radius = Radius.None,
	Size = UDim2.fromScale(1, 1),
	testId = "--foundation-skeleton",
}

local function ItemCardThumbnailSkeleton(p, ref)
	local result = withDefaults(p, v)
	local pulseBinding = usePulseBinding(2)
	local tokens = useTokens()

	local udim = if result.radius ~= Radius.None then UDim.new(0, tokens.Radius[result.radius]) else nil

	return React.createElement(
		View,
		withCommonProps(result, {
			cornerRadius = udim,
			backgroundStyle = pulseBinding:map(function(t: number)
				return {
					Color3 = tokens.Color.Shift.Shift_300.Color3,
					Transparency = lerp( -- inferred equivalent call
						tokens.Color.Extended.White.White_10.Transparency,
						tokens.Color.Extended.White.White_10.Transparency - 0.1,
						t
					),
				}
			end),

			Size = result.Size,
			ref = ref,
		})
	)
end

return React.memo(React.forwardRef(ItemCardThumbnailSkeleton))