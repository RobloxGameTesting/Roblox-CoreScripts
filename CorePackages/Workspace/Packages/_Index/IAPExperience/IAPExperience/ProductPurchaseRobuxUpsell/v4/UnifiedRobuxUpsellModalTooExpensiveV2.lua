local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.AppLocales).Localization
local Localization2 = require(parent.Localization)
local LocalizationProvider = Localization2.LocalizationProvider
local useLocalization = Localization2.Hooks.useLocalization

local UnifiedProductDetails = require(Package.Generic.UnifiedProductDetails)
local PriceSummary = require(Package.Generic.PriceSummary)

local UnifiedPurchaseModalTypeEnum = require(Package.Enums.UnifiedPurchaseModalTypeEnum)

local logger = require(Package.Utility.logger)
local getAppContext = require(Package.Utility.getAppContext)

local default = require(parent.LoggingProtocol).default
local TooExpensiveUpsellCounter = require(Package.Generic.Events.TooExpensiveUpsellCounter)
local TooExpensiveUnifiedUpsellShownCounter = TooExpensiveUpsellCounter.TooExpensiveUnifiedUpsellShownCounter

local useFocusNavigationRefs = require(Package.Generic.Hooks.useFocusNavigationRefs)

local function UnifiedRobuxUpsellModalTooExpensiveV2(props)
	local localization = useLocalization({
		NeedMoreRobux = "IAPExperience.RobuxUpsell.Text.NeedMoreRobux",
		ButtonCancel = "IAPExperience.InsufficientRobux.Action.Cancel",
		BuyRobux = "IAPExperience.InsufficientRobux.Action.BuyRobux",
	})

	local ref, ref2 = useFocusNavigationRefs(props.buttons.cancelPurchaseActivated, nil)

	React.useEffect(function()
		logger.debug({
			message = "Too Expensive Unified Upsell Modal Shown (Dialog)",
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

	return React.createElement(Dialog.Root, {
		size = DialogSize.Medium,
		onClose = props.buttons.cancelPurchaseActivated,
		ref = ref,
		disablePortal = false,
	}, {
		DialogTitle = React.createElement(Dialog.Title, { text = localization.NeedMoreRobux }),
		DialogContent = React.createElement(Dialog.Content, nil, {
			ContentView = React.createElement(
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
		}),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			orientation = Orientation.Horizontal,
			actions = {
				{
					text = localization.BuyRobux,
					onActivated = props.buttons.buyItemActivated,
					variant = ButtonVariant.Emphasis,
					icon = Foundation.Enums.IconName.ArrowUpRightFromSquare,
					isDisabled = false,
					ref = ref2,
				},
			},
		}),
	})
end

local function UnifiedRobuxUpsellModalTooExpensiveV2Container(props)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			RobuxUpsellModalTooExpensiveV2 = React.createElement(UnifiedRobuxUpsellModalTooExpensiveV2, props),
		}
	)
end

return UnifiedRobuxUpsellModalTooExpensiveV2Container