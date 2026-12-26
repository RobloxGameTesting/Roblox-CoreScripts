local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation
local canGoBack = require(parent.Navigation).canGoBack
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local clearTryOns = require(parent.AvatarExperienceRodux).Actions.ClearTryOns

local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen

local FFlagAXEnableExpiredUserLookCheckout = AvatarExperienceFlags.FFlagAXEnableExpiredUserLookCheckout

local function CheckoutPageHeader()
	local dispatch = if FFlagAXEnableExpiredUserLookCheckout then useDispatch() else nil
	local navigation = useNavigation()
	local tokens = Foundation.Hooks.useTokens()
	local avatarRoute = if FFlagAXEnableExpiredUserLookCheckout then useAvatarRoute() else nil

	local localization = useLocalization({ checkoutTitle = "Feature.Catalog.Header.Checkout" })

	local onActivated = React.useCallback(function()
		if
			FFlagAXEnableExpiredUserLookCheckout
			and (avatarRoute and avatarRoute.current and avatarRoute.current.name) == AvatarScreen.ExpiredUserLookCheckout
		then
			dispatch(clearTryOns())
		end

		if canGoBack(navigation) then
			navigation.goBack()
		end
	end, {
		navigation,
		if FFlagAXEnableExpiredUserLookCheckout then avatarRoute else nil,
		if FFlagAXEnableExpiredUserLookCheckout then dispatch else nil,
	})

	return React.createElement(
		Foundation.View,
		{ tag = "auto-y size-full-0 bg-surface-0 row items-center padding-x-xlarge padding-y-medium gap-medium" },
		{
			BackButton = React.createElement(Foundation.IconButton, {
				onActivated = onActivated,
				size = Foundation.Enums.InputSize.Medium,
				icon = "chevron-large-left",
				tag = "content-emphasis",
			}),
			Title = React.createElement(Foundation.Text, {
				Text = localization.checkoutTitle,
				TextTruncate = Enum.TextTruncate.AtEnd,
				tag = "grow auto-y text-title-large content-emphasis",
			}),

			Spacer = React.createElement(Foundation.View, {
				Size = UDim2.fromOffset(tokens.Size.Size_1000, 0),
			}),
		}
	)
end

return React.memo(CheckoutPageHeader)