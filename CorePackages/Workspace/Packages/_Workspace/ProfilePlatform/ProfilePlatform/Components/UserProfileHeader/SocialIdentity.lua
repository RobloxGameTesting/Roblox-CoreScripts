local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local useLocalization = require(parent.Localization).Hooks.useLocalization

local VerifiedBadges = require(parent.VerifiedBadges)

local UIBlox = require(parent.UIBlox)
local HorizontalPageMargin = UIBlox.App.Container.HorizontalPageMargin
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local Images = UIBlox.App.ImageSet.Images
local Tooltip = UIBlox.App.Dialog.Tooltip
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local useTokens = Foundation.Hooks.useTokens
local Enums = Foundation.Enums
local StateLayerAffordance = Enums.StateLayerAffordance
local iconSize = Enums.IconSize

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local contexts = require(parent.SocialLuaAnalytics).Analytics.Enums.Contexts
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage

local TextKeys = require(ProfilePlatform.Common.TextKeys)

local FFlagProfilePlatformEnableClickToCopyUsername = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableClickToCopyUsername)

local FFlagEnableFontStylisticAlternativesOnSocialScreens = require(parent.SharedFlags).FFlagEnableFontStylisticAlternativesOnSocialScreens
local GetFFlagLuaAppEnableOpenTypeSupport = require(parent.SharedFlags).GetFFlagLuaAppEnableOpenTypeSupport
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local FFlagHidePremiumIconography = require(parent.SharedFlags).FFlagHidePremiumIconography
local FFlagDisableCopyUsernameOnConsole = require(parent.SharedFlags).FFlagDisableCopyUsernameOnConsole
local Responsive = require(parent.Responsive)
local getBuilderIconForCurrentPlatform = Foundation.Utility.getBuilderIconForCurrentPlatform

local FFlagProfilePlatformTruncateLongCustomFriendNames = require(ProfilePlatform.Flags.FFlagProfilePlatformTruncateLongCustomFriendNames)

local iconsactionseditcopy =
	if FFlagProfilePlatformEnableClickToCopyUsername then Images["icons/actions/edit/copy"] else nil

local function SocialIdentity(props)
	local tokens = useTokens()
	local builderIcon = React.useMemo(function()
		return getBuilderIconForCurrentPlatform()
	end, {})
	local small
	if props.isEdited then
		small = Images["icons/actions/edit/editOn_small"]
	else
		small = Images["icons/actions/edit/edit_small"]
	end

	local dispatch = if FFlagProfilePlatformEnableClickToCopyUsername then useDispatch() else nil

	local profileAnalyticsContext =
		if FFlagProfilePlatformEnableClickToCopyUsername then useProfileAnalyticsContext() else nil

	local isDirectional
	if FFlagDisableCopyUsernameOnConsole then
		isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional
	else
		isDirectional = false
	end

	local primaryName = props.primaryName

	local text = primaryName
		.. (if FFlagHidePremiumIconography then "" elseif props.isPremium and (not FFlagEnableBlackbirdCheck or props.isRobloxSubscriber ~= true) then VerifiedBadges.emoji.premium else "")
	text ..= if props.isVerified then VerifiedBadges.emoji.verified else ""

	local text2 = `@{props.username}`

	local localization = useLocalization({
		tooltipTitle = if props.isLocalUser then nil else TextKeys.AliasTooltipHeader,
		tooltipBody = if props.isLocalUser then TextKeys.DisplayNameTooltipBody else TextKeys.AliasTooltipBody,
		usernameCopied = if FFlagProfilePlatformEnableClickToCopyUsername then TextKeys.UsernameCopied else nil,
		trustedLabel = TextKeys.TrustedLabel,
	})

	local v = if FFlagProfilePlatformEnableClickToCopyUsername
		then React.useCallback(function()
			default:setClipboardText({
				context = contexts.ProfileCard,
				text = props.username,
			})
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.UsernameCopied)
			dispatch(setCurrentToastMessage({
				toastMessage = localization.usernameCopied,
				isLocalized = true,
				toastIcon = iconsactionseditcopy,
			}))
		end, { props.username, profileAnalyticsContext, localization.usernameCopied })
		else nil

	local text3 = if props.isTrustedConnection then ` • {localization.trustedLabel}` else ""

	local onActivated = React.useCallback(function()
		if props.openEditName then
			props.openEditName()
		end

		props.dismissTooltip()
	end)

	return React.createElement(HorizontalPageMargin, {
		size = props.size,
		layoutOrder = props.layoutOrder,
		useAutomaticSizing = true,
		backgroundTransparency = 1,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		PrimaryNameFrame = if FFlagProfilePlatformTruncateLongCustomFriendNames
			then React.createElement(
				View,
				{ tag = "row align-y-center auto-y size-full-0", LayoutOrder = 1 },
				{
					PrimaryNameFrameTouchable = React.createElement(View, {
						tag = "row align-x-left align-y-center auto-xy gap-xxsmall",
						LayoutOrder = 1,
						onActivated = onActivated,
					}, {
						EditNameButton = if props.openEditName
							then React.createElement(IconButton, {
								icon = small,
								iconSize = IconSize.Small,
								size = UDim2.fromOffset(26, 26),
								layoutOrder = 1,
								onActivated = onActivated,
							}, {
								tooltip = if props.isTooltipActive
									then React.createElement(Tooltip, {
										triggerPosition = Vector2.new(16, 0),
										triggerSize = Vector2.new(0, 0),
										headerText = localization.tooltipTitle,
										bodyText = localization.tooltipBody,
										orientation = TooltipOrientation.Top,
										forceClickTriggerPoint = true,
										isDirectChild = true,
									})
									else nil,
							})
							else nil,

						PrimaryName = React.createElement(Text, {
							Text = text,
							tag = "auto-xy text-align-x-left text-align-y-bottom content-emphasis text-truncate-end shrink",
							fontStyle = tokens.Typography.HeadingSmall,
							LayoutOrder = 2,
						}),
						SubscriptionBadge = if FFlagEnableBlackbirdCheck and props.isRobloxSubscriber == true
							then React.createElement(
								View,
								{ tag = "auto-xy padding-top-xxsmall", LayoutOrder = 4 },
								{
									Icon = React.createElement(Foundation.Icon, {
										name = Foundation.Enums.IconName.RobloxPlus,
										size = Foundation.Enums.IconSize.Small,
									}),
								}
							)
							else nil,
					}),
				}
			)
			else React.createElement("Frame", {
				Size = UDim2.fromScale(1, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
			}, {
				PrimaryNameFrameTouchable = React.createElement("TextButton", {
					AutomaticSize = Enum.AutomaticSize.XY,
					Text = "",
					BackgroundTransparency = 1,
					LayoutOrder = 1,
					[React.Event.Activated] = onActivated,
					Selectable = false,
				}, {
					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Bottom,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					EditNameButton = if props.openEditName
						then React.createElement(IconButton, {
							icon = small,
							iconSize = IconSize.Small,
							size = UDim2.fromOffset(26, 26),
							layoutOrder = 1,
							onActivated = onActivated,
						}, {
							tooltip = if props.isTooltipActive
								then React.createElement(Tooltip, {
									triggerPosition = Vector2.new(16, 0),
									triggerSize = Vector2.new(0, 0),
									headerText = localization.tooltipTitle,
									bodyText = localization.tooltipBody,
									orientation = TooltipOrientation.Top,
									forceClickTriggerPoint = true,
									isDirectChild = true,
								})
								else nil,
						})
						else nil,

					PrimaryName = React.createElement(Text, {
						Text = text,
						tag = "auto-xy text-align-x-left text-align-y-bottom content-emphasis",
						fontStyle = tokens.Typography.HeadingSmall,
						LayoutOrder = 2,
					}),
					SubscriptionBadge = if FFlagEnableBlackbirdCheck and props.isRobloxSubscriber == true
						then React.createElement("Frame", {
							AutomaticSize = Enum.AutomaticSize.XY,
							BackgroundTransparency = 1,
							LayoutOrder = 4,
						}, {
							UIPadding = React.createElement("UIPadding", {
								PaddingLeft = UDim.new(0, tokens.Gap.XXSmall),
								PaddingBottom = UDim.new(0, tokens.Gap.XXSmall),
							}),
							Icon = React.createElement(Foundation.Icon, {
								name = Foundation.Enums.IconName.RobloxPlus,
								size = Foundation.Enums.IconSize.Small,
							}),
						})
						else nil,
				}),
			}),

		Username = React.createElement(Text, {
			RichText = if FFlagEnableFontStylisticAlternativesOnSocialScreens then true else nil,
			Text = if FFlagEnableFontStylisticAlternativesOnSocialScreens
				then `<font features="zero, ss03">{text2}</font>` .. text3
				else text2 .. text3,
			tag = "auto-xy text-align-x-left text-align-y-top",
			fontStyle = tokens.Typography.CaptionMedium,
			OpenTypeFeatures = if FFlagEnableFontStylisticAlternativesOnSocialScreens then nil
				elseif GetFFlagLuaAppEnableOpenTypeSupport()
				then OpenTypeSupport:getUserNameStylisticAlternative()
				else nil,
			LayoutOrder = 2,

			onActivated = if isDirectional then nil else v,
			stateLayer = if isDirectional then nil
				elseif FFlagProfilePlatformEnableClickToCopyUsername then {
					affordance = StateLayerAffordance.None,
				}
				else nil,
		}),

		PlatformName = if props.platformName
			then React.createElement(
				View,
				{ tag = "row align-y-center gap-xsmall auto-xy", LayoutOrder = 3 },
				{
					PlatformIcon = if builderIcon
						then React.createElement(Icon, {
							name = builderIcon,
							size = iconSize.XSmall,
							LayoutOrder = 1,
						})
						else nil,

					PlatformNameLabel = React.createElement(Text, {
						Text = props.platformName,
						tag = "shrink auto-xy text-align-x-left text-align-y-top",
						fontStyle = tokens.Typography.CaptionMedium,
						LayoutOrder = 2,
					}),
				}
			)
			else nil,
	})
end

return SocialIdentity