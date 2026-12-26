local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local UserTile = require(parent.UserTile).UserTile
local Foundation = require(parent.Foundation)
local Types = require(UserList.Common.Types)
local Enums = require(UserList.Common.Enums)
local Constants = require(UserList.Common.Constants)
local TextKeys = require(UserList.Common.TextKeys)
local getRowSizeSpec = require(script.Parent.getRowSizeSpec)
local useCtaWithAnalyticsActivated = require(UserList.Hooks.useCtaWithAnalyticsActivated)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local FFlagFriendsPageViewBtnEnabled = require(parent.SharedFlags).FFlagFriendsPageViewBtnEnabled
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local FFlagUserListCtaIntegrationEnabled = require(parent.SharedFlags).FFlagUserListCtaIntegrationEnabled
local FFlagUserListSurfaceExtensions = require(parent.SharedFlags).FFlagUserListSurfaceExtensions
local FFlagUserListClientRowProps = require(parent.SharedFlags).FFlagUserListClientRowProps
local FFlagUserRowCtaAnalytics = require(parent.SharedFlags).FFlagUserRowCtaAnalytics
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk
local FFlagUserListXSmallRow = require(parent.SharedFlags).FFlagUserListXSmallRow
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local View = Foundation.View
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local IconButton = Foundation.IconButton
local IconSize = Foundation.Enums.IconSize
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local StatusIndicator = Foundation.StatusIndicator
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant
local useTokens = Foundation.Hooks.useTokens
local FillBehavior = Foundation.Enums.FillBehavior
local IconName = Foundation.Enums.IconName

local dict = {
	Accept = IconName.Check,
	Add = IconName.PersonPlus,
	Chat = IconName.SpeechBubbleAlignCenter,
	Join = IconName.PlaySmall,
	Dismiss = IconName.X,
	Pending = IconName.PersonPlus,
	View = IconName.CircleI,
	Invite = IconName.CircleI,
	Invited = IconName.CircleI,
}

local v = {
	SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
	SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	SelectionBehaviorUp = Enum.SelectionBehavior.Escape,
	SelectionBehaviorDown = Enum.SelectionBehavior.Escape,
}

local function getInsigniaTileProps(props)
	if not FFlagTrustedFriendStarEnabled then
		return {}
	end
	return {
		showInsignia = props.showInsignia,

		showTrustedLabel = if props.showInsignia then false else nil,
		isVerified = if props.showInsignia then props.isVerified else nil,
	}
end

local function BaseRow(props)
	local tokens = useTokens()
	local ctaWithAnalyticsActivated
	local ctaWithAnalyticsActivated2
	if FFlagUserRowCtaAnalytics then
		ctaWithAnalyticsActivated = useCtaWithAnalyticsActivated(
			props.primaryCta,
			props.analytics,
			props.analyticsTargetId or props.userId,
			props.analyticsIndex,
			props.isSelfProfileCta,
			props.onCtaActivated
		)
		ctaWithAnalyticsActivated2 = useCtaWithAnalyticsActivated(
			props.secondaryCta,
			props.analytics,
			props.analyticsTargetId or props.userId,
			props.analyticsIndex,
			false,
			props.onCtaActivated
		)
	end

	local disableRowActivation = FFlagUserListSurfaceExtensions and props.disableRowActivation == true
	local isSmall = false
	local v2 = false
	local yOffset = Constants.USER_ROW_HEIGHT
	if not FFlagUserListXSmallRow and FFlagUserListClientRowProps then
		isSmall = props.layoutMode == Enums.RowLayoutMode.Wide and props.rowSize == Enums.RowSize.Small
		local isContextualInfoLoading = props.isContextualInfoLoading == true
			or props.contextualInfo ~= nil and props.contextualInfo.text ~= nil
		v2 = isSmall and isContextualInfoLoading
		if isSmall then
			yOffset = if isContextualInfoLoading then tokens.Size.Size_1400 else tokens.Size.Size_1000
		end
	end
	local rowSizeSpec
	local icon
	if FFlagUserListXSmallRow then
		local isContextualInfoLoading = props.isContextualInfoLoading == true
			or props.contextualInfo ~= nil and props.contextualInfo.text ~= nil
		rowSizeSpec = React.useMemo(function()
			return getRowSizeSpec(
				tokens,
				props.layoutMode,
				if FFlagUserListClientRowProps then props.rowSize else nil,
				isContextualInfoLoading
			)
		end, { tokens, props.layoutMode, props.rowSize, isContextualInfoLoading })

		if rowSizeSpec.iconOnlyPrimaryCta and props.primaryCta then
			icon = props.primaryCta.icon or dict[props.primaryCta.type]
		else
			icon = nil
		end
	end
	local localization = useLocalization({
		Accept = TextKeys.Accept,
		Add = TextKeys.Add,
		Chat = TextKeys.Chat,
		Join = TextKeys.Join,
		Pending = TextKeys.Pending,
		[Enums.ButtonTypes.Invite] = TextKeys.Invite,
		[Enums.ButtonTypes.Invited] = TextKeys.Invited,
		[Enums.ButtonTypes.View] =
			if FFlagFriendsPageViewBtnEnabled or FFlagUserListCtaIntegrationEnabled then TextKeys.View else nil,
	})

	local insigniaTileProps = getInsigniaTileProps(props)

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = {
			["size-full-0 auto-y align-y-center"] = true,
			["row gap-medium padding-top-medium padding-bottom-medium padding-right-xsmall flex-x-between"] = if FFlagUserListXSmallRow
				then rowSizeSpec.rowPadding == "Standard"
				elseif FFlagUserListClientRowProps then props.layoutMode == Enums.RowLayoutMode.Wide and not v2
				else props.layoutMode == Enums.RowLayoutMode.Wide,
			["row flex-x-between gap-medium padding-bottom-xsmall padding-right-xsmall padding-top-medium"] = if FFlagUserListXSmallRow
				then rowSizeSpec.rowPadding == "TrimmedBottom"
				elseif FFlagUserListClientRowProps then v2
				else nil,

			["col gap-small padding-medium bg-surface-100 radius-medium"] = props.layoutMode == Enums.RowLayoutMode.Compact,
		},
	}, {
		UserTileContainer = React.createElement(
			View,
			{
				tag = {
					fill = props.layoutMode == Enums.RowLayoutMode.Wide,
					["size-full-0 auto-y"] = props.layoutMode == Enums.RowLayoutMode.Compact,
				},
				Size = if FFlagUserListXSmallRow
					then (if rowSizeSpec.tileHeight then UDim2.fromOffset(0, rowSizeSpec.tileHeight) else nil)
					elseif FFlagUserListClientRowProps
					then (if props.layoutMode == Enums.RowLayoutMode.Wide then UDim2.new(0, 0, 0, yOffset) else nil)
					elseif props.layoutMode == Enums.RowLayoutMode.Wide
					then UDim2.new(0, 0, 0, Constants.USER_ROW_HEIGHT)
					else nil,
				LayoutOrder = 1,
			},
			{
				UserTile = React.createElement(UserTile, {
					userId = props.userId or "",
					avatarThumbnailUrl = props.avatarThumbnailUrl,
					userPresenceType = props.userPresenceType or Foundation.Enums.UserPresence.None,
					title = props.title,
					subtitle = props.subtitle,
					layoutMode = props.layoutMode,
					onActivated = if disableRowActivation then nil else props.onActivated,
					selectable = not disableRowActivation and (props.selectable == nil or props.selectable),

					isTitleLoading = props.isTitleLoading,
					isSubtitleLoading = props.isSubtitleLoading,
					contextualInfo = props.contextualInfo and props.contextualInfo.text,
					isContextualInfoLoading = props.isContextualInfoLoading,
					avatarSize = if FFlagUserListXSmallRow then rowSizeSpec.avatarSize
						elseif FFlagUserListClientRowProps
						then (if props.layoutMode == Enums.RowLayoutMode.Compact then UDim2.new(
							0,
							tokens.Size.Size_1400,
							0,
							tokens.Size.Size_1400
						) elseif isSmall then UDim2.new(0, tokens.Size.Size_1000, 0, tokens.Size.Size_1000) else nil)
						elseif props.layoutMode == Enums.RowLayoutMode.Compact
						then UDim2.new(0, tokens.Size.Size_1400, 0, tokens.Size.Size_1400)
						else nil,

					subtitleStyle = if FFlagUserListXSmallRow
						then (if rowSizeSpec.useSmallSubtitle then tokens.Typography.BodySmall else nil)
						elseif FFlagUserListClientRowProps and isSmall then tokens.Typography.BodySmall
						else nil,

					trustedConnectionIndicatorEnabled = props.trustedConnectionIndicatorEnabled,
					isRobloxSubscriber = if FFlagEnableBlackbirdCheck then props.isRobloxSubscriber else nil,
					showInsignia = insigniaTileProps.showInsignia,
					showTrustedLabel = insigniaTileProps.showTrustedLabel,
					isVerified = insigniaTileProps.isVerified,
					customTextTruncation = if FFlagProfilePlatformSeededPymk then props.textTruncation else nil,
					hideAvatar = if FFlagUserListXSmallRow then rowSizeSpec.hideAvatar else nil,
				}),
			}
		),
		TrailingSection = React.createElement(
			View,
			{
				tag = {
					["gap-xsmall"] = true,
					["row align-y-center auto-xy"] = props.layoutMode == Enums.RowLayoutMode.Wide,
					["col size-full-0 auto-y align-x-center"] = props.layoutMode == Enums.RowLayoutMode.Compact,
				},
				LayoutOrder = 2,
				selectionGroup =
					if disableRowActivation and props.layoutMode == Enums.RowLayoutMode.Wide then v else nil,
			},
			{
				StatusIndicatorContainer = if props.shouldShowNewIndicator
					then React.createElement(
						View,
						{ LayoutOrder = 1, tag = "auto-xy padding-right-small" },
						{
							StatusIndicator = React.createElement(StatusIndicator, {
								variant = StatusIndicatorVariant.Emphasis,
							}),
						}
					)
					else nil,

				PrimaryActionCta = if props.primaryCta and props.primaryCta.onActivated
					then (if FFlagUserListXSmallRow and icon then React.createElement(IconButton, {
						icon = icon,
						size = IconSize.Small,
						variant = if FFlagFriendsPageViewBtnEnabled or FFlagUserListCtaIntegrationEnabled
							then props.primaryCta.variant or ButtonVariant.SoftEmphasis
							else ButtonVariant.SoftEmphasis,
						onActivated =
							if FFlagUserRowCtaAnalytics then ctaWithAnalyticsActivated else props.primaryCta.onActivated,
						isDisabled = props.primaryCta.isDisabled,
						isLoading = props.primaryCta.isLoading,
						LayoutOrder = 2,
					}) elseif props.layoutMode == Enums.RowLayoutMode.Wide then React.createElement(
						View,
						{
							LayoutOrder = 2,
							tag = "auto-xy",
							sizeConstraint = {
								MinSize =
									if props.primaryCta.minWidth then Vector2.new(props.primaryCta.minWidth, 0) else nil,

								MaxSize = if props.primaryCta.maxWidth
									then Vector2.new(props.primaryCta.maxWidth, math.huge)
									else nil,
							},
						},
						{
							Button = React.createElement(Button, {
								text = localization[props.primaryCta.type],
								size = InputSize.Small,
								variant = if FFlagFriendsPageViewBtnEnabled or FFlagUserListCtaIntegrationEnabled
									then props.primaryCta.variant or ButtonVariant.SoftEmphasis
									else ButtonVariant.SoftEmphasis,
								onActivated = if FFlagUserRowCtaAnalytics
									then ctaWithAnalyticsActivated
									else props.primaryCta.onActivated,
								isDisabled = props.primaryCta.isDisabled,
								isLoading = props.primaryCta.isLoading,
								fillBehavior = FillBehavior.Fill,
							}),
						}
					) else React.createElement(Button, {
						text = localization[props.primaryCta.type],
						size = InputSize.Small,
						variant = if FFlagFriendsPageViewBtnEnabled or FFlagUserListCtaIntegrationEnabled
							then props.primaryCta.variant or ButtonVariant.SoftEmphasis
							else ButtonVariant.SoftEmphasis,
						onActivated =
							if FFlagUserRowCtaAnalytics then ctaWithAnalyticsActivated else props.primaryCta.onActivated,
						isDisabled = props.primaryCta.isDisabled,
						isLoading = props.primaryCta.isLoading,
						LayoutOrder = 2,
						width = if props.layoutMode == Enums.RowLayoutMode.Compact then UDim.new(1, 0) else nil,
					}))
					elseif FFlagUserListCtaIntegrationEnabled and props.ctaLoading and props.layoutMode == Enums.RowLayoutMode.Wide
					then React.createElement(Skeleton, {
						LayoutOrder = 2,
						Size = UDim2.fromOffset(
							if FFlagUserListXSmallRow and rowSizeSpec.iconOnlyPrimaryCta then tokens.Size.Size_800 else props.ctaLoading.minWidth or 0,
							tokens.Size.Size_800
						),
						radius = Radius.Medium,
					})
					else nil,

				SecondaryActionCta = if props.layoutMode == Enums.RowLayoutMode.Wide and props.secondaryCta and props.secondaryCta.icon and props.secondaryCta.onActivated
					then React.createElement(IconButton, {
						icon = props.secondaryCta.icon,
						size = IconSize.Small,
						variant = ButtonVariant.Utility,
						onActivated = if FFlagUserRowCtaAnalytics
							then ctaWithAnalyticsActivated2
							else props.secondaryCta.onActivated,
						isDisabled = props.secondaryCta.isDisabled,
						isLoading = props.secondaryCta.isLoading,
						LayoutOrder = 3,
					})
					else nil,

				TrailingContentWrapper = if props.layoutMode == Enums.RowLayoutMode.Wide and props.trailingContent
					then React.createElement(
						View,
						{ tag = "auto-xy", LayoutOrder = 4 },
						{ Content = props.trailingContent }
					)
					else nil,
			}
		),
	})
end

return React.memo(BaseRow)