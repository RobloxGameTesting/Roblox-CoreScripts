local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local AvatarIcon = require(Foundation.Components.AvatarIcon)
local InternalAvatarGroup = require(Foundation.Components.InternalAvatarGroup)
local Types = require(Foundation.Components.Types)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local AvatarIconSize = require(Foundation.Enums.AvatarIconSize)

local AvatarGroupType = require(Foundation.Enums.AvatarGroupType)

local useAvatarIconVariants = require(Foundation.Components.AvatarIcon.useAvatarIconVariants)

local function renderAvatarIcon(userId, props, size)
	return React.createElement(AvatarIcon, {
		userId = userId,
		key = props.key,
		backgroundStyle = props.backgroundStyle,
		backplateStyle = props.backplateStyle,
		size = size,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		ZIndex = props.ZIndex,
		testId = props.testId,
	})
end

local v = {
	type = AvatarGroupType.Spread,
	max = math.huge,
	size = AvatarIconSize.Medium,
	testId = "--foundation-avatar-icon-group",
}

local function AvatarIconGroup(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()

	local avatarIconVariants = useAvatarIconVariants(tokens, result.size)
	local size = avatarIconVariants.container.size

	local size2 = result.size
	local gap
	if result.type == AvatarGroupType.Spread then
		gap = tokens.Size.Size_200
	elseif size2 == AvatarIconSize.Large or size2 == AvatarIconSize.Medium then
		gap = -tokens.Size.Size_50
	else
		gap = -tokens.Size.Size_0
	end

	return React.createElement(
		InternalAvatarGroup,
		withCommonProps(result, {
			ref = ref,
			type = result.type,
			max = result.max,
			resolvedSize = size,
			gap = gap,
			isEllipsedOverflow = true,
			backplateStyle = result.backplateStyle,
			avatars = result.avatars,
			renderAvatar = function(userId, data)
				return renderAvatarIcon(userId, data, result.size)
			end,
		})
	)
end

return React.memo(React.forwardRef(AvatarIconGroup))