local UserTile = script:FindFirstAncestor("UserTile")
local parent = UserTile.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UserLib = require(parent.UserLib)

local Image = Foundation.Image
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local useCumulativeBackground = Foundation.Hooks.useCumulativeBackground
local UserPresence = Foundation.Enums.UserPresence
local getStandardSizeAvatarHeadShotRbxthumb = UserLib.Utils.getStandardSizeAvatarHeadShotRbxthumb

local function AvatarPile(props)
	local tokens = useTokens()
	local standardSizeAvatarHeadShotRbxthumb = getStandardSizeAvatarHeadShotRbxthumb(props.primaryUserId)
	local standardSizeAvatarHeadShotRbxthumb2 = getStandardSizeAvatarHeadShotRbxthumb(props.secondUserId)

	local shift_ = if props.hover then tokens.Color.Shift.Shift_400 else tokens.Color.Shift.Shift_300

	local backgroundStyle = useCumulativeBackground(
		props.altSurfaceBackground or tokens.Color.Surface.Surface_0,
		shift_
	)

	return React.createElement(View, {
		tag = "aspect-1-1 position-center-center anchor-center-center size-full-full",
		ZIndex = props.ZIndex,
		LayoutOrder = props.layoutOrder,
	}, {
		AvatarImage1 = React.createElement(Image, {
			LayoutOrder = 1,
			backgroundStyle = backgroundStyle,
			tag = {
				["aspect-1-1 radius-circle row position-bottom-left anchor-bottom-left"] = true,
			},
			Size = UDim2.fromScale(0.7, 0.7),
			Image = standardSizeAvatarHeadShotRbxthumb,
			ZIndex = 2,
		}),
		AvatarImage2 = React.createElement(Image, {
			LayoutOrder = 2,
			backgroundStyle = backgroundStyle,
			tag = { ["aspect-1-1 radius-circle row position-top-right anchor-top-right"] = true },
			Size = UDim2.fromScale(0.7, 0.7),
			Image = standardSizeAvatarHeadShotRbxthumb2,
			ZIndex = 1,
		}),
		Icon = if props.userPresenceType == UserPresence.Active or props.userPresenceType == UserPresence.InExperience
			then React.createElement(Image, {
				tag = "bg-surface-100 radius-circle auto-xy position-absolute",
				Image = "component_assets/circle_16",
				Size = UDim2.new(0.125, 4, 0.125, 4),
				Position = UDim2.new(0.8536, tokens.Stroke.Thicker, 0.8536, tokens.Stroke.Thicker),
				AnchorPoint = Vector2.new(0.5, 0.5),
				stroke = {
					Thickness = tokens.Stroke.Thicker,
					Color = tokens.Color.Surface.Surface_100.Color3,
				},
				imageStyle = tokens.Color.System.Success,
			})
			else nil,
	})
end

return AvatarPile