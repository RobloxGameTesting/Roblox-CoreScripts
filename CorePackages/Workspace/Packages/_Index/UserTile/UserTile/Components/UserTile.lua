local userTile = script:FindFirstAncestor("UserTile")
local parent = userTile.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local TitleStack = require(userTile.Components.TitleStack)
local Avatar = require(userTile.Components.Avatar)
local AvatarPile = require(userTile.Components.AvatarPile)
local View = Foundation.View
local ControlState = Foundation.Enums.ControlState
local Enums = Foundation.Enums

local LayoutMode = require(script.Parent.Parent.Enums.LayoutMode)

local FFlagUserTileShowShimmerWhenLoading = require(userTile.Flags.FFlagUserTileShowShimmerWhenLoading)
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local FFlagUserTileShowBadges = require(parent.SharedFlags).FFlagUserTileShowBadges
local FFlagSocialCarouselInGamePlayIcon = require(parent.SharedFlags).FFlagSocialCarouselInGamePlayIcon
local FFlagUserTileTitleStackAddExtraInfo = require(parent.SharedFlags).FFlagUserTileTitleStackAddExtraInfo
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled
local FFlagUserListXSmallRow = require(parent.SharedFlags).FFlagUserListXSmallRow

local FFlagProfilePlatformUniformIdentityBadgeSize = require(parent.SharedFlags).FFlagProfilePlatformUniformIdentityBadgeSize

local function UserTile(props)
	local hover, setHover = React.useState(false)
	local hasOnActivated = props.onActivated ~= nil

	local showInsignia = FFlagTrustedFriendStarEnabled and props.showInsignia == true
	local onStateChanged = React.useCallback(function(p)
		setHover(hasOnActivated and (p == ControlState.Hover or p == ControlState.Pressed))
		if props.onStateChanged then
			props.onStateChanged(p)
		end
	end, { props.onActivated, props.onStateChanged })

	return React.createElement(View, {
		tag = {
			["size-full"] = true,
			["col align-x-center gap-small"] = props.layoutMode == LayoutMode.compact,
			["row align-y-center gap-medium"] = props.layoutMode == LayoutMode.wide,
		},
		selection = { Selectable = props.selectable },
		onStateChanged = onStateChanged,
		onActivated = props.onActivated,
		stateLayer = { affordance = Enums.StateLayerAffordance.None },
		ref = if FFlagSocialCarouselInGamePlayIcon then props.buttonRef else nil,
	}, {
		AvatarThumbnail = React.createElement(View, {
			tag = "size-full aspect-1-1",
			Size = props.avatarSize,
			LayoutOrder = 1,
			Visible = if FFlagUserListXSmallRow and props.hideAvatar then false else nil,
		}, {
			AvatarComponent = if FFlagUserListXSmallRow and props.hideAvatar then nil
				elseif props.facePileSecondUserId then React.createElement(AvatarPile, {
					layoutOrder = 1,
					primaryUserId = props.userId,
					secondUserId = props.facePileSecondUserId,
					userPresenceType = props.userPresenceType,
					ZIndex = 2,
					hover = hover,
				})
				else React.createElement(Avatar, {
					avatarThumbnailUrl = if FFlagUserTileShowShimmerWhenLoading then props.avatarThumbnailUrl else nil,
					layoutOrder = 1,
					userId = props.userId,
					userPresenceType = props.userPresenceType,
					ZIndex = 2,
					hover = hover,
					backplateStyle = props.backplateStyle,
					includeProfileFrame = props.includeProfileFrame,
					overlayIcon = props.overlayIcon,
				}),
		}),
		TitleStack = React.createElement(TitleStack, {
			layoutOrder = 2,
			title = props.title,
			isVerified = if FFlagUserTileShowBadges or showInsignia then props.isVerified else nil,
			isPremium = if FFlagUserTileShowBadges then props.isPremium else nil,
			isRobloxAdmin = if FFlagUserTileShowBadges or showInsignia then props.isRobloxAdmin else nil,
			badgeSize = if FFlagProfilePlatformUniformIdentityBadgeSize or showInsignia then props.badgeSize else nil,
			subtitle = props.subtitle,
			contextualInfo = props.contextualInfo,
			contextualInfoIcon = props.contextualInfoIcon,
			layoutMode = props.layoutMode,
			titleStyle = props.titleStyle,
			subtitleStyle = props.subtitleStyle,
			contextualInfoStyle = props.contextualInfoStyle,
			ZIndex = 1,
			titleIcon = props.titleIcon,
			onSubtitleClicked = props.onSubtitleClicked,
			isTitleLoading = if FFlagUserTileShowShimmerWhenLoading then props.isTitleLoading else nil,
			isSubtitleLoading = if FFlagUserTileShowShimmerWhenLoading then props.isSubtitleLoading else nil,
			isContextualInfoLoading = if FFlagUserTileShowShimmerWhenLoading then props.isContextualInfoLoading else nil,

			customTextTruncation = props.customTextTruncation,
			isTrustedConnection = props.isTrustedConnection,
			trustedConnectionIndicatorEnabled = props.trustedConnectionIndicatorEnabled,
			shouldShowUnfilteredChatIndicator = props.shouldShowUnfilteredChatIndicator,
			isRobloxSubscriber = if FFlagEnableBlackbirdCheck then props.isRobloxSubscriber else nil,
			extraInfo = props.extraInfo,
			isExtraInfoLoading = if FFlagUserTileTitleStackAddExtraInfo then props.isExtraInfoLoading else nil,
			extraInfoStyle = props.extraInfoStyle,
			onExtraInfoClicked = props.onExtraInfoClicked,
			showInsignia = if FFlagTrustedFriendStarEnabled then props.showInsignia else nil,
			showTrustedLabel = if FFlagTrustedFriendStarEnabled then props.showTrustedLabel else nil,
			onTitleStackActivated = if FFlagTrustedFriendStarEnabled then props.onTitleStackActivated else nil,
		}),
	})
end

return UserTile