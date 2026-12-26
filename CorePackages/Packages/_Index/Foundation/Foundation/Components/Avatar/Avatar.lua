local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Image = require(Foundation.Components.Image)
local StatusIndicator = require(Foundation.Components.StatusIndicator)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local mapBindable = require(Foundation.Utility.mapBindable)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local ThumbnailSize = require(Foundation.Enums.ThumbnailSize)
local ThumbnailType = require(Foundation.Enums.ThumbnailType)
local getRbxThumb = require(Foundation.Utility.getRbxThumb)

local useAvatarVariants = require(script.Parent.useAvatarVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local usePresentationContext = require(Foundation.Providers.Style.PresentationContext).usePresentationContext

local AvatarSize = require(Foundation.Enums.AvatarSize)

local UserPresence = require(Foundation.Enums.UserPresence)

local getAvatarSize = require(script.Parent.getAvatarSize)

local v = {
	size = AvatarSize.Medium,
	userPresence = UserPresence.None,
	testId = "--foundation-avatar",
}

local function Avatar(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local presentationContext = usePresentationContext()

	local avatarVariants = useAvatarVariants(
		tokens,
		result.size,
		result.userPresence,
		result.backplateStyle,
		presentationContext.isIconSize
	)
	local avatarSize = getAvatarSize(tokens, result.size, presentationContext.isIconSize)

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = avatarVariants.container.tag,
			ref = ref,
			backgroundStyle = avatarVariants.container.backgroundStyle,
			stroke = avatarVariants.container.stroke,
			Size = UDim2.fromOffset(avatarSize, avatarSize),
		}),
		{
			Image = React.createElement(Image, {
				Image = mapBindable(result.userId, function(p)
					return getRbxThumb(ThumbnailType.AvatarHeadShot, p, ThumbnailSize.Medium, {
						includeProfileFrame = result.includeProfileFrame,
					})
				end),
				tag = avatarVariants.avatar.tag,
				backgroundStyle = result.backgroundStyle,
				testId = `{result.testId}--image`,
			}),
			Indicator = if avatarVariants.statusIndicator.isVisible
				then React.createElement(StatusIndicator, {
					testId = `{result.testId}--status-indicator`,
					variant = avatarVariants.statusIndicator.variant,
					shape = avatarVariants.statusIndicator.shape,
					size = avatarVariants.statusIndicator.size,
					mask = avatarVariants.statusIndicatorMask.mask,
					ZIndex = avatarVariants.statusIndicatorMask.ZIndex,
					AnchorPoint = avatarVariants.statusIndicatorMask.AnchorPoint,
					Position = avatarVariants.statusIndicatorMask.Position,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(Avatar))