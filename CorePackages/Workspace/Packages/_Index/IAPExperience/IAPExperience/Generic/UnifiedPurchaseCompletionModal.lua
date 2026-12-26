local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local React = require(parent3.React)

local Foundation = require(parent3.Foundation)
local buttonVariant = require(parent3.Foundation).Enums.ButtonVariant
local fillBehavior = require(parent3.Foundation).Enums.FillBehavior
local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local Sheet = Foundation.Sheet
local useTokens = Foundation.Hooks.useTokens
local useScaledValue = Foundation.Hooks.useScaledValue

local LoggingProtocol = require(parent3.LoggingProtocol)
local UnifiedPurchaseCompletionCounter = require(parent2.Generic.Events.UnifiedPurchaseCompletionCounter)

local UnifiedProductPurchaseCompletionModalShownCounter = UnifiedPurchaseCompletionCounter.UnifiedProductPurchaseCompletionModalShownCounter

local Localization = require(parent3.Localization)
local useLocalization = Localization.Hooks.useLocalization
local formatTextWithParams = require(parent2.Utility.formatTextWithParams)

local useFocusNavigationRefs = require(parent2.Generic.Hooks.useFocusNavigationRefs)
local useInitialButtonDisableDelay = require(parent2.Generic.Hooks.useInitialButtonDisableDelay)

local Constants = require(parent2.Generic.Constants)

local UNIFIED_PURCHASE_COMPLETION_MODAL_MIN_HEIGHT_PIXELS = Constants.UNIFIED_PURCHASE_COMPLETION_MODAL_MIN_HEIGHT_PIXELS

local function UnifiedPurchaseCompletionModal(props)
	local localization = useLocalization({
		PurchaseCompleteTitle = "IAPExperience.PurchasePrompt.Title.PurchaseCompleted",
		PurchaseCompleteBody = "IAPExperience.PurchasePrompt.Body.PurchaseCompleted",
		ErrorTitle = "CoreScripts.PremiumModal.Title.Error",
		GenericErrorBody = "CoreScripts.PurchasePrompt.PurchaseFailed.UnknownFailureNoItemName",
		OkButtonText = "CoreScripts.PurchasePrompt.Button.OK",
		MultiItemPurchaseCompleteBody = "IAPExperience.PurchasePrompt.Body.PurchaseItemsSuccess",
	})

	local focusNavigationRefs, ref = useFocusNavigationRefs(props.buttons.onClose, nil)

	local isDisabled = useInitialButtonDisableDelay()

	local tokens = useTokens()
	local name, setName = React.useState(Foundation.Enums.IconName.CircleCheck)

	React.useEffect(function()
		LoggingProtocol.default:logRobloxTelemetryCounter(UnifiedProductPurchaseCompletionModalShownCounter, 1, {})
	end, {})

	local text = React.useMemo(function()
		if props.title then
			return props.title
		elseif props.isError then
			return localization.ErrorTitle
		end
		return localization.PurchaseCompleteTitle
	end, { props.title, props.isError })

	local text2 = React.useMemo(function()
		if props.bodyText then
			return props.bodyText
		elseif props.isError then
			return localization.GenericErrorBody
		elseif props.isMultiItem then
			return localization.MultiItemPurchaseCompleteBody
		end
		return formatTextWithParams(localization.PurchaseCompleteBody, {
			ITEM_NAME = props.itemName,
		})
	end, { props.bodyText, props.isError, props.isMultiItem, props.itemName })

	local text3
	if props.buttons and props.buttons.text then
		text3 = props.buttons.text
	else
		text3 = localization.OkButtonText
	end

	React.useEffect(function()
		if props.isError then
			setName(Foundation.Enums.IconName.TriangleExclamation)
		else
			setName(Foundation.Enums.IconName.CircleCheck)
		end
	end, { props.isError })

	return React.createElement(Sheet.Root, {
		onClose = if props.buttons.onClose then props.buttons.onClose else props.buttons.onActivated,
		snapPoints = { useScaledValue(UNIFIED_PURCHASE_COMPLETION_MODAL_MIN_HEIGHT_PIXELS), 0.8 },
		preferCenterSheet = true,
		ref = if isDisabled then nil else focusNavigationRefs,
	}, {
		Header = React.createElement(Sheet.Header, {}, {
			Title = React.createElement(Text, {
				Text = text,
				tag = "auto-xy text-heading-small content-default text-align-x-left",
			}),
		}),
		Content = React.createElement(
			Sheet.Content,
			{ LayoutOrder = 2 },
			{
				Body = React.createElement(
					View,
					{
						tag = "col gap-large auto-y size-full-0 align-x-center align-y-center padding-top-small",
						LayoutOrder = 1,
					},
					{
						Icon = React.createElement(Icon, {
							name = name,
							size = tokens.Size.Size_1200,
							tag = "auto-xy",
						}),
						Message = React.createElement(Text, {
							Text = text2,
							tag = "auto-xy text-body content-default text-align-x-left text-body-medium text-wrap",
						}),
					}
				),
			}
		),
		Actions = React.createElement(
			Sheet.Actions,
			{ LayoutOrder = 3 },
			{
				React.createElement(Foundation.Button, {
					text = text3,
					onActivated = props.buttons.onActivated,
					fillBehavior = fillBehavior.Fill,
					variant = buttonVariant.Emphasis,
					ref = ref,
					isDisabled = isDisabled,
				}),
			}
		),
	})
end

return UnifiedPurchaseCompletionModal