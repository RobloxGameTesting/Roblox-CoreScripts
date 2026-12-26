local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local React = require(parent.React)
local useMemo = React.useMemo
local useEffect = React.useEffect

local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.Localization)
local LocalizationProvider = Localization.LocalizationProvider
local RobloxAppLocales = require(parent.RobloxAppLocales)
local localization = RobloxAppLocales.Localization
local useLocalization = Localization.Hooks.useLocalization

local PromptState = require(PurchasePrompt.Enums.PromptState)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)

local IAPExperience = require(parent.IAPExperience)
local formatEconomicRestrictionText = IAPExperience.Utility.formatEconomicRestrictionText
local addEconomicRestrictionKeysToLocalization = IAPExperience.Utility.addEconomicRestrictionKeysToLocalization

local formatTextWithParams = require(PurchasePrompt.Utils.formatTextWithParams)
local EconomicRestrictionsCounter = IAPExperience.Counters.EconomicRestrictionsCounter
local UniversalEconomicRestrictionsCounter = EconomicRestrictionsCounter.UniversalEconomicRestrictionsCounter
local EconomicRestrictionsSurface = EconomicRestrictionsCounter.EconomicRestrictionsSurface
local ProductPurchasePromptCounter = IAPExperience.Counters.ProductPurchasePromptCounter.ProductPurchasePromptCounter
local default = require(parent.LoggingProtocol).default
local FFlagPurchaseModalTimedOptionExtension = require(parent.SharedFlags).FFlagPurchaseModalTimedOptionExtension
local UnifiedPurchaseCompletionModal = IAPExperience.UnifiedPurchaseCompletionModal
local UnifiedPurchaseCompletionModalV2 = IAPExperience.UnifiedPurchaseCompletionModalV2
local FFlagFixPurchasingErrorCounter = require(PurchasePrompt.Flags.FFlagFixPurchasingErrorCounter)
local FFlagAddSurfaceAndProductTypeToPromptCounter = require(PurchasePrompt.Flags.FFlagAddSurfaceAndProductTypeToPromptCounter)
local logProductPurchasePromptCounter = require(PurchasePrompt.Utils.logProductPurchasePromptCounter)

local FFlagAddCenterDialogForUnifiedPurchaseModal = require(parent.SharedFlags).FFlagAddCenterDialogForUnifiedPurchaseModal
local AppContext = require(PurchasePrompt.Utils.AppContext)

local FFlagAddCenterDialogForUnifiedPurchaseModal2 = require(parent.SharedFlags).FFlagAddCenterDialogForUnifiedPurchaseModal

local FFlagEnableDevProductPendingProductsLimitExceededInUnifiedPurchase = require(parent.SharedFlags).FFlagEnableDevProductPendingProductsLimitExceededInUnifiedPurchase

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local function getPurchaseErrorText(localization, purchaseError)
	if purchaseError == PurchaseError.CannotGetBalance then
		return localization.PurchaseErrorCannotGetBalanceText
	elseif purchaseError == PurchaseError.CannotGetItemPrice then
		return localization.PurchaseErrorCannotGetItemPriceText
	elseif purchaseError == PurchaseError.NotForSale then
		return localization.PurchaseErrorNotForSaleText
	elseif purchaseError == PurchaseError.NotForSaleHere then
		return localization.PurchaseErrorNotForSaleHereText
	elseif purchaseError == PurchaseError.AlreadyOwn then
		return localization.PurchaseErrorAlreadyOwnText
	elseif purchaseError == PurchaseError.Under13 then
		return localization.PurchaseErrorUnder13Text
	elseif purchaseError == PurchaseError.Limited then
		return localization.PurchaseErrorLimitedText
	elseif purchaseError == PurchaseError.ThirdPartyDisabled then
		return localization.PurchaseErrorThirdPartyDisabledText
	elseif purchaseError == PurchaseError.NotEnoughRobux then
		return localization.PurchaseErrorNotEnoughRobuxText
	elseif purchaseError == PurchaseError.NotEnoughRobuxXbox then
		return localization.PurchaseErrorNotEnoughRobuxXboxText
	elseif purchaseError == PurchaseError.NotEnoughRobuxNoUpsell then
		return localization.PurchaseErrorNotEnoughRobuxNoUpsellText
	elseif purchaseError == PurchaseError.TwoFactorNeeded then
		return localization.PurchaseErrorTwoFactorNeededText
	elseif purchaseError == PurchaseError.TwoFactorNeededSettings then
		return localization.PurchaseErrorTwoFactorNeededSettingsText
	elseif purchaseError == PurchaseError.UnknownFailure then
		return localization.PurchaseErrorUnknownFailureText
	elseif purchaseError == PurchaseError.UnknownFailureNoItemName then
		return localization.PurchaseErrorUnknownFailureNoItemNameText
	elseif purchaseError == PurchaseError.PurchaseDisabled then
		return localization.PurchaseErrorPurchaseDisabledText
	elseif purchaseError == PurchaseError.InvalidFunds then
		return localization.PurchaseErrorInvalidFundsText
	elseif purchaseError == PurchaseError.InvalidFundsUnknown then
		return localization.PurchaseErrorInvalidFundsUnknownText
	elseif purchaseError == PurchaseError.PremiumOnly then
		return localization.PurchaseErrorPremiumOnlyText
	elseif FFlagLuaAppsEnablePromptVIPServerPurchase and purchaseError == PurchaseError.VIPServerUnavailable then
		return localization.PurchaseErrorVIPServerUnavailableText
	elseif FFlagLuaAppsEnablePromptVIPServerPurchase and purchaseError == PurchaseError.UnsupportedInStudio then
		return localization.PurchaseErrorUnsupportedInStudioText
	end
	if
		FFlagLuaAppsEnablePromptVIPServerPurchase
		and purchaseError == PurchaseError.VIPServerTooManyFreeServersOnGame
	then
		return localization.PurchaseErrorVIPServerTooManyFreeServersOnGameText
	end
	if
		FFlagLuaAppsEnablePromptVIPServerPurchase
		and purchaseError == PurchaseError.VIPServerTooManyTotalActiveFreeServers
	then
		return localization.PurchaseErrorVIPServerTooManyTotalActiveFreeServersText
	end

	return localization.PurchaseErrorUnknownFailureNoItemNameText
end

local function getModalContent(localization, props)
	local promptState = props.promptState
	local purchaseError = props.purchaseError
	local isGenericChallengeResponse = props.isGenericChallengeResponse
	local productInfo = props.productInfo

	if promptState == PromptState.PurchaseComplete then
		if props.useUnifiedPurchaseCompletionModal then
			if props.isMultiItem then
				return {
					messageText = localization.MultiItemPurchaseCompleteBody,
					titleText = localization.PurchaseCompleteTitle,
				}
			end
			if FFlagPurchaseModalTimedOptionExtension and props.completionMessage then
				return {
					messageText = props.completionMessage,
					titleText = localization.PurchaseCompleteTitle,
				}
			end
			return {
				messageText = formatTextWithParams(localization.PurchaseCompleteBody, {
					ITEM_NAME = props.productInfo.name,
				}),
				titleText = localization.PurchaseCompleteTitle,
			}
		end

		return {
			messageText = formatTextWithParams(localization.PurchaseCompleteSucceededText, {
				ITEM_NAME = props.productInfo.name,
			}),
			titleText = localization.BuyItemTitle,
		}
	elseif promptState == PromptState.U13PaymentModal then
		return {
			messageText = localization.ScaryModalOneText,
			titleText = localization.BuyItemTitle,
		}
	elseif promptState == PromptState.U13MonthlyThreshold1Modal then
		return {
			messageText = localization.ScaryModalTwoText,
			titleText = localization.BuyItemTitle,
		}
	elseif promptState == PromptState.U13MonthlyThreshold2Modal then
		return {
			messageText = localization.ScaryModalParentalText,
			titleText = localization.BuyItemTitle,
		}
	elseif promptState == PromptState.ParentalConsentWarningPaymentModal13To17 then
		return {
			messageText = localization.ParentalConsentText,
			titleText = localization.BuyItemTitle,
		}
	elseif promptState == PromptState.Error then
		if purchaseError == PurchaseError.UnknownFailure then
			return {
				messageText = formatTextWithParams(localization.PurchaseErrorUnknownFailureText, {
					ITEM_NAME = productInfo.name,
				}),
				titleText = localization.ErrorTitle,
			}
		elseif purchaseError == PurchaseError.TwoFactorNeededSettings or isGenericChallengeResponse(purchaseError) then
			return {
				messageText = localization.Enable2SVLogoutText,
				titleText = localization.ErrorTitle,
			}
		elseif purchaseError == PurchaseError.EconomicRestriction then
			return {
				messageText = formatEconomicRestrictionText(localization, {
					violationType = props.economicRestrictionError.violationType,
					timeoutMinutes = props.economicRestrictionError.timeoutMinutes,
				}, true),
				titleText = localization.ErrorTitle,
			}
		end
		if
			FFlagEnableDevProductPendingProductsLimitExceededInUnifiedPurchase
			and purchaseError == PurchaseError.PendingProductsLimitExceeded
		then
			return {
				messageText = localization.DevProductPendingProductsLimitExceededMessageText,
				titleText = localization.DevProductPendingProductsLimitExceededTitleText,
			}
		end
		return {
			messageText = getPurchaseErrorText(localization, purchaseError),
			titleText = localization.ErrorTitle,
		}
	end

	return {
		messageText = localization.PurchaseErrorUnknownFailureNoItemNameText,
		titleText = localization.ErrorTitle,
	}
end

local function getButtonStackInfo(props, localization)
	local buttonStackInfo

	if props.includeCancelButton then
		buttonStackInfo = {
			{
				props = {
					onActivated = props.cancelButtonPressed,
					text = localization.CancelPurchaseText,
					inputIcon = props.isGamepadEnabled and "rbxasset://textures/ui/Controls/DesignSystem/ButtonB.png"
						or nil,
				},
			},
			{
				buttonType = ButtonType.PrimarySystem,
				props = {
					onActivated = props.confirmButtonPressed,
					text = localization.OkButtonText,
					inputIcon = props.isGamepadEnabled and "rbxasset://textures/ui/Controls/DesignSystem/ButtonA.png"
						or nil,
				},
			},
		}
	else
		buttonStackInfo = {
			{
				buttonType = ButtonType.PrimarySystem,
				props = {
					onActivated = props.confirmButtonPressed,
					text = localization.OkButtonText,
					inputIcon = props.isGamepadEnabled and "rbxasset://textures/ui/Controls/DesignSystem/ButtonA.png"
						or nil,
				},
			},
		}
	end

	return buttonStackInfo
end

local function ProductPurchasePrompt(props)
	local v = {
		PurchaseCompleteTitle = "IAPExperience.PurchasePrompt.Title.PurchaseCompleted",
		PurchaseCompleteBody = "IAPExperience.PurchasePrompt.Body.PurchaseCompleted",
		PurchaseCompleteSucceededText = "CoreScripts.PurchasePrompt.PurchaseMessage.Succeeded",
		BuyItemTitle = "CoreScripts.PurchasePrompt.Title.BuyItem",
		VerificationRequiredTitle = "CoreScripts.PurchasePrompt.Title.VerificationRequired",
		OkButtonText = "CoreScripts.PurchasePrompt.Button.OK",
		SettingsButtonText = "CoreScripts.PurchasePrompt.Button.Settings",
		CancelPurchaseText = "CoreScripts.PurchasePrompt.CancelPurchase.Cancel",
		ErrorTitle = "CoreScripts.PremiumModal.Title.Error",
		ScaryModalOneText = "CoreScripts.PurchasePrompt.PurchaseDetails.ScaryModalOne",
		ScaryModalTwoText = "CoreScripts.PurchasePrompt.PurchaseDetails.ScaryModalTwo",
		ScaryModalParentalText = "CoreScripts.PurchasePrompt.PurchaseDetails.ScaryModalParental",
		Enable2SVLogoutText = "CoreScripts.PurchasePrompt.PurchaseFailed.Enable2SVLogout",
		PurchaseErrorCannotGetBalanceText = "CoreScripts.PurchasePrompt.PurchaseFailed.CannotGetBalance",
		PurchaseErrorCannotGetItemPriceText = "CoreScripts.PurchasePrompt.PurchaseFailed.CannotGetItemPrice",
		PurchaseErrorNotForSaleText = "CoreScripts.PurchasePrompt.PurchaseFailed.NotForSale",
		PurchaseErrorNotForSaleHereText = "CoreScripts.PurchasePrompt.PurchaseFailed.NotForSaleHere",
		PurchaseErrorAlreadyOwnText = "CoreScripts.PurchasePrompt.PurchaseFailed.AlreadyOwn",
		PurchaseErrorUnder13Text = "CoreScripts.PurchasePrompt.PurchaseFailed.Under13",
		PurchaseErrorLimitedText = "CoreScripts.PurchasePrompt.PurchaseFailed.Limited",
		PurchaseErrorThirdPartyDisabledText = "CoreScripts.PurchasePrompt.PurchaseFailed.ThirdPartyDisabled",
		PurchaseErrorNotEnoughRobuxText = "CoreScripts.PurchasePrompt.PurchaseFailed.NotEnoughRobux",
		PurchaseErrorNotEnoughRobuxXboxText = "CoreScripts.PurchasePrompt.PurchaseFailed.NotEnoughRobuxXbox",
		PurchaseErrorNotEnoughRobuxNoUpsellText = "CoreScripts.PurchasePrompt.PurchaseFailed.NotEnoughRobuxNoUpsell",
		PurchaseErrorTwoFactorNeededText = "CoreScripts.PurchasePrompt.PurchaseFailed.Enable2SV",
		PurchaseErrorTwoFactorNeededSettingsText = "CoreScripts.PurchasePrompt.PurchaseFailed.Enable2SV",
		PurchaseErrorUnknownFailureText = "CoreScripts.PurchasePrompt.PurchaseFailed.UnknownFailure",
		PurchaseErrorUnknownFailureNoItemNameText = "CoreScripts.PurchasePrompt.PurchaseFailed.UnknownFailureNoItemName",
		PurchaseErrorPurchaseDisabledText = "CoreScripts.PurchasePrompt.PurchaseFailed.PurchaseDisabled",
		PurchaseErrorInvalidFundsText = "CoreScripts.PurchasePrompt.PurchaseFailed.InvalidFunds",
		PurchaseErrorInvalidFundsUnknownText = "CoreScripts.PurchasePrompt.PurchaseFailed.InvalidFunds",
		PurchaseErrorPremiumOnlyText = "CoreScripts.PurchasePrompt.PurchaseFailed.PremiumOnly",
		PurchaseErrorVIPServerUnavailableText = "Feature.PrivateServers.Description.VipServersNotSupported",
		PurchaseErrorUnsupportedInStudioText = "Feature.PrivateServers.Description.PrivateServerPurchaseUnavailableInStudio",
		PurchaseErrorVIPServerTooManyFreeServersOnGameText = FFlagLuaAppsEnablePromptVIPServerPurchase
			and "Feature.VIPServer.Message.TooManyFreeServersOnGame"
			or nil,

		PurchaseErrorVIPServerTooManyTotalActiveFreeServersText = FFlagLuaAppsEnablePromptVIPServerPurchase
			and "Feature.VIPServer.Message.TooManyTotalActiveFreeServers"
			or nil,

		DevProductPendingProductsLimitExceededTitleText = FFlagEnableDevProductPendingProductsLimitExceededInUnifiedPurchase
			and "Purchasing.PurchaseDialog.Heading.PendingDeveloperProductLimitReached"
			or nil,

		DevProductPendingProductsLimitExceededMessageText = FFlagEnableDevProductPendingProductsLimitExceededInUnifiedPurchase
			and "Purchasing.PurchaseDialog.Message.PendingDeveloperProductLimitReached"
			or nil,

		MultiItemPurchaseCompleteBody = "IAPExperience.PurchasePrompt.Body.PurchaseItemsSuccess",
	}
	addEconomicRestrictionKeysToLocalization(v)

	local localization = useLocalization(v)

	local modalContent = useMemo(function()
		return getModalContent(localization, props)
	end, { props })

	useEffect(function()
		logProductPurchasePromptCounter(props.promptState, props.purchaseError, props.surface, props.productType)
		if props.purchaseError == PurchaseError.EconomicRestriction then
			default:logRobloxTelemetryCounter(UniversalEconomicRestrictionsCounter, 1, {
				surface = EconomicRestrictionsSurface.InExperience,
				failureReason = tostring(props.economicRestrictionError.violationType),
			})
		end
	end, { props.purchaseError })

	if props.useUnifiedPurchaseCompletionModal then
		local launchAfterPurchaseButtonPressed = props.launchAfterPurchaseButtonPressed
		local isPurchaseComplete = launchAfterPurchaseButtonPressed ~= nil
			and props.promptState == PromptState.PurchaseComplete
		local buttons = {
			text = localization.OkButtonText,

			onActivated = if launchAfterPurchaseButtonPressed ~= nil and props.promptState == PromptState.PurchaseComplete
				then launchAfterPurchaseButtonPressed
				else props.confirmButtonPressed,
			onClose = props.cancelButtonPressed,
			onShown = if isPurchaseComplete then props.launchAfterPurchaseButtonShown else nil,
		}

		if FFlagAddCenterDialogForUnifiedPurchaseModal2 and AppContext.get() == AppContext.Enum.IN_APP then
			return React.createElement(UnifiedPurchaseCompletionModalV2, {
				title = modalContent.titleText,
				isError = props.promptState ~= PromptState.PurchaseComplete,
				bodyText = modalContent.messageText,
				buttons = buttons,
				enableLaunchAfterPurchase = isPurchaseComplete,
			})
		end
		return React.createElement(UnifiedPurchaseCompletionModal, {
			title = modalContent.titleText,
			isError = props.promptState ~= PromptState.PurchaseComplete,
			bodyText = modalContent.messageText,
			buttons = buttons,
			enableLaunchAfterPurchase = isPurchaseComplete,
		})
	end
	return React.createElement(InteractiveAlert, {
		screenSize = props.screenSize,
		title = modalContent.titleText,
		titleIcon = props.titleIcon,
		bodyText = modalContent.messageText,
		buttonStackInfo = {
			buttons = getButtonStackInfo(props, localization),
		},
	})
end

local function ProductPurchasePromptContainer(props)
	return React.createElement(
		LocalizationProvider,
		{
			localization = localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			ProductPurchasePrompt = React.createElement(ProductPurchasePrompt, props),
		}
	)
end

return ProductPurchasePromptContainer