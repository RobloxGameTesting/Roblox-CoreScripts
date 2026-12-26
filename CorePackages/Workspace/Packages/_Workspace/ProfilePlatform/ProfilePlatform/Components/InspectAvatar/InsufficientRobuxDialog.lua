local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)

local useNavigation = Navigation.useNavigation
local useLocalization = require(parent.Localization).Hooks.useLocalization
local NumberLocalization = require(parent.Localization).NumberLocalization

local useOpenRobuxUpsell = require(script.Parent.useOpenRobuxUpsell)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)

local FFlagProfileInspectAndBuyRefreshBalanceAfterPurchase = require(ProfilePlatform.Flags.FFlagProfileInspectAndBuyRefreshBalanceAfterPurchase)
local FFlagProfileInspectAndBuyAutoFocus = require(ProfilePlatform.Flags.FFlagProfileInspectAndBuyAutoFocus)

local FFlagProfileInspectAndBuyKeepUpsellDialogOpen = require(ProfilePlatform.Flags.FFlagProfileInspectAndBuyKeepUpsellDialogOpen)

local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local FFlagSocialEnableProfileInspectAndBuyAnalyticsV2 = require(ProfilePlatform.Flags.FFlagSocialEnableProfileInspectAndBuyAnalyticsV2)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local AppFocusRoot = FocusNavigationUtils.AppFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)

local View = Foundation.View
local Text = Foundation.Text
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local Orientation = Foundation.Enums.Orientation
local IconName = Foundation.Enums.IconName
local getIconRichText = Foundation.Utility.getIconRichText

local function AmountLine(props)
	local localize = NumberLocalization.localize(props.amount, LocalizationService.RobloxLocaleId)
	local text = props.isAlert and "text-title-medium content-alert" or "text-body-medium content-default"

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "row align-y-center gap-large size-full-0 auto-y",
	}, {
		Label = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "fill auto-y" },
			{
				Text = React.createElement(Text, {
					Text = props.label,
					tag = `auto-xy text-align-x-left {text}`,
				}),
			}
		),
		Amount = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "auto-xy" },
			{
				Text = React.createElement(Text, {
					Text = `{getIconRichText(IconName.Robux)} {localize}`,
					RichText = true,
					tag = `auto-xy text-align-x-right {text}`,
				}),
			}
		),
	})
end

local function InsufficientRobuxDialog(props)
	local navigation = useNavigation()

	local profileAnalyticsContext =
		if FFlagSocialEnableProfileInspectAndBuyAnalyticsV2 then useProfileAnalyticsContext() else nil

	local params = props.navigation.state.params or {}
	local totalPrice = params.totalPrice or 0

	local localRobuxBalance
	if FFlagProfileInspectAndBuyRefreshBalanceAfterPurchase then
		localRobuxBalance = RobloxAppHooks.useLocalRobuxBalance()
	end

	local amount = if FFlagProfileInspectAndBuyRefreshBalanceAfterPurchase and localRobuxBalance ~= nil
		then localRobuxBalance
		else params.robuxBalance or 0
	local amount2 = math.max(totalPrice - amount, 0)

	if FFlagSocialEnableProfileInspectAndBuyAnalyticsV2 then
		React.useEffect(function()
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.InspectAvatarInsufficientRobuxShown, {
				totalPrice = totalPrice,
			})
		end, { profileAnalyticsContext, totalPrice })
	end

	local localization = useLocalization({
		title = "IAPExperience.InsufficientRobux.Title.InsufficientRobux",
		currentBalance = "IAPExperience.InsufficientRobux.Text.CurrentBalance",
		missingRobux = "IAPExperience.InsufficientRobux.Text.MissingRobux",
		orderTotal = "IAPExperience.PurchasePrompt.Label.TotalPriceV2",
		buyRobux = "IAPExperience.InsufficientRobux.Action.BuyRobux",
	})

	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	local openRobuxUpsell = useOpenRobuxUpsell(totalPrice)

	local v = if FFlagSocialEnableProfileInspectAndBuyAnalyticsV2
		then React.useCallback(function()
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.InspectAvatarBuyRobuxClicked, {
				totalPrice = totalPrice,
			})
			openRobuxUpsell()
		end, { openRobuxUpsell, profileAnalyticsContext, totalPrice })
		else nil

	if FFlagProfileInspectAndBuyKeepUpsellDialogOpen then
		React.useEffect(function()
			if amount >= totalPrice then
				onClose()
			end
		end, { amount, totalPrice, onClose })
	end

	local defaultFocusBehavior, v2
	if FFlagProfileInspectAndBuyAutoFocus then
		defaultFocusBehavior, v2 = ReactFocusNavigation.useDefaultFocusBehavior()
	end

	local customEventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					object:cancel()
					onClose()
				end),
			},
		}
	end, { onClose })

	return React.createElement(AppFocusRoot, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		isAutoFocusRoot = true,
		isIsolated = true,
		customEventHandlers = customEventHandlers,
	}, {
		Dialog = React.createElement(Dialog.Root, {
			size = DialogSize.Small,
			onClose = onClose,
			hasBackdrop = true,
			ref = if FFlagProfileInspectAndBuyAutoFocus then v2 else nil,
		}, {
			Title = React.createElement(Dialog.Title, {
				LayoutOrder = 1,
				text = localization.title,
			}),
			Content = React.createElement(Dialog.Content, { LayoutOrder = 2 }, {
				PriceBoxPadding = React.createElement(
					View,
					{ tag = "size-full-0 auto-y padding-xxsmall" },
					{
						PriceBox = React.createElement(
							View,
							{
								tag = "col gap-large size-full-0 auto-y padding-medium stroke-standard stroke-default radius-medium",
							},
							{
								BalanceLines = React.createElement(
									View,
									{ LayoutOrder = 1, tag = "col gap-xsmall size-full-0 auto-y" },
									{
										CurrentBalance = React.createElement(AmountLine, {
											layoutOrder = 1,
											label = localization.currentBalance,
											amount = amount,
										}),
										MissingRobux = React.createElement(AmountLine, {
											layoutOrder = 2,
											label = localization.missingRobux,
											amount = amount2,
											isAlert = true,
										}),
									}
								),
								OrderTotal = React.createElement(AmountLine, {
									layoutOrder = 2,
									label = localization.orderTotal,
									amount = totalPrice,
								}),
							}
						),
					}
				),
			}),
			Actions = React.createElement(Dialog.Actions, {
				LayoutOrder = 3,
				orientation = Orientation.Horizontal,
				actions = {
					{
						text = localization.buyRobux,
						variant = ButtonVariant.Emphasis,
						ref = if FFlagProfileInspectAndBuyAutoFocus then defaultFocusBehavior else nil,

						onActivated = if FFlagSocialEnableProfileInspectAndBuyAnalyticsV2 then v else openRobuxUpsell,
					},
				},
			}),
		}),
	})
end

return InsufficientRobuxDialog