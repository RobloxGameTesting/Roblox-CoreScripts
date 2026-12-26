local UserTile = script:FindFirstAncestor("UserTile")
local parent = UserTile.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UserLib = require(parent.UserLib)
local useTokens = Foundation.Hooks.useTokens
local UserPresence = Foundation.Enums.UserPresence
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant
local Icon = Foundation.Icon
local Image = Foundation.Image
local View = Foundation.View

local getStandardSizeAvatarHeadShotRbxthumb = UserLib.Utils.getStandardSizeAvatarHeadShotRbxthumb
local FFlagUserTileShowShimmerWhenLoading = require(UserTile.Flags.FFlagUserTileShowShimmerWhenLoading)

local function Avatar(props)
	local includeProfileFrame = props.includeProfileFrame ~= false
	local image
	if FFlagUserTileShowShimmerWhenLoading and props.avatarThumbnailUrl then
		image = props.avatarThumbnailUrl
	else
		image = getStandardSizeAvatarHeadShotRbxthumb(props.userId, includeProfileFrame)
	end
	local tokens = useTokens()

	local shift_ = if props.hover then tokens.Color.Shift.Shift_400 else tokens.Color.Shift.Shift_300

	return React.createElement(View, {
		tag = "aspect-1-1 position-center-center anchor-center-center size-full-full",
		ZIndex = props.ZIndex,
		LayoutOrder = props.layoutOrder,
	}, {
		Backplate = if props.backplateStyle
			then React.createElement(View, {
				backgroundStyle = props.backplateStyle,
				tag = "position-center-center anchor-center-center radius-circle",
				Size = UDim2.new(1, 14, 1, 14),
				ZIndex = 0,
			})
			else nil,

		AvatarThumbnail = React.createElement(
			View,
			{ tag = "size-full position-center-center anchor-center-center" },
			{
				AvatarImage = React.createElement(Image, {
					LayoutOrder = 1,
					backgroundStyle = shift_,
					tag = "size-full aspect-1-1 radius-circle align-x-center align-y-center row position-center-center anchor-center-center",
					Image = image,
					ZIndex = 3,
				}),
				GradientOverlay = if props.overlayIcon
					then React.createElement(View, {
						backgroundStyle = tokens.Color.Surface.Surface_0,
						tag = "position-center-center anchor-center-center size-full aspect-1-1 radius-circle",
						ZIndex = 4,
					}, {
						Gradient = React.createElement("UIGradient", {
							Rotation = 90,
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 1),
								NumberSequenceKeypoint.new(0.6027, 1),
								NumberSequenceKeypoint.new(0.7682, 0.53),
								NumberSequenceKeypoint.new(1, 0),
							}),
						}),
						OverlayIconContainer = React.createElement(
							View,
							{
								tag = "position-bottom-center anchor-bottom-center auto-xy padding-bottom-medium",
								ZIndex = 5,
							},
							{
								OverlayIcon = React.createElement(Icon, {
									name = props.overlayIcon,
									variant = IconVariant.Filled,
									size = IconSize.Medium,
									style = tokens.Color.Content.Emphasis,
									ZIndex = 5,
								}),
							}
						),
					})
					else nil,
			}
		),

		Icon = if props.userPresenceType == UserPresence.Active or props.userPresenceType == UserPresence.InExperience
			then React.createElement(Image, {
				tag = "bg-surface-100 radius-circle auto-xy position-absolute",
				Image = "component_assets/circle_16",
				Size = UDim2.new(0.125, 4, 0.125, 4),

				Position = UDim2.new(0.8536, tokens.Stroke.Thicker, 0.8536, tokens.Stroke.Thicker),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = 5,
				stroke = {
					Thickness = tokens.Stroke.Thicker,
					Color = tokens.Color.Surface.Surface_100.Color3,
				},
				imageStyle = tokens.Color.System.Success,
			})
			else nil,
	})
end

return Avatar