local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")

local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Roact = PurchasePromptDeps.Roact

local IAPExperience = PurchasePromptDeps.IAPExperience
local RobuxUpsellFlow = IAPExperience.PurchaseFlow.RobuxUpsellFlow
local RobuxUpsellFlowState = IAPExperience.PurchaseFlow.RobuxUpsellFlowState
local U13ConfirmType = IAPExperience.PurchaseFlow.U13ConfirmType
local ManageRecommendationsInputOwner = IAPExperience.ManageRecommendationsInputOwner

local FFlagPurchasePromptVLOPUpsellSettingsEntryPoint = IAPExperience.Flags.FFlagPurchasePromptVLOPUpsellSettingsEntryPoint

local FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint = IAPExperience.Flags.FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint
local PurchaseErrorType = IAPExperience.PurchaseFlow.PurchaseErrorType
local RobuxUpsell = require(PurchasePrompt.Models.RobuxUpsell)

local PromptState = require(PurchasePrompt.Enums.PromptState)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local VPCModalType = require(PurchasePrompt.Enums.VPCModalType)
local AppContext = require(PurchasePrompt.Utils.AppContext)

local RobuxUpsellOverlay = Roact.PureComponent:extend(script.Name)

local GetFFlagDisablePurchasePromptFunctionForMaquettes = require(PurchasePrompt.Flags.GetFFlagDisablePurchasePromptFunctionForMaquettes)
local PaymentPlatform = require(PurchasePrompt.Enums.PaymentPlatform)
local getPaymentPlatform = require(PurchasePrompt.Utils.getPaymentPlatform)
local getUnifiedPurchaseModalType = require(PurchasePrompt.Utils.getUnifiedPurchaseModalType)
local isAvatarItemPurchase = require(PurchasePrompt.Utils.isAvatarItemPurchase)
local emitPerformanceMetrics = require(PurchasePrompt.Utils.emitPerformanceMetrics)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local UnifiedPurchaseTelemetry = require(PurchasePrompt.Events.UnifiedPurchaseTelemetry)
local logUnifiedPurchaseTelemetryCounter = require(PurchasePrompt.Utils.logUnifiedPurchaseTelemetryCounter)
local sendUnifiedPurchaseEventLog = require(PurchasePrompt.Utils.sendUnifiedPurchaseEventLog)
local deriveUnifiedPurchaseEventRobuxPrice = require(PurchasePrompt.Utils.deriveUnifiedPurchaseEventRobuxPrice)
local UnifiedPurchaseEventNameEnum = require(PurchasePrompt.Enums.UnifiedPurchaseEventNameEnum)
local Constants = require(PurchasePrompt.Misc.Constants)
local HttpService = game:GetService("HttpService")
local FFlagFixCountersForUpsellModalShown = require(PurchasePrompt.Flags.FFlagFixCountersForUpsellModalShown)

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(parent.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements

local FFlagAddPerformanceMetricsToUnifiedPurchaseModal = require(parent.SharedFlags).FFlagAddPerformanceMetricsToUnifiedPurchaseModal
local FFlagSkipBuyDelayForExperienceShop = require(PurchasePrompt.Flags.FFlagSkipBuyDelayForExperienceShop)

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local IAPExperience2 = require(parent.IAPExperience)

function RobuxUpsellOverlay:init()
	function self.shouldUseDelayedInput(): boolean
		if FFlagSkipBuyDelayForExperienceShop and self.props.isFromInExperienceShop then
			return false
		end
		return true
	end

	self.state = {
		canAcceptInput = not self.shouldUseDelayedInput(),
	}

	function self.dispatchFetchPurchaseWarning()
		local props = self.props

		if self.props.useUnifiedProductPurchaseModal then
			local purchaseAnalyticsMetadata = self.props.purchaseAnalyticsMetadata or {}
			logUnifiedPurchaseTelemetryCounter(
				UnifiedPurchaseTelemetry.UnifiedRobuxUpsellModalBuyButtonClickedCounter,
				purchaseAnalyticsMetadata.surface,
				purchaseAnalyticsMetadata.productType
			)
			self:emitUnifiedPurchaseTelemetry(UnifiedPurchaseEventNameEnum.RobuxUpsellModalBuyClicked)
		end
		return self.props.dispatchFetchPurchaseWarning(props.robuxProviderId)
	end

	function self.promptRobuxPurchase()
		local props = self.props
		self.props.promptRobuxPurchase(self.props.networking, props.robuxProviderId, props.robuxProductId)
	end

	function self.onDelayedInputComplete()
		self:setState({ canAcceptInput = true })
	end

	function self.canAcceptInput()
		local state = self.state

		if Players and Players.LocalPlayer and Players.LocalPlayer.GameplayPaused then
			return false
		end

		return state.canAcceptInput
	end

	function self.confirmButtonPressed()
		local props = self.props
		local promptState = props.promptState
		local purchaseError = props.purchaseError

		if not self.canAcceptInput() then
			return
		end

		if promptState == PromptState.RobuxUpsell then
			props.dispatchFetchPurchaseWarning()
		elseif promptState == PromptState.LargeRobuxUpsell then
			props.openRobuxStore()
		elseif
			promptState == PromptState.U13PaymentModal
			or promptState == PromptState.U13MonthlyThreshold1Modal
			or promptState == PromptState.U13MonthlyThreshold2Modal
			or promptState == PromptState.ParentalConsentWarningPaymentModal13To17
		then
			props.promptRobuxPurchase()
		elseif promptState == PromptState.PurchaseComplete then
			props.endPurchase()
		elseif promptState == PromptState.Error then
			if
				purchaseError == PurchaseError.TwoFactorNeeded
				or purchaseError == PurchaseError.TwoFactorNeededSettings
			then
				props.openSecuritySettings()
				return
			end
			props.endPurchase()
		end
	end

	function self.cancelButtonPressed()
		local props = self.props

		props.endPurchase()
	end

	function self.onBuyItemButtonMounted(_)
		local purchaseAnalyticsMetadata = self.props.purchaseAnalyticsMetadata or {}
		if FFlagFixCountersForUpsellModalShown then
			logUnifiedPurchaseTelemetryCounter(
				UnifiedPurchaseTelemetry.UnifiedRobuxUpsellModalShownCounter,
				purchaseAnalyticsMetadata.surface,
				purchaseAnalyticsMetadata.productType
			)
		else
			logUnifiedPurchaseTelemetryCounter(
				UnifiedPurchaseTelemetry.UnifiedRobuxUpsellModalBuyButtonClickedCounter,
				purchaseAnalyticsMetadata.surface,
				purchaseAnalyticsMetadata.productType
			)
		end
		self:emitUnifiedPurchaseTelemetry(UnifiedPurchaseEventNameEnum.RobuxUpsellModalShown)

		if
			FFlagAddPerformanceMetricsToUnifiedPurchaseModal
			and purchaseAnalyticsMetadata
			and purchaseAnalyticsMetadata.surface
		then
			emitPerformanceMetrics(
				Constants.PerformanceMetrics.IntervalName.RobuxUpsellModalShown,
				purchaseAnalyticsMetadata.surface
			)
		end
	end
end

function RobuxUpsellOverlay:didMount()
	ContextActionService:BindCoreAction(
		"ProductPurchaseConfirmButtonBind",
		function(_, userInputState, _)
			if
				(
					FFlagPurchasePromptVLOPUpsellSettingsEntryPoint
					or FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint
				)
				and ManageRecommendationsInputOwner.ownsInput(GuiService.SelectedCoreObject)
			then
				return Enum.ContextActionResult.Pass
			end
			if userInputState == Enum.UserInputState.Begin then
				self.confirmButtonPressed()
			end
			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.KeyCode.ButtonA
	)
	ContextActionService:BindCoreAction(
		"ProductPurchaseCancelButtonBind",
		function(_, userInputState, _)
			if
				(
					FFlagPurchasePromptVLOPUpsellSettingsEntryPoint
					or FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint
				)
				and ManageRecommendationsInputOwner.isOpen()
			then
				return Enum.ContextActionResult.Pass
			end
			if userInputState == Enum.UserInputState.Begin then
				self.cancelButtonPressed()
			end
			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.KeyCode.ButtonB
	)
end

function RobuxUpsellOverlay:willUnmount()
	ContextActionService:UnbindCoreAction("ProductPurchaseConfirmButtonBind")
	ContextActionService:UnbindCoreAction("ProductPurchaseCancelButtonBind")
end

function RobuxUpsellOverlay:getFlowState()
	local props = self.props

	local promptState = props.promptState
	local purchaseError = props.purchaseError

	if promptState == PromptState.RobuxUpsell then
		return RobuxUpsellFlowState.PurchaseModal
	elseif promptState == PromptState.LargeRobuxUpsell then
		return RobuxUpsellFlowState.LargeRobuxPurchaseModal
	elseif promptState == PromptState.PurchaseInProgress then
		return RobuxUpsellFlowState.ItemPurchasePending
	elseif promptState == PromptState.UpsellInProgress then
		return RobuxUpsellFlowState.RobuxPurchasePending
	elseif promptState == PromptState.PollingBalance then
		return RobuxUpsellFlowState.RobuxGrantPending
	elseif promptState == PromptState.U13PaymentModal then
		return RobuxUpsellFlowState.PurchaseWarning
	elseif promptState == PromptState.U13MonthlyThreshold1Modal then
		return RobuxUpsellFlowState.PurchaseWarning
	elseif promptState == PromptState.U13MonthlyThreshold2Modal then
		return RobuxUpsellFlowState.PurchaseWarning
	elseif promptState == PromptState.PurchaseComplete then
		return RobuxUpsellFlowState.Success
	elseif promptState == PromptState.LeaveRobloxWarning then
		return RobuxUpsellFlowState.LeaveRobloxWarning
	elseif promptState == PromptState.EnablePurchaseVPCModal then
		return RobuxUpsellFlowState.PurchaseVPCModal
	elseif promptState == PromptState.Error then
		if purchaseError == PurchaseError.TwoFactorNeeded or purchaseError == PurchaseError.TwoFactorNeededSettings then
			return RobuxUpsellFlowState.TwoStepRequired
		end
		return RobuxUpsellFlowState.Error
	end

	return RobuxUpsellFlowState.None
end

function RobuxUpsellOverlay:getU13ConfirmType()
	local props = self.props

	local promptState = props.promptState

	if promptState == PromptState.U13PaymentModal then
		return U13ConfirmType.U13PaymentModal
	elseif promptState == PromptState.U13MonthlyThreshold1Modal then
		return U13ConfirmType.U13MonthlyThreshold1Modal
	elseif promptState == PromptState.U13MonthlyThreshold2Modal then
		return U13ConfirmType.U13MonthlyThreshold2Modal
	elseif promptState == PromptState.ParentalConsentWarningPaymentModal13To17 then
		return U13ConfirmType.ParentalConsentWarningPaymentModal13To17
	end

	return U13ConfirmType.None
end

function RobuxUpsellOverlay:getErrorType()
	local props = self.props

	if props.purchaseError == PurchaseError.AlreadyOwn then
		return PurchaseErrorType.AlreadyOwn
	elseif
		props.purchaseError == PurchaseError.NotEnoughRobux
		or props.purchaseError == PurchaseError.NotEnoughRobuxXbox
		or props.purchaseError == PurchaseError.NotEnoughRobuxNoUpsell
	then
		if props.useUnifiedProductPurchaseModal and AppContext.get() == AppContext.Enum.IN_APP then
			return PurchaseErrorType.NotEnoughRobuxInApp
		end
		return PurchaseErrorType.NotEnoughRobux
	elseif props.purchaseError == PurchaseError.Limited then
		return PurchaseErrorType.Limited
	elseif props.purchaseError == PurchaseError.NotForSale then
		return PurchaseErrorType.NotForSale
	elseif props.purchaseError == PurchaseError.NotForSaleHere then
		return PurchaseErrorType.NotForSaleExperience
	elseif props.purchaseError == PurchaseError.PremiumOnly then
		return PurchaseErrorType.PremiumOnly
	elseif props.purchaseError == PurchaseError.ThirdPartyDisabled then
		return PurchaseErrorType.ThirdPartyDisabled
	elseif props.purchaseError == PurchaseError.Under13 then
		return PurchaseErrorType.Under13
	elseif props.purchaseError == PurchaseError.InvalidFunds then
		return PurchaseErrorType.FailedGrant
	elseif props.purchaseError == PurchaseError.InvalidFundsUnknown then
		return PurchaseErrorType.FailedGrantUnknown
	elseif props.purchaseError == PurchaseError.EconomicRestriction then
		return PurchaseErrorType.EconomicRestriction
	end

	return PurchaseErrorType.Unknown
end

function RobuxUpsellOverlay:getVPCModalType()
	local props = self.props

	local promptState = props.promptState

	if promptState == PromptState.EnablePurchaseVPCModal then
		return VPCModalType.toRawValue(VPCModalType.EnablePurchase)
	end

	return VPCModalType.toRawValue(VPCModalType.None)
end

function RobuxUpsellOverlay:emitUnifiedPurchaseTelemetry(event_name)
	local props = self.props

	local purchaseAnalyticsMetadata = props.purchaseAnalyticsMetadata or {}

	local robux_price = deriveUnifiedPurchaseEventRobuxPrice(props.cartPricingResponse, purchaseAnalyticsMetadata.price)

	local v = {
		event_name = event_name,
		purchase_flow_uuid = purchaseAnalyticsMetadata.purchaseFlowUUID,
		product_id = purchaseAnalyticsMetadata.productId,
		product_type = purchaseAnalyticsMetadata.productType,
		product_target_id = purchaseAnalyticsMetadata.productTargetId,
		robux_price = robux_price,
		surface = purchaseAnalyticsMetadata.surface,
		user_roblox_balance = purchaseAnalyticsMetadata.userRobuxBalance,
		salelocation_universeid = purchaseAnalyticsMetadata.saleLocationUniverseId,
		product_universeid = purchaseAnalyticsMetadata.productUniverseId,
		event_metadata = HttpService:JSONEncode({
			upsell_robux_package_id = props.robuxProductId,
			upsell_robux_package_amount = props.iapRobuxAmount,
		}),
	}
	sendUnifiedPurchaseEventLog(v)
end

function RobuxUpsellOverlay:render()
	local props = self.props
	local externalSettings = ExternalSettings.new()

	return Roact.createElement(RobuxUpsellFlow, {
		screenSize = props.screenSize,

		shouldAnimate = true,
		isDelayedInput = self.shouldUseDelayedInput(),
		onDelayedInputComplete = self.onDelayedInputComplete,

		model = props.humanoidModel,
		itemIcon = props.itemIcon,
		itemProductId = props.itemProductId,
		itemName = props.itemName,
		itemRobuxCost = props.itemRobuxCost,
		virtualItemPrice = props.virtualItemPrice,

		iapCostStr = props.iapCostStr,
		iapRobuxAmount = props.iapRobuxAmount,
		beforeRobuxBalance = props.beforeRobuxBalance,

		useUpsellSuggestions = props.useUpsellSuggestions,
		upsellSuggestions = props.upsellSuggestions,
		selectedUpsellIndex = props.selectedUpsellIndex,
		onUpsellSuggestionsSelected = props.onUpsellSuggestionsSelected,
		virtualItemBadgeType = props.virtualItemBadgeType,

		useUnifiedProductPurchaseModal = props.useUnifiedProductPurchaseModal,
		unifiedProductPurchaseModalType = getUnifiedPurchaseModalType(props.requestType),
		onBuyItemButtonMounted = self.onBuyItemButtonMounted,

		hideUserRobuxBalance = if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
			then props.purchaseAnalyticsMetadata and props.purchaseAnalyticsMetadata.surface == "Catalog"
			else nil,

		isMarketplacePurchase =
			if FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint then isAvatarItemPurchase(props.requestType) else nil,

		cartPricingResponse = props.cartPricingResponse,
		collectibleItemId = props.collectibleItemId,
		isCartPricingLoading = props.isCartPricingLoading,
		onCartOfferAppliedChanged = props.onCartOfferAppliedChanged,
		postPurchaseActions = props.postPurchaseActions,
		setPostPurchaseActions = props.setPostPurchaseActions,
		onRobloxPlusButtonActivated = props.onRobloxPlusButtonActivated,
		robloxPlusDiscountPercentage = props.robloxPlusDiscountPercentage,
		isMonthlyPrice = if FFlagLuaAppsEnablePromptVIPServerPurchase then props.isMonthlyPrice else nil,

		purchaseState = self:getFlowState(),
		errorType = self:getErrorType(),
		economicRestrictionError = props.economicRestrictionError,
		u13ConfirmType = self:getU13ConfirmType(),
		purchaseVPCType = self:getVPCModalType(),

		acceptControllerIcon = props.isGamepadEnabled and "rbxasset://textures/ui/Controls/DesignSystem/ButtonA.png"
			or nil,
		cancelControllerIcon = props.isGamepadEnabled and "rbxasset://textures/ui/Controls/DesignSystem/ButtonB.png"
			or nil,

		purchaseRobux = self.dispatchFetchPurchaseWarning,
		acceptPurchaseWarning = self.promptRobuxPurchase,
		openBuyRobux = props.openRobuxStore,
		showTermsOfUse = props.openTermsOfUse,
		openSecuritySettings = props.openSecuritySettings,
		cancelPurchase = props.endPurchase,
		flowComplete = props.endPurchase,

		onAnalyticEvent = props.onAnalyticEvent,
		eventPrefix = "InGame",
		isQuest = GetFFlagDisablePurchasePromptFunctionForMaquettes()
			and getPaymentPlatform(externalSettings.getPlatform()) == PaymentPlatform.Maquettes,
	})
end

return RobuxUpsellOverlay