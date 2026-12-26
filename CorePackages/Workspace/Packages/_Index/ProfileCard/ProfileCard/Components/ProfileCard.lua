local profileCard = script:FindFirstAncestor("ProfileCard")
local parent = profileCard.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local FlyoutAccountSwitcherIXP = require(parent.SharedExperimentDefinition).FlyoutAccountSwitcherIXP
local SharedFlags = require(parent.SharedFlags)
local UIBlox = require(parent.UIBlox)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb

local Badge = Foundation.Badge
local BadgeVariant = Foundation.Enums.BadgeVariant
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local LoadableImage = UIBlox.App.Loading.LoadableImage
local Text = Foundation.Text
local View = Foundation.View
local useAppPolicy = UniversalAppPolicy.useAppPolicy
local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens

local FFlagEnableFlyoutUncheckedBadge = SharedFlags.FFlagEnableFlyoutUncheckedBadge
local FFlagHidePremiumIconography = SharedFlags.FFlagHidePremiumIconography
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck

local function ProfileCard(props)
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

	local localUserModel = props.localUserModel
	local standardSizeAvatarHeadShotRbxthumb = React.useMemo(function()
		if localUserModel and localUserModel.id then
			return getStandardSizeAvatarHeadShotRbxthumb(localUserModel.id, props.useProfileFrameThumbnail == true)
		end
		return nil
	end, { localUserModel, props.useProfileFrameThumbnail })
	local isPremium = React.useMemo(function()
		return localUserModel and localUserModel.membership == Enum.MembershipType.Premium
	end, { localUserModel })
	local size_ = if props.isCompact then tokens.Size.Size_1000 else tokens.Size.Size_1600
	local name = localUserModel and localUserModel.name or ""
	local displayName = localUserModel and localUserModel.displayName or ""
	local isRobloxSubscriber = if FFlagEnableBlackbirdCheck then props.isRobloxSubscriber == true else false
	local v = not FFlagHidePremiumIconography and isPremium and not isRobloxSubscriber

	local onProfileActivated = props.onProfileActivated
	local callback = React.useCallback(function()
		if onProfileActivated then
			onProfileActivated()
		end
	end, { onProfileActivated })

	local profileHandleEnabled = props.onSwitchAccountActivated ~= nil
		and FlyoutAccountSwitcherIXP.isProfileHandleEnabled()
	local profileIconButtonEnabled = props.onSwitchAccountActivated ~= nil
		and FlyoutAccountSwitcherIXP.isProfileIconButtonEnabled()

	local image = React.createElement(LoadableImage, {
		Size = UDim2.fromOffset(size_, size_),
		BackgroundColor3 = tokens.Color.Common.Shimmer.Color3,
		BackgroundTransparency = tokens.Color.Common.Shimmer.Transparency,
		Image = standardSizeAvatarHeadShotRbxthumb,
		useShimmerAnimationWhileLoading = true,
		cornerRadius = UDim.new(0.5, 0),
		shouldHandleReloads = true,
		LayoutOrder = 1,
	})

	return React.createElement(View, {
		tag = {
			["size-full-0 auto-y"] = true,
			["row align-y-center gap-small"] = FFlagEnableFlyoutUncheckedBadge or profileIconButtonEnabled,
			["padding-y-medium"] = props.isCompact == true,
		},
		LayoutOrder = props.layoutOrder,
	}, {
		ProfileCardButton = React.createElement("TextButton", {
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",

			Active = not profileHandleEnabled and onProfileActivated ~= nil,
			Selectable = not profileHandleEnabled and onProfileActivated ~= nil,
			AutomaticSize = if FFlagEnableFlyoutUncheckedBadge then Enum.AutomaticSize.Y else Enum.AutomaticSize.XY,
			LayoutOrder = if FFlagEnableFlyoutUncheckedBadge or profileIconButtonEnabled then 1 else nil,
			[React.Event.Activated] = if not profileHandleEnabled then callback else nil,
			[React.Tag] = if props.testId then `data-testid={props.testId}` else nil,
		}, {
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
			UserAvatar = if profileHandleEnabled
				then React.createElement(View, {
					tag = "auto-xy radius-circle",
					LayoutOrder = 1,
					onActivated = onProfileActivated,
					testId = "profile-card-avatar",
					selection = { Selectable = false },
				}, { Image = image })
				else image,

			UserInfoContainer = React.createElement(View, {
				tag = {
					col = true,
					["gap-xsmall"] = props.isCompact == true,
					["fill auto-y"] = FFlagEnableFlyoutUncheckedBadge,
					["position-center-left anchor-center-left auto-xy"] = not FFlagEnableFlyoutUncheckedBadge,
				},
				LayoutOrder = 2,
			}, {
				UsernameContainer = React.createElement(View, {
					tag = {
						["row gap-xsmall"] = true,
						["size-full-0 auto-y"] = FFlagEnableFlyoutUncheckedBadge and not profileHandleEnabled,
						["shrink auto-xy"] = FFlagEnableFlyoutUncheckedBadge and profileHandleEnabled,
						["position-center-left anchor-center-left auto-xy"] = not FFlagEnableFlyoutUncheckedBadge,
					},
					LayoutOrder = 1,
					onActivated = if profileHandleEnabled then onProfileActivated else nil,
					testId = "profile-card-display-name",
				}, {
					DisplayNameText = React.createElement(Text, {
						tag = {
							["text-title-medium text-align-x-left content-emphasis"] = true,
							["auto-xy"] = not profileHandleEnabled,
							["size-0-500 auto-x"] = profileHandleEnabled,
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
							testId = "profile-card-premium-icon",
						})
						else nil,

					SubscriberBadge = if isRobloxSubscriber
						then React.createElement(Icon, {
							style = tokens.Color.Content.Emphasis,
							name = IconName.RobloxPlus,
							size = IconSize.Small,
							LayoutOrder = 3,
							testId = "profile-card-subscriber-icon",
						})
						else nil,
				}),

				UserName = if profileHandleEnabled
					then nil
					else React.createElement(Text, {
						tag = {
							["text-body-medium text-align-x-left content-default"] = true,
							["size-full-0 auto-y text-truncate-split"] = FFlagEnableFlyoutUncheckedBadge,
							["auto-xy"] = not FFlagEnableFlyoutUncheckedBadge,
						},
						Text = "@" .. name,
						LayoutOrder = 2,
					}),
				HandleRow = if profileHandleEnabled
					then React.createElement(View, {
						tag = "row align-y-center shrink gap-xsmall auto-xy",
						LayoutOrder = 2,
						onActivated = props.onSwitchAccountActivated,
						testId = "profile-card-switch-account-handle",
					}, {
						UserName = React.createElement(Text, {
							tag = "shrink size-0-500 auto-x text-body-medium text-align-x-left text-truncate-split content-default",
							Text = "@" .. name,
							LayoutOrder = 1,
						}),
						SwitchAccountChevron = if props.onSwitchAccountActivated
							then React.createElement(Icon, {
								tag = "auto-xy content-emphasis padding-medium",
								name = BuilderIcons.Icon.ChevronLargeDown,
								size = IconSize.Small,
								LayoutOrder = 2,
								testId = "profile-card-switch-account-chevron",
								ref = props.switchAccountAnchorRef,
							})
							else nil,
					})
					else nil,
			}),
		}),

		UncheckedBadge = if FFlagEnableFlyoutUncheckedBadge and appPolicy
			then React.createElement(Badge, {
				text = localization.Unchecked,
				variant = BadgeVariant.Neutral,
				LayoutOrder = 2,
			})
			else nil,

		SwitchAccountChevron = if profileIconButtonEnabled
			then React.createElement(View, {
				tag = "auto-xy padding-small radius-circle",
				LayoutOrder = 3,
				onActivated = props.onSwitchAccountActivated,
				testId = "profile-card-switch-account-chevron",
				ref = props.switchAccountAnchorRef,
			}, {
				Icon = React.createElement(Icon, {
					tag = "auto-xy content-emphasis",
					name = BuilderIcons.Icon.ChevronLargeDown,
					size = IconSize.Large,
				}),
			})
			else nil,
	})
end

return React.memo(ProfileCard)