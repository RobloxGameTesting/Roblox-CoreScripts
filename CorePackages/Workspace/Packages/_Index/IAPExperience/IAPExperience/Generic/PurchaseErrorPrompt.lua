local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)
local UIBlox = require(parent3.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Images = UIBlox.App.ImageSet.Images

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent3.AppLocales).Localization
local LocalizationProvider = require(parent3.Localization).LocalizationProvider
local withLocalization = require(parent3.Localization).withLocalization
local PurchaseErrorType = require(parent2.Enums.PurchaseErrorType)
local EconomicRestrictionsViolationType = require(parent2.Enums.EconomicRestrictionsViolationType)

local PurchaseFlowType = require(parent.PurchaseFlowType)
local default = require(parent3.LoggingProtocol).default
local logger = require(parent2.Utility.logger)
local getAppContext = require(parent2.Utility.getAppContext)
local PurchaseErrorPrompt = Roact.Component:extend(script.Name)
local PurchaseErrorPromptCounter = require(parent2.Generic.Events.PurchaseErrorPromptCounter)
local PurchaseErrorPromptShownCounter = PurchaseErrorPromptCounter.PurchaseErrorPromptShownCounter
local EconomicRestrictionsPromptShownCounter = PurchaseErrorPromptCounter.EconomicRestrictionsPromptShownCounter

PurchaseErrorPrompt.defaultProps = {
	anchorPoint = Vector2.new(0.5, 0.5),
	position = UDim2.new(0.5, 0, 0.5, 0),
}

function PurchaseErrorPrompt:getErrorTitle(data, errorType, flowType)
	if errorType == PurchaseErrorType.FailedRobuxPurchase then
		return data.robuxFailedPurchaseTitle
	elseif errorType == PurchaseErrorType.AlreadySubscribed then
		return data.alreadySubscribedTitle
	elseif flowType == PurchaseFlowType.Subscription then
		return data.cantSubscribeTitle
	end

	return data.titleText
end

function PurchaseErrorPrompt:getErrorMessage(data, errorType, economicRestrictionError)
	if errorType == PurchaseErrorType.AlreadyOwn then
		return data.alreadyOwnText
	elseif errorType == PurchaseErrorType.FailedGrant then
		return data.failedGrantText
	elseif errorType == PurchaseErrorType.FailedGrantUnknown then
		return data.failedGrantUnknownText
	elseif errorType == PurchaseErrorType.Limited then
		return data.limitedText
	elseif errorType == PurchaseErrorType.NotEnoughRobux then
		return data.notEnoughRobuxText
	elseif errorType == PurchaseErrorType.NotForSale then
		return data.notForSaleText
	elseif errorType == PurchaseErrorType.NotForSaleExperience then
		return data.notForSaleExperienceText
	elseif errorType == PurchaseErrorType.PremiumOnly then
		return data.premiumOnlyText
	elseif errorType == PurchaseErrorType.ThirdPartyDisabled then
		return data.thirdPartyDisabledText
	elseif errorType == PurchaseErrorType.Under13 then
		return data.under13Text
	elseif errorType == PurchaseErrorType.PremiumPlatformUnavailable then
		return data.premiumPlatformUnavailable
	elseif errorType == PurchaseErrorType.AlreadyPremium then
		return data.alreadyPremium
	elseif errorType == PurchaseErrorType.PurchaseLimit then
		return data.purchaseLimitText
	elseif errorType == PurchaseErrorType.ParentalLimit then
		return data.parentalLimitText
	elseif errorType == PurchaseErrorType.FailedRobuxPurchase then
		return data.robuxFailedPurchaseText
	elseif errorType == PurchaseErrorType.AlreadySubscribed then
		return data.alreadySubscribedText
	elseif errorType == PurchaseErrorType.SubscriptionNotForSale then
		return data.subscriptionNotForSaleText
	elseif errorType == PurchaseErrorType.SubscriptionExceededUserSpendLimit then
		return data.parentalRestrictionSubscriptionText
	elseif errorType == PurchaseErrorType.SubscriptionUnsupportedLocale then
		return data.subscriptionUnsupportedLocaleText
	elseif errorType == PurchaseErrorType.RestrictedUser then
		return data.restrictedUserText
	elseif
		errorType == PurchaseErrorType.SubscriptionPurchasePlatformNotSupported
		or errorType == PurchaseErrorType.SubscriptionInvalidSaleLocation
	then
		return data.subscriptionUnsupportedPlatformText
	elseif errorType == PurchaseErrorType.VpcRequired then
		return data.vpcRequiredText
	elseif errorType == PurchaseErrorType.ExceedParentalSpendLimit then
		return data.exceedParentalSpendLimitText
	elseif errorType == PurchaseErrorType.EconomicRestriction then
		return formatEconomicRestrictionText(data, economicRestrictionError)
	end

	return data.unknownText
end

function formatEconomicRestrictionText(data, economicRestrictionError)
	local timeoutMinutes = economicRestrictionError.timeoutMinutes
	local violationType = economicRestrictionError.violationType
	default:logRobloxTelemetryCounter(EconomicRestrictionsPromptShownCounter, 1, {
		violationType = tostring(violationType),
		appContext = getAppContext(),
	})
	if not timeoutMinutes or not violationType then
		logger.error({
			error = "Timeout and violationType is required for economic restriction text. Showing unknown error.",
			timeoutMinutes = timeoutMinutes,
			violationType = violationType,
		})
		return data.unknownText
	end

	local economicRestrictionViolationLabel = getEconomicRestrictionViolationLabel(data, violationType)
	local scaledTimeoutMinutes = math.ceil(timeoutMinutes / 60)

	if scaledTimeoutMinutes >= 24 then
		local rounded = math.ceil(scaledTimeoutMinutes / 24)
		return data.economicRestrictionBaseTextDays:gsub("{day}", tostring(rounded))
			:gsub("{violation}", economicRestrictionViolationLabel)
	end
	return data.economicRestrictionBaseTextHours:gsub("{hour}", tostring(scaledTimeoutMinutes))
		:gsub("{violation}", economicRestrictionViolationLabel)
end

function getEconomicRestrictionViolationLabel(data, violationType)
	if violationType == EconomicRestrictionsViolationType.Chargeback then
		return data.chargebackViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.AbuseOfAffiliateSystem then
		return data.fraudAbuseOfAffiliateSystemViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.AttemptedUnauthorizedPaymentMethodUse then
		return data.fraudAttemptedUnauthorizedPaymentMethodUseViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.PaymentAuthorizationAttempt then
		return data.fraudPaymentAbuseViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.RepeatedRefundRequests then
		return data.fraudRepeatedRefundRequestsViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.SuspiciousAccountPatterns then
		return data.fraudSuspiciousAccountPatternsViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.SuspiciousRefundRequests then
		return data.fraudSuspiciousRefundRequestsViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.UnauthorizedPurchase then
		return data.fraudUnauthorizedPurchaseViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.UseOfUnauthorizedOffPlatformTransactions then
		return data.fraudUseOfUnauthorizedOffPlatformTransactionsViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.VirtualEconomyAbuse then
		return data.fraudVirtualEconomyAbuseViolationLabel
	end

	logger.error({
		message = "Invalid violation type",
		violationType = violationType,
	})

	return ""
end

function getIsAlreadyOwnedError(errorType): boolean
	return errorType == PurchaseErrorType.AlreadyOwn
		or errorType == PurchaseErrorType.AlreadyPremium
		or errorType == PurchaseErrorType.AlreadySubscribed
end

function getErrorTitleIcon(errorType)
	if getIsAlreadyOwnedError(errorType) then
		return Images["icons/status/success_large"]
	end
	return Images["icons/status/error_large"]
end

function PurchaseErrorPrompt:renderNewAlertWithLocalization()
	return withLocalization({
		titleText = "IAPExperience.PurchaseError.Title.Error",
		robuxFailedPurchaseTitle = "IAPExperience.PurchaseError.Title.RobuxPurchaseFailed",
		robuxFailedPurchaseText = "IAPExperience.PurchaseError.Text.FailedRobuxPurchase",
		unknownText = "IAPExperience.PurchaseError.Text.UnknownError",
		okText = "IAPExperience.PurchaseError.Text.Ok",
		alreadyOwnText = "IAPExperience.PurchaseError.Text.AlreadyOwn",
		failedGrantText = "IAPExperience.PurchaseError.Text.FailedGrant",
		failedGrantUnknownText = "IAPExperience.PurchaseError.Text.FailedGrantUnknown",
		limitedText = "IAPExperience.PurchaseError.Text.Limited",
		notEnoughRobuxText = "IAPExperience.PurchaseError.Text.NotEnoughRobux",
		notForSaleText = "IAPExperience.PurchaseError.Text.NotForSale",
		notForSaleExperienceText = "IAPExperience.PurchaseError.Text.NotForSaleExperience",
		premiumOnlyText = "IAPExperience.PurchaseError.Text.PremiumOnly",
		thirdPartyDisabledText = "IAPExperience.PurchaseError.Text.ThirdPartyDisabled",
		under13Text = "IAPExperience.PurchaseError.Text.Under13",
		premiumPlatformUnavailable = "IAPExperience.PurchaseError.Text.PremiumPlatformUnavailable",
		alreadyPremium = "IAPExperience.PurchaseError.AlreadyPremium",
		purchaseLimitText = "IAPExperience.PurchaseError.Text.PurchaseLimit",
		parentalLimitText = "IAPExperience.PurchaseError.Text.ParentalLimit",
		alreadySubscribedTitle = "IAPExperience.PurchaseError.Title.AlreadySubscribed",
		cantSubscribeTitle = "IAPExperience.PurchaseError.Title.CantSubscribe",
		alreadySubscribedText = "IAPExperience.PurchaseError.Text.AlreadySubscribed",
		subscriptionNotForSaleText = "IAPExperience.PurchaseError.Text.SubscriptionNotForSale",
		parentalRestrictionSubscriptionText = "IAPExperience.PurchaseError.Text.ParentalRestrictionSubscription",
		subscriptionUnsupportedLocaleText = "IAPExperience.PurchaseError.Text.SubscriptionUnsupportedLocale",
		restrictedUserText = "IAPExperience.PurchaseError.Text.RestrictedUser",
		subscriptionUnsupportedPlatformText = "IAPExperience.PurchaseError.Text.SubscriptionUnsupportedPlatform",
		vpcRequiredText = "IAPExperience.PurchaseError.Text.VpcRequired",
		exceedParentalSpendLimitText = "Feature.Subscription.Message.MonthlySpendRestrictionsMonthlyLimitExceed",
		chargebackViolationLabel = "Feature.NotApproved.Label.AbuseType.Chargeback",
		fraudAbuseOfAffiliateSystemViolationLabel = "Feature.NotApproved.Label.Sublabel.FraudAbuseOfTheAffiliateSystem",
		fraudAttemptedUnauthorizedPaymentMethodUseViolationLabel = "Feature.NotApproved.Label.Sublabel.FraudAttemptedUnauthorizedPaymentMethodUse",
		fraudPaymentAbuseViolationLabel = "Feature.NotApproved.Label.Sublabel.FraudPaymentAbuse",
		fraudRepeatedRefundRequestsViolationLabel = "Feature.NotApproved.Label.Sublabel.FraudRepeatedRefundRequests",
		fraudSuspiciousAccountPatternsViolationLabel = "Feature.NotApproved.Label.Sublabel.FraudSuspiciousAccountPatterns",
		fraudSuspiciousRefundRequestsViolationLabel = "Feature.NotApproved.Label.Sublabel.FraudSuspiciousRefundRequests",
		fraudUnauthorizedPurchaseViolationLabel = "Feature.NotApproved.Label.Sublabel.FraudUnauthorizedPurchase",
		fraudUseOfUnauthorizedOffPlatformTransactionsViolationLabel = "Feature.NotApproved.Label.Sublabel.FraudUseOfUnauthorizedOffPlatformTransactions",
		fraudVirtualEconomyAbuseViolationLabel = "Feature.NotApproved.Label.Sublabel.FraudVirtualEconomyAbuse",
		economicRestrictionBaseTextHours = "IAPExperience.PurchaseError.Text.EconomicRestrictionsHours",
		economicRestrictionBaseTextDays = "IAPExperience.PurchaseError.Text.EconomicRestrictionsDays",
	})(function(data)
		return self:renderAlert(data)
	end)
end

function PurchaseErrorPrompt:render()
	return Roact.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			Alert = self:renderNewAlertWithLocalization(),
		}
	)
end

function PurchaseErrorPrompt:renderAlert(data)
	local props = self.props
	local errorLabel = props.errorType and PurchaseErrorType.toRawValue(props.errorType) or tostring(props.errorType)
	logger.debug({
		message = "Purchase Error Prompt Shown",
		errorType = tostring(props.errorType),
		errorLabel = errorLabel,
		flowType = tostring(props.flowType),
		screenHeight = props.screenSize.Y,
		screenWidth = props.screenSize.X,
		portrait = props.screenSize.X < props.screenSize.Y,
		appContext = getAppContext(),
	})
	default:logRobloxTelemetryCounter(PurchaseErrorPromptShownCounter, 1, {
		errorType = tostring(props.errorType),
		errorLabel = errorLabel,
		flowType = tostring(props.flowType),
		screenHeight = props.screenSize.Y,
		screenWidth = props.screenSize.X,
		portrait = props.screenSize.X < props.screenSize.Y,
		appContext = getAppContext(),
	})

	return Roact.createElement(InteractiveAlert, {
		anchorPoint = props.anchorPoint,
		position = props.position,
		screenSize = props.screenSize,
		title = self:getErrorTitle(data, props.errorType, props.flowType),
		titleIcon = getErrorTitleIcon(props.errorType),
		bodyText = self:getErrorMessage(data, props.errorType, props.economicRestrictionError),
		buttonStackInfo = {
			buttons = {
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = props.doneActivated,
						text = data.okText,
						inputIcon = props.doneControllerIcon,
					},
				},
			},
		},
	})
end

return PurchaseErrorPrompt