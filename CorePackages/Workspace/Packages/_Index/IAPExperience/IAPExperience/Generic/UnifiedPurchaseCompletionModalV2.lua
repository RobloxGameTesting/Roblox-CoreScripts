local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local React = require(parent3.React)

local Foundation = require(parent3.Foundation)
local buttonVariant = require(parent3.Foundation).Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation
local useTokens = Foundation.Hooks.useTokens

local LoggingProtocol = require(parent3.LoggingProtocol)
local UnifiedPurchaseCompletionCounter = require(parent2.Generic.Events.UnifiedPurchaseCompletionCounter)

local UnifiedProductPurchaseCompletionModalShownCounter = UnifiedPurchaseCompletionCounter.UnifiedProductPurchaseCompletionModalShownCounter

local Localization = require(parent3.Localization)
local useLocalization = Localization.Hooks.useLocalization
local formatTextWithParams = require(parent2.Utility.formatTextWithParams)

local useFocusNavigationRefs = require(parent2.Generic.Hooks.useFocusNavigationRefs)

local FFlagEnableLargerLaunchAfterPurchasePlayIcon = require(parent3.SharedFlags).FFlagEnableLargerLaunchAfterPurchasePlayIcon

local icon = if FFlagEnableLargerLaunchAfterPurchasePlayIcon then IconName.PlayXlarge else IconName.PlaySmall

local function UnifiedPurchaseCompletionModalV2(props)
	local localization = useLocalization({
		PurchaseCompleteTitle = "IAPExperience.PurchasePrompt.Title.PurchaseCompleted",
		PurchaseCompleteBody = "IAPExperience.PurchasePrompt.Body.PurchaseCompleted",
		ErrorTitle = "CoreScripts.PremiumModal.Title.Error",
		GenericErrorBody = "CoreScripts.PurchasePrompt.PurchaseFailed.UnknownFailureNoItemName",
		OkButtonText = "CoreScripts.PurchasePrompt.Button.OK",
		MultiItemPurchaseCompleteBody = "IAPExperience.PurchasePrompt.Body.PurchaseItemsSuccess",
	})

	local ref, ref2 = useFocusNavigationRefs(props.buttons.onClose or props.buttons.onActivated, nil)
	local tokens = useTokens()
	local name, setName = React.useState(Foundation.Enums.IconName.CircleCheck)

	local flag = props.enableLaunchAfterPurchase == true and not props.isError

	local ref3 = React.useRef(props.buttons.onShown)
	ref3.current = props.buttons.onShown
	React.useEffect(function()
		LoggingProtocol.default:logRobloxTelemetryCounter(UnifiedProductPurchaseCompletionModalShownCounter, 1, {})
		if ref3.current then
			ref3.current()
		end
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
			ITEM_NAME = props.itemName or "",
		})
	end, { props.bodyText, props.isError, props.isMultiItem, props.itemName })

	React.useEffect(function()
		if props.isError then
			setName(Foundation.Enums.IconName.TriangleExclamation)
		else
			setName(Foundation.Enums.IconName.CircleCheck)
		end
	end, { props.isError })

	local createElement = React.createElement
	local root = Dialog.Root
	local props2 = {
		size = DialogSize.Medium,
		closeOnClickOutside = true,
		onClose = if props.buttons.onClose then props.buttons.onClose else props.buttons.onActivated,
		ref = ref,
		disablePortal = false,
	}
	local dialogTitle = React.createElement(Dialog.Title, { text = text })
	local dialogContent = React.createElement(Dialog.Content, nil, {
		Body = React.createElement(
			View,
			{ tag = "col gap-large auto-y size-full-0 align-x-center align-y-center padding-top-small" },
			{
				DialogIcon = React.createElement(Icon, {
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
	})
	local reactCreateElement = React.createElement
	local actions = Dialog.Actions
	local horizontal = Orientation.Horizontal

	local actions2

	if flag then
		actions2 = {
			{
				icon = icon,
				variant = buttonVariant.Emphasis,
				onActivated = props.buttons.onActivated,
				ref = ref2,
				isDisabled = false,
			},
		}
	else
		actions2 = {
			{
				text = if props.buttons and props.buttons.text then props.buttons.text else localization.OkButtonText,
				variant = buttonVariant.Emphasis,
				onActivated = props.buttons.onActivated,
				ref = ref2,
				isDisabled = false,
			},
		}
	end

	local props3 = {
		orientation = horizontal,
		actions = actions2,
	}
	local children = {
		DialogTitle = dialogTitle,
		DialogContent = dialogContent,
		DialogActions = reactCreateElement(actions, props3),
	}
	return createElement(root, props2, children)
end

return UnifiedPurchaseCompletionModalV2