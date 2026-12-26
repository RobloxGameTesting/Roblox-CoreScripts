local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Avatar = require(Foundation.Components.Avatar)
local InputSize = require(Foundation.Enums.InputSize)

local InternalAvatarGroup = require(Foundation.Components.InternalAvatarGroup)
local Types = require(Foundation.Components.Types)
local UserPresence = require(Foundation.Enums.UserPresence)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local AvatarGroupType = require(Foundation.Enums.AvatarGroupType)

local usePresentationContext = require(Foundation.Providers.Style.PresentationContext).usePresentationContext

local getAvatarSize = require(Foundation.Components.Avatar.getAvatarSize)

local v = {
	type = AvatarGroupType.Spread,
	max = math.huge,
	size = InputSize.Medium,
	testId = "--foundation-avatar-group",
}

local function AvatarGroup(p, ref)
	local result = withDefaults(p, v)
	local presentationContext = usePresentationContext()
	local tokens = useTokens()
	local size = result.size

	local gap
	if result.type == AvatarGroupType.Spread then
		gap = tokens.Size.Size_200
	elseif presentationContext.isIconSize then
		gap = if size == InputSize.Large or size == InputSize.Medium then -tokens.Size.Size_50 else -tokens.Size.Size_0
	elseif size == InputSize.XSmall then
		gap = -tokens.Size.Size_50
	else
		gap = -tokens.Size.Size_100
	end

	local avatarSize = getAvatarSize(tokens, size, presentationContext.isIconSize)
	local backplateStyle = result.backplateStyle or tokens.Color.Surface.Surface_0
	local renderAvatar = React.useCallback(
		function(p, props)
			local userPresence
			local userId

			if typeof(p) == "table" then
				userPresence = p.userPresence
				userId = p.userId
			else
				userId = p
			end

			return React.createElement(Avatar, {
				userId = userId,
				key = props.key,
				backgroundStyle = props.backgroundStyle,
				backplateStyle = props.backplateStyle,
				size = result.size,
				userPresence = userPresence,
				LayoutOrder = props.LayoutOrder,
				Position = props.Position,
				ZIndex = props.ZIndex,
				testId = props.testId,
			})
		end,
		{ result.size }
	)

	return (React.createElement(
		InternalAvatarGroup,
		withCommonProps(result, {
			ref = ref,
			type = result.type,
			max = result.max,
			resolvedSize = avatarSize,
			isEllipsedOverflow = size == InputSize.XSmall or presentationContext.isIconSize and size == InputSize.Small,
			gap = gap,
			backplateStyle = backplateStyle,
			avatars = result.avatars,
			renderAvatar = renderAvatar,
		})
	))
end

return React.memo(React.forwardRef(AvatarGroup))