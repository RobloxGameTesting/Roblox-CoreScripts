local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local BuilderIcons = require(parent.BuilderIcons)
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb
local Badge = Foundation.Badge
local BadgeVariant = Foundation.Enums.BadgeVariant
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local IconName = Foundation.Enums.IconName
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local LoadableImage = UIBlox.App.Loading.LoadableImage
local FlyoutAnalytics = require(script.Parent.Parent.Analytics.FlyoutAnalytics)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local useAppPolicy = UniversalAppPolicy.useAppPolicy
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local ChevronSmallDownButton = require(script.Parent.ChevronSmallDownButton)

local getTestId = require(parent.RoactUtils).getTestId
local SharedFlags = require(parent.SharedFlags)

local FFlagLuaAppAddTestIdsForArrow = SharedFlags.FFlagLuaAppAddTestIdsForArrow
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck
local FFlagHidePremiumIconography = SharedFlags.FFlagHidePremiumIconography
local FFlagEnableFlyoutUncheckedBadge = SharedFlags.FFlagEnableFlyoutUncheckedBadge
local FFlagFlyoutSidePanelUseProfileFrameThumbnail = SharedFlags.FFlagFlyoutSidePanelUseProfileFrameThumbnail

local function FlyoutProfileCard(props)
	local tokens = useTokens()

	local localization
	if FFlagEnableFlyoutUncheckedBadge then
		localization = useLocalization({ Unchecked = "CommonUI.Features.Label.Unchecked" })
	end

	local appPolicy = if FFlagEnableFlyoutUncheckedBadge
		then useAppPolicy(function(p)
			return p.getShowUncheckedBadge()
		end)
		else nil

	local roactService = useRoactService(AppEventIngestService)
	local localUserModel = props.localUserModel
	local callback = React.useCallback(function()
		props.closeDrawer()
		if props.onProfileActivated then
			props.onProfileActivated()
			local id = localUserModel and localUserModel.id or ""
			FlyoutAnalytics.sendMoreLegacyAndFlyoutItemClickEvent(roactService, "Profile", id)
		end
	end, { localUserModel, props.onProfileActivated, props.closeDrawer, roactService })
	local onActivated = React.useCallback(function()
		props.closeDrawer()
		if props.onSwitchAccountActivated then
			props.onSwitchAccountActivated()
		end
	end, { props.onSwitchAccountActivated, props.closeDrawer })

	local standardSizeAvatarHeadShotRbxthumb = React.useMemo(function()
		if localUserModel and localUserModel.id then
			return getStandardSizeAvatarHeadShotRbxthumb(
				localUserModel.id,
				FFlagFlyoutSidePanelUseProfileFrameThumbnail
			)
		end
		return nil
	end, { localUserModel })
	local isPremium = React.useMemo(function()
		return localUserModel and localUserModel.membership == Enum.MembershipType.Premium
	end, { localUserModel })
	local name = localUserModel and localUserModel.name or ""
	local displayName = localUserModel and localUserModel.displayName or ""
	local isRobloxSubscriber = if FFlagEnableBlackbirdCheck then props.isRobloxSubscriber == true else false
	local v = not FFlagHidePremiumIconography and isPremium and not isRobloxSubscriber

	return React.createElement(Foundation.View, {
		tag = {
			["auto-y size-full-0"] = true,
			["row align-y-center gap-small"] = FFlagEnableFlyoutUncheckedBadge,
		},
		LayoutOrder = props.layoutOrder,
	}, {
		ProfileCardButton = React.createElement(
			"TextButton",
			{
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutomaticSize = if FFlagEnableFlyoutUncheckedBadge then Enum.AutomaticSize.Y else Enum.AutomaticSize.XY,
				LayoutOrder = if FFlagEnableFlyoutUncheckedBadge then 1 else nil,
				[React.Event.Activated] = callback,
				[React.Tag] = if FFlagLuaAppAddTestIdsForArrow then getTestId("core-ui-flyout-profile-card") else nil,
			},
			{
				UIPadding = React.createElement("UIPadding", {
					PaddingRight = UDim.new(0, tokens.Padding.Small),
				}),
				UIFlexItem = if FFlagEnableFlyoutUncheckedBadge
					then React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill })
					else nil,

				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, tokens.Gap.Medium),
				}),
				UserAvatar = React.createElement(LoadableImage, {
					Size = UDim2.new(0, tokens.Size.Size_1600, 0, tokens.Size.Size_1600),
					BackgroundColor3 = tokens.Color.Common.Shimmer.Color3,
					BackgroundTransparency = tokens.Color.Common.Shimmer.Transparency,
					Image = standardSizeAvatarHeadShotRbxthumb,
					useShimmerAnimationWhileLoading = true,
					cornerRadius = UDim.new(0.5, 0),
					shouldHandleReloads = true,
					LayoutOrder = 1,
				}),
				UserInfoContainer = React.createElement(Foundation.View, {
					tag = {
						col = true,
						["fill auto-y"] = FFlagEnableFlyoutUncheckedBadge,
						["position-center-left anchor-center-left auto-xy"] = not FFlagEnableFlyoutUncheckedBadge,
					},
					LayoutOrder = 2,
				}, {
					UsernameContainer = React.createElement(Foundation.View, {
						tag = {
							["row gap-xsmall"] = true,
							["size-full-0 auto-y"] = FFlagEnableFlyoutUncheckedBadge,
							["position-center-left anchor-center-left auto-xy"] = not FFlagEnableFlyoutUncheckedBadge,
						},
						LayoutOrder = 1,
					}, {
						DisplayNameText = React.createElement(Text, {
							tag = {
								["auto-xy text-title-medium content-emphasis text-align-x-left"] = true,
								["shrink text-truncate-split"] = FFlagEnableFlyoutUncheckedBadge,
							},
							Text = displayName,
							LayoutOrder = 1,
						}),
						PremiumIcon = if v
							then React.createElement(Icon, {
								style = tokens.Color.Content.Emphasis,
								name = BuilderIcons.Icon.Premium,
								size = IconSize.Small,
								LayoutOrder = 2,
							})
							else nil,

						SubscriberBadge = if isRobloxSubscriber
							then React.createElement(Icon, {
								style = tokens.Color.Content.Emphasis,
								name = IconName.RobloxPlus,
								size = IconSize.Small,
								LayoutOrder = 3,
							})
							else nil,
					}),

					UserName = React.createElement(Text, {
						tag = {
							["text-body-medium content-default text-align-x-left"] = true,
							["size-full-0 auto-y text-truncate-split"] = FFlagEnableFlyoutUncheckedBadge,
							["auto-xy"] = not FFlagEnableFlyoutUncheckedBadge,
						},
						Text = "@" .. name,
						LayoutOrder = 2,
					}),
				}),
			}
		),
		UncheckedBadge = if FFlagEnableFlyoutUncheckedBadge and appPolicy
			then React.createElement(Badge, {
				text = localization.Unchecked,
				variant = BadgeVariant.Neutral,
				LayoutOrder = 2,
			})
			else nil,

		SwitchAccountButton = if props.onSwitchAccountActivated
			then React.createElement(ChevronSmallDownButton, {
				onActivated = onActivated,
				layoutOrder = if FFlagEnableFlyoutUncheckedBadge then 3 else nil,
			})
			else nil,
	})
end

return FlyoutProfileCard