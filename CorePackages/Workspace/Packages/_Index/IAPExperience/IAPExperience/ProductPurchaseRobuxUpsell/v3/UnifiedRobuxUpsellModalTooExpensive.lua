local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local Button = Foundation.Button
local Sheet = Foundation.Sheet
local useScaledValue = Foundation.Hooks.useScaledValue

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.AppLocales).Localization
local Localization2 = require(parent.Localization)
local LocalizationProvider = Localization2.LocalizationProvider
local useLocalization = Localization2.Hooks.useLocalization

local UnifiedProductDetails = require(Package.Generic.UnifiedProductDetails)
local PriceSummary = require(Package.Generic.PriceSummary)
local UnifiedPurchaseModalHeader = require(Package.Generic.UnifiedPurchaseModalHeader)

local UnifiedPurchaseModalTypeEnum = require(Package.Enums.UnifiedPurchaseModalTypeEnum)

local logger = require(Package.Utility.logger)
local getAppContext = require(Package.Utility.getAppContext)

local default = require(parent.LoggingProtocol).default
local TooExpensiveUpsellCounter = require(Package.Generic.Events.TooExpensiveUpsellCounter)
local TooExpensiveUnifiedUpsellShownCounter = TooExpensiveUpsellCounter.TooExpensiveUnifiedUpsellShownCounter

local useFocusNavigationRefs = require(Package.Generic.Hooks.useFocusNavigationRefs)
local useInitialButtonDisableDelay = require(Package.Generic.Hooks.useInitialButtonDisableDelay)

local Constants = require(Package.Generic.Constants)

local UNIFIED_ROBUX_UPSELL_MODAL_TOO_EXPENSIVE_MIN_HEIGHT_PIXELS = Constants.UNIFIED_ROBUX_UPSELL_MODAL_TOO_EXPENSIVE_MIN_HEIGHT_PIXELS

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(Package.Parent.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements

local function UnifiedRobuxUpsellModalTooExpensive(props)
	local localization = useLocalization({
		NeedMoreRobux = "IAPExperience.RobuxUpsell.Text.NeedMoreRobux",
		ButtonCancel = "IAPExperience.InsufficientRobux.Action.Cancel",
		BuyRobux = "IAPExperience.InsufficientRobux.Action.BuyRobux",
	})

	local focusNavigationRefs, ref = useFocusNavigationRefs(props.buttons.cancelPurchaseActivated, nil)
	local isDisabled = useInitialButtonDisableDelay()

	React.useEffect(function()
		logger.debug({
			message = "Too Expensive Unified Upsell Modal Shown",
			screenHeight = props.screenSize.Y,
			screenWidth = props.screenSize.X,
			portrait = props.screenSize.X < props.screenSize.Y,
			appContext = getAppContext(),
		})
		default:logRobloxTelemetryCounter(TooExpensiveUnifiedUpsellShownCounter, 1, {
			screenHeight = props.screenSize.Y,
			screenWidth = props.screenSize.X,
			portrait = props.screenSize.X < props.screenSize.Y,
			appContext = getAppContext(),
		})
	end, {})
	return React.createElement(Sheet.Root, {
		onClose = props.buttons.cancelPurchaseActivated,
		snapPoints = { useScaledValue(UNIFIED_ROBUX_UPSELL_MODAL_TOO_EXPENSIVE_MIN_HEIGHT_PIXELS), 0.8 },
		preferCenterSheet = true,
		ref = if isDisabled then nil else focusNavigationRefs,
	}, {
		Header = React.createElement(
			Sheet.Header,
			{
				hasCloseAffordance = if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
					then (if props.hideUserRobuxBalance then true else nil)
					else nil,
			},
			{
				ModalHeader = React.createElement(UnifiedPurchaseModalHeader, {
					titleText = localization.NeedMoreRobux,
					robuxBalanceAmount = props.balanceAmount,
					hideUserRobuxBalance =
						if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then props.hideUserRobuxBalance else nil,
				}),
			}
		),

		Content = React.createElement(
			Sheet.Content,
			{ LayoutOrder = 2 },
			{
				SheetContentContainer = React.createElement(
					View,
					{ tag = "col gap-medium auto-y size-full-0 align-x-center align-y-start padding-bottom-medium" },
					{
						ProductDetails = if props.purchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem
							then React.createElement(PriceSummary, {
								amount = props.product.itemRobuxCost,
							})
							else React.createElement(UnifiedProductDetails, {
								layoutOrder = 1,
								isPortrait = props.screenSize.X < props.screenSize.Y,
								model = props.product.model,
								itemIcon = props.product.itemIcon,
								itemName = props.product.itemName,
								itemRobuxCost = props.product.itemRobuxCost,
							}),
					}
				),
			}
		),
		Actions = React.createElement(
			Sheet.Actions,
			{ LayoutOrder = 3 },
			{
				if props.isQuest then React.createElement(Button, {
					text = localization.ButtonCancel,
					onActivated = props.buttons.cancelPurchaseActivated,
					fillBehavior = FillBehavior.Fill,
					variant = ButtonVariant.Standard,
				}) else React.createElement(Button, {
					text = localization.BuyRobux,
					onActivated = props.buttons.buyItemActivated,
					fillBehavior = FillBehavior.Fill,
					variant = ButtonVariant.Emphasis,
					icon = Foundation.Enums.IconName.ArrowUpRightFromSquare,
					isDisabled = isDisabled,
					ref = ref,
				}),
			}
		),
	})
end

local function UnifiedRobuxUpsellModalTooExpensiveContainer(props)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			RobuxUpsellModalTooExpensive = React.createElement(UnifiedRobuxUpsellModalTooExpensive, props),
		}
	)
end

return UnifiedRobuxUpsellModalTooExpensiveContainer