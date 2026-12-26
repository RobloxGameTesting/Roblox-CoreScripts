local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Image = require(Foundation.Components.Image)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local mapBindable = require(Foundation.Utility.mapBindable)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local ThumbnailSize = require(Foundation.Enums.ThumbnailSize)
local ThumbnailType = require(Foundation.Enums.ThumbnailType)
local getRbxThumb = require(Foundation.Utility.getRbxThumb)

local AvatarIconSize = require(Foundation.Enums.AvatarIconSize)

local useAvatarIconVariants = require(script.Parent.useAvatarIconVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local v = {
	size = AvatarIconSize.Medium,
	testId = "--foundation-avatar-icon",
}

local function AvatarIcon(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()

	local avatarIconVariants = useAvatarIconVariants(tokens, result.size, result.backplateStyle)

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = avatarIconVariants.container.tag,
			ref = ref,
			stroke = avatarIconVariants.container.stroke,
			backgroundStyle = result.backplateStyle,
			Size = UDim2.fromOffset(avatarIconVariants.container.size, avatarIconVariants.container.size),
		}),
		{
			Image = React.createElement(Image, {
				Image = mapBindable(result.userId, function(p)
					return getRbxThumb(ThumbnailType.AvatarHeadShot, p, ThumbnailSize.Medium)
				end),
				tag = avatarIconVariants.avatar.tag,
				backgroundStyle = result.backgroundStyle,
			}),
		}
	)
end

return React.memo(React.forwardRef(AvatarIcon))