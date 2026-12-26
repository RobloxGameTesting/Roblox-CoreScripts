local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")

local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Roact = PurchasePromptDeps.Roact
local React = require(parent.React)

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local CachedPolicyService = require(parent.CachedPolicyService)
local RobloxTranslator = require(parent.RobloxTranslator)

local UIBlox = PurchasePromptDeps.UIBlox
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Images = UIBlox.App.ImageSet.Images

local IAPExperience = require(parent.IAPExperience)
local ProductPurchase = IAPExperience.ProductPurchase
local ProductPurchaseRobuxUpsell = IAPExperience.ProductPurchaseRobuxUpsell
local LeaveRobloxAlert = IAPExperience.LeaveRobloxAlert
local Animator = IAPExperience.Animator
local UnifiedProductPurchaseModal = IAPExperience.UnifiedProductPurchaseModal
local UnifiedProductPurchaseModalV2 = IAPExperience.UnifiedProductPurchaseModalV2

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local getBlackbirdUpsellBannerProductInfo = require(PurchasePrompt.Utils.getBlackbirdUpsellBannerProductInfo)
local RobloxSubscriptionFlowCompleteReason = RobloxSubscriptionPurchaseApp.RobloxSubscriptionFlowCompleteReason
local SurfaceName = RobloxSubscriptionPurchaseApp.SurfaceName
local SurfaceContext = RobloxSubscriptionPurchaseApp.SurfaceContext
local PurchaseClientSessionIdType = RobloxSubscriptionPurchaseApp.PurchaseClientSessionIdType

local SetWindowState = require(PurchasePrompt.Actions.SetWindowState)
local PurchaseFlow = require(PurchasePrompt.Enums.PurchaseFlow)
local RequestType = require(PurchasePrompt.Enums.RequestType)
local PromptState = require(PurchasePrompt.Enums.PromptState)
local WindowState = require(PurchasePrompt.Enums.WindowState)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local hideWindow = require(PurchasePrompt.Thunks.hideWindow)
local retryPurchaseAfterUpsell = require(PurchasePrompt.Thunks.retryPurchaseAfterUpsell)
local completeRequest = require(PurchasePrompt.Thunks.completeRequest)
local purchaseItem = require(PurchasePrompt.Thunks.purchaseItem)
local completePurchase = require(PurchasePrompt.Thunks.completePurchase)
local launchRobuxUpsell = require(PurchasePrompt.Thunks.launchRobuxUpsell)
local openSecuritySettings = require(PurchasePrompt.Thunks.openSecuritySettings)
local isMockingPurchases = require(PurchasePrompt.Utils.isMockingPurchases)
local connectToStore = require(PurchasePrompt.connectToStore)
local sendEvent = require(PurchasePrompt.Thunks.sendEvent)
local PublishAssetAnalytics = require(PurchasePrompt.Utils.PublishAssetAnalytics)

local ExternalEventConnection = require(PurchasePrompt.Components.Connection.ExternalEventConnection)
local LocalizationService = require(PurchasePrompt.Localization.LocalizationService)
local isGenericChallengeResponse = require(PurchasePrompt.Utils.isGenericChallengeResponse)
local SelectedRobuxPackage = require(PurchasePrompt.Utils.SelectedRobuxPackage)
local PurchasePromptLite = require(parent.PurchasePromptLite)
local ProductPurchaseSurface = PurchasePromptLite.Enums.ProductPurchaseSurface
local logUnifiedPurchaseTelemetryCounter = require(PurchasePrompt.Utils.logUnifiedPurchaseTelemetryCounter)
local emitPerformanceMetrics = require(PurchasePrompt.Utils.emitPerformanceMetrics)

local initiateUserPurchaseSettingsPrecheck = require(PurchasePrompt.Thunks.initiateUserPurchaseSettingsPrecheck)
local VerifiedParentalConsentDialog = require(parent.VerifiedParentalConsentDialog)
local verifiedParentalConsentDialog = VerifiedParentalConsentDialog.VerifiedParentalConsentDialog
local VPCModalType = require(PurchasePrompt.Enums.VPCModalType)
local Animator2 = require(script.Parent.Animator)
local SharedFlags = require(parent.SharedFlags)
local FFlagAddCursorProviderToPurchasePromptApp = SharedFlags.FFlagAddCursorProviderToPurchasePromptApp
local getUnifiedPurchaseModalType = require(PurchasePrompt.Utils.getUnifiedPurchaseModalType)
local selectProductPrice = require(PurchasePrompt.Selectors.selectProductPrice)
local selectPrice = require(PurchasePrompt.Selectors.selectPrice)
local SetPromptState = require(PurchasePrompt.Actions.SetPromptState)
local FFlagAddSurfaceAndProductTypeToPromptCounter = require(PurchasePrompt.Flags.FFlagAddSurfaceAndProductTypeToPromptCounter)

local HttpService = game:GetService("HttpService")
local SetPurchaseFlowUUID = require(PurchasePrompt.Actions.SetPurchaseFlowUUID)
local SetPostPurchaseActions = require(PurchasePrompt.Actions.SetPostPurchaseActions)
local sendUnifiedPurchaseEventLog = require(PurchasePrompt.Utils.sendUnifiedPurchaseEventLog)
local UnifiedPurchaseEventNameEnum = require(PurchasePrompt.Enums.UnifiedPurchaseEventNameEnum)
local Constants = require(PurchasePrompt.Misc.Constants)

local FFlagEnablePurchaseFlowUUIDMigration = require(PurchasePrompt.Flags.FFlagEnablePurchaseFlowUUIDMigration)

local ExperienceService = require(parent.ExperienceService).ExperienceService

local LoggingProtocol = require(parent.LoggingProtocol)

local PurchaseFlowUUIDTelemetry = require(PurchasePrompt.Events.PurchaseFlowUUIDTelemetry)
local UnifiedPurchaseTelemetry = require(PurchasePrompt.Events.UnifiedPurchaseTelemetry)
local AppContext = require(PurchasePrompt.Utils.AppContext)
local fetchCartPricing = require(PurchasePrompt.Thunks.fetchCartPricing)
local fetchInGameItemCartPricing = require(PurchasePrompt.Thunks.fetchInGameItemCartPricing)
local selectCartPricingResponse = require(PurchasePrompt.Selectors.selectCartPricingResponse)
local selectIsCartPricingFetching = require(PurchasePrompt.Selectors.selectIsCartPricingFetching)

local FFlagPurchasePromptUnifiedEventsUseOfferAdjustedPrice = SharedFlags.FFlagPurchasePromptUnifiedEventsUseOfferAdjustedPrice

local FFlagPurchasePromptGamePausedOnlyHideShownWindow = require(PurchasePrompt.Flags.FFlagPurchasePromptGamePausedOnlyHideShownWindow)
local deriveCartPricingView = IAPExperience.deriveCartPricingView

local DesktopUpsellExperiment = IAPExperience.Utility.DesktopUpsellExperiment
local ProductPurchaseModal = IAPExperience.ProductPurchaseModal
local RobuxUpsellModal = IAPExperience.RobuxUpsellModal
local RobuxUpsellModalTooExpensiveFallback = IAPExperience.RobuxUpsellModalTooExpensiveFallback

local shouldShowBlackbirdUpsell = require(PurchasePrompt.Utils.shouldShowBlackbirdUpsell)
local extended = Roact.Component:extend(script.Name)
local ProductPurchasePrompt = require(script.Parent.ProductPurchasePrompt)
local VIPServerPostPurchaseContainer = require(PurchasePrompt.Components.VIPServerPostPurchase.VIPServerPostPurchaseContainer)

local SharedFlags2 = require(parent.SharedFlags)
local GetFFlagOpenVngTosForVngRobuxUpsell = SharedFlags2.GetFFlagOpenVngTosForVngRobuxUpsell
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies
local UnifiedPurchaseModalTypeEnum = IAPExperience.Enums.UnifiedPurchaseModalTypeEnum

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(parent.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements

local FFlagAddPerformanceMetricsToUnifiedPurchaseModal = require(parent.SharedFlags).FFlagAddPerformanceMetricsToUnifiedPurchaseModal
local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs

local FFlagAddCenterDialogForUnifiedPurchaseModal = require(parent.SharedFlags).FFlagAddCenterDialogForUnifiedPurchaseModal
local FFlagUnifiedPurchaseAddSkeleton = require(parent.SharedFlags).FFlagUnifiedPurchaseAddSkeleton

local FFlagEnableSubscriptionUpsellUnifiedPurchaseEventTelemetry = require(parent.SharedFlags).FFlagEnableSubscriptionUpsellUnifiedPurchaseEventTelemetry

local defineFastFlag = game:DefineFastFlag("RemoveDelayedInputForUnifiedPurchaseModal", true)
local defineFastFlag2 = game:DefineFastFlag("PurchasePromptFixDidMountSetShown", false)

local FFlagPurchasePromptSubtitleForTimedOptions = require(parent.SharedFlags).FFlagPurchasePromptSubtitleForTimedOptions
local FFlagPurchaseModalTimedOptionExtension = require(parent.SharedFlags).FFlagPurchaseModalTimedOptionExtension

local FFlagAddOnRobloxSubscriptionUpsellSuccessCallbackToUnifiedPurchaseModal = require(parent.SharedFlags).FFlagAddOnRobloxSubscriptionUpsellSuccessCallbackToUnifiedPurchaseModal

local FFlagEnableBlackbirdUpsellImpressionGating = require(parent.SharedFlags).FFlagEnableBlackbirdUpsellImpressionGating
local BlackbirdUpsellImpressionTracker = require(PurchasePrompt.Utils.BlackbirdUpsellImpressionTracker)
local FFlagBlackbirdUpsellGateResaleAndTimedOption = require(PurchasePrompt.Flags.FFlagBlackbirdUpsellGateResaleAndTimedOption)
local FFlagSetMenuOnPurchasePrompt = require(PurchasePrompt.Flags.FFlagSetMenuOnPurchasePrompt)
local FFlagSkipBuyDelayForExperienceShop = require(PurchasePrompt.Flags.FFlagSkipBuyDelayForExperienceShop)

local FFlagPurchasePromptIgnoreConfirmWhilePurchaseInProgress = require(PurchasePrompt.Flags.FFlagPurchasePromptIgnoreConfirmWhilePurchaseInProgress)

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local FFlagVIPServerPlusUpsellUsePrivateServerUpsellSurface = require(PurchasePrompt.Flags.FFlagVIPServerPlusUpsellUsePrivateServerUpsellSurface)

local function isRelevantRequestType(requestType, p, p2)
	if
		FFlagUnifiedPurchaseAddSkeleton
		and p2 == PromptState.InitializingPurchase
		and p == PurchaseFlow.RobuxUpsellV2
	then
		return true
	end

	if p == PurchaseFlow.RobuxUpsellV2 or p == PurchaseFlow.LargeRobuxUpsell then
		return false
	end
	return requestType == RequestType.Asset
		or requestType == RequestType.Bundle
		or requestType == RequestType.GamePass
		or requestType == RequestType.Product
		or requestType == RequestType.AvatarCreationFee
		or requestType == RequestType.Experience
		or requestType == RequestType.Look
		or FFlagEnableUnifiedPurchaseFlowForDevSubs and requestType == RequestType.DeveloperSubscription
		or FFlagLuaAppsEnablePromptVIPServerPurchase and requestType == RequestType.VIPServer
end

local function isShowingVIPServerPostPurchase(props): boolean -- 3 equivalent calls inferred from this helper
	return props.promptState == PromptState.PurchaseComplete and props.requestType == RequestType.VIPServer
end

local function getIsFiatProduct(requestType, productInfo, productPrice: number): boolean -- 1 equivalent call inferred from this helper
	if FFlagEnableUnifiedPurchaseFlowForDevSubs and requestType == RequestType.DeveloperSubscription then
		return productInfo.displayPrice ~= nil and productPrice == 0
	end
	return false
end

local function promptStateToViewName(promptState) -- 1 equivalent call inferred from this helper
	local byPromptState = {
		[PromptState.RobuxUpsell] = "PurchaseModal",
		[PromptState.UpsellInProgress] = "RobuxPurchasePending",
	}
	return byPromptState[promptState]
end

function extended:init()
	self.state = {
		screenSize = Vector2.new(0, 0),
		isLuobu = false,
		analyticId = HttpService:GenerateGUID(false),
	}

	if not FFlagEnablePurchaseFlowUUIDMigration then
		self.props.setPurchaseFlowUUID(HttpService:GenerateGUID(false))
		LoggingProtocol.default:logRobloxTelemetryCounter(
			PurchaseFlowUUIDTelemetry.ProductPurchaseContainerMigrationCounter,
			1,
			{ method = "ProductPurchaseContainerInit" }
		)
	end

	coroutine.wrap(function()
		if CachedPolicyService:IsSubjectToChinaPolicies() then
			self:setState({ isLuobu = true })
		end
	end)()

	function self.emitPurchaseFlowEvent(purchase_event_type, input_type)
		local view_name = promptStateToViewName(self.props.promptState) -- inferred equivalent call
		if not view_name then
			return
		end
		local v = {
			purchase_flow_uuid = self.props.purchaseFlowUUID,
			purchase_flow = "InGameRobuxUpsell",
			view_name = view_name,
			purchase_event_type = purchase_event_type,
			input_type = input_type,
			event_metadata = HttpService:JSONEncode({
				universe_id = tostring(game.GameId),
				item_product_id = tostring(self.props.productInfo.productId),
				item_name = self.props.productInfo.name,
				price = tostring(self.props.productInfo.price),
				user_balance = tostring(self.props.accountInfo.balance) or nil,
				package_robux_amount = tostring(self.props.robuxPurchaseAmount) or nil,
			}),
		}
		self.props.onAnalyticEvent("UserPurchaseFlow", v)
	end

	function self.emitUnifiedProductPurchaseFlowEvent(event_name)
		local purchaseAnalyticsMetadata = self.props.purchaseAnalyticsMetadata or {}

		local price
		if FFlagPurchasePromptUnifiedEventsUseOfferAdjustedPrice and self.props.productPrice ~= nil then
			price = self.props.productPrice
		else
			price = purchaseAnalyticsMetadata.price
		end
		local v = {
			event_name = event_name,
			purchase_flow_uuid = purchaseAnalyticsMetadata.purchaseFlowUUID,
			product_id = purchaseAnalyticsMetadata.productId,
			product_type = purchaseAnalyticsMetadata.productType,
			product_target_id = purchaseAnalyticsMetadata.productTargetId,
			robux_price = price,
			surface = purchaseAnalyticsMetadata.surface,
			user_roblox_balance = purchaseAnalyticsMetadata.userRobuxBalance,
			salelocation_universeid = purchaseAnalyticsMetadata.saleLocationUniverseId,
			product_universeid = purchaseAnalyticsMetadata.productUniverseId,
		}
		sendUnifiedPurchaseEventLog(v)
	end

	function self.changeScreenSize(guiObject)
		if self.state.screenSize ~= guiObject.AbsoluteSize then
			self:setState({ screenSize = guiObject.AbsoluteSize })
		end
	end

	function self.isFromShopSkip(): boolean
		return self.props.productPayload ~= nil and self.props.productPayload.isFromInExperienceShop == true
	end

	function self.hasDelayedInput(): boolean
		if not defineFastFlag then
			local isTestPurchase = self.props.isTestPurchase
			if isTestPurchase then
				return false
			end
		end

		local promptState = self.props.promptState

		if
			promptState == PromptState.PromptPurchase
			and self.buyButtonUsesFoundationInputDelay
			and (not FFlagSkipBuyDelayForExperienceShop or not self.isFromShopSkip())
		then
			return true
		end

		if defineFastFlag then
			if
				FFlagSkipBuyDelayForExperienceShop
				and self.isFromShopSkip()
				and (promptState == PromptState.RobuxUpsell or promptState == PromptState.UpsellInProgress)
			then
				return false
			end
			return promptState == PromptState.PurchaseInProgress
				or promptState == PromptState.RobuxUpsell
				or promptState == PromptState.UpsellInProgress
		end

		if
			FFlagSkipBuyDelayForExperienceShop
			and self.isFromShopSkip()
			and (
				promptState == PromptState.PromptPurchase
				or promptState == PromptState.RobuxUpsell
				or promptState == PromptState.UpsellInProgress
			)
		then
			return false
		end

		return promptState == PromptState.PromptPurchase
			or promptState == PromptState.PurchaseInProgress
			or promptState == PromptState.RobuxUpsell
			or promptState == PromptState.UpsellInProgress
	end

	function self.isWindowShowAndDoneAnimating(): boolean
		return self.state.isAnimating == false
	end

	self.buyButtonUsesFoundationInputDelay = AppContext.get() == AppContext.Enum.IN_EXPERIENCE

	function self.canConfirmInput()
		if Players.LocalPlayer.GameplayPaused then
			return false
		end

		local windowShowAndDoneAnimating = self.isWindowShowAndDoneAnimating()

		if self.hasDelayedInput() then
			local flag = false
			if self.state.doneAnimatingTime then
				flag = os.clock() - self.state.doneAnimatingTime > 2.5
			end

			return windowShowAndDoneAnimating and flag
		end
		return windowShowAndDoneAnimating
	end
	function self.getConfirmButtonAction(promptState, requestType, purchaseError)
		if promptState == PromptState.None or not isRelevantRequestType(requestType) then
			return nil
		end
		if
			FFlagPurchasePromptIgnoreConfirmWhilePurchaseInProgress
			and promptState == PromptState.PurchaseInProgress
		then
			return nil
		elseif promptState == PromptState.PromptPurchase or promptState == PromptState.PurchaseInProgress then
			if self.props.isUserEligibleForUnifiedPurchaseFlow then
				local purchaseAnalyticsMetadata = self.props.purchaseAnalyticsMetadata or {}

				logUnifiedPurchaseTelemetryCounter(
					UnifiedPurchaseTelemetry.UnifiedProductPurchaseModalBuyItemButtonClickedCounter,
					purchaseAnalyticsMetadata.surface,
					purchaseAnalyticsMetadata.productType
				)

				self.emitUnifiedProductPurchaseFlowEvent(UnifiedPurchaseEventNameEnum.BuyItemModalBuyClicked)
			end
			return self.props.onBuy
		end
		if FFlagPurchasePromptIgnoreConfirmWhilePurchaseInProgress and promptState == PromptState.UpsellInProgress then
			return nil
		end

		if
			promptState == PromptState.RobuxUpsell
			or promptState == PromptState.UpsellInProgress
			or promptState == PromptState.LeaveRobloxWarning
		then
			return self.props.onRobuxUpsell
		end
		if
			promptState == PromptState.U13PaymentModal
			or promptState == PromptState.U13MonthlyThreshold1Modal
			or promptState == PromptState.U13MonthlyThreshold2Modal
			or promptState == PromptState.ParentalConsentWarningPaymentModal13To17
		then
			return self.props.onScaryModalConfirm
		elseif promptState == PromptState.Error and purchaseError == PurchaseError.TwoFactorNeededSettings then
			return self.props.onOpenSecuritySettings
		elseif isGenericChallengeResponse(purchaseError) then
			return function()
				self.props.onOpenSecuritySettings(purchaseError)
			end
		end
		return self.props.hideWindow
	end

	function self.getCancelButtonAction(promptState, requestType)
		if promptState == PromptState.None or not isRelevantRequestType(requestType) then
			return nil
		end
		return self.props.hideWindow
	end

	function self.confirmButtonPressed()
		if
			self.props.requestType == RequestType.AvatarCreationFee
			and self.props.promptState == PromptState.PromptPurchase
		then
			PublishAssetAnalytics.sendButtonClicked(
				PublishAssetAnalytics.Section.BuyItemModal,
				PublishAssetAnalytics.Element.Buy
			)
		end

		local confirmButtonAction = self.getConfirmButtonAction(
			self.props.promptState,
			self.props.requestType,
			self.props.purchaseError
		)
		if confirmButtonAction ~= nil and self.canConfirmInput() then
			confirmButtonAction()
		end
	end

	function self.launchAfterPurchaseButtonShown()
		self.emitUnifiedProductPurchaseFlowEvent(UnifiedPurchaseEventNameEnum.LaunchAfterPurchaseButtonShown)
	end

	function self.launchAfterPurchaseButtonPressed()
		self.emitUnifiedProductPurchaseFlowEvent(UnifiedPurchaseEventNameEnum.LaunchAfterPurchaseButtonClicked)
		local launchAfterPurchaseRootPlaceId = self.props.launchAfterPurchaseRootPlaceId

		local onLaunchAfterPurchase = self.props.purchaseCallbacks
			and self.props.purchaseCallbacks.onLaunchAfterPurchase
		self.confirmButtonPressed()
		task.defer(function()
			local placeId = tonumber(launchAfterPurchaseRootPlaceId)
			if placeId == nil then
				return
			end

			self.emitUnifiedProductPurchaseFlowEvent(UnifiedPurchaseEventNameEnum.ExperienceLaunchedAfterPurchase)
			if onLaunchAfterPurchase then
				onLaunchAfterPurchase()
			end
			ExperienceService:LaunchExperience({ placeId = placeId }, "PurchaseCompletionPlayButton")
		end)
	end

	function self.cancelButtonPressed()
		if
			self.props.requestType == RequestType.AvatarCreationFee
			and self.props.promptState == PromptState.PromptPurchase
		then
			PublishAssetAnalytics.sendButtonClicked(
				PublishAssetAnalytics.Section.BuyItemModal,
				PublishAssetAnalytics.Element.Cancel
			)
		end
		if self.props.isUserEligibleForUnifiedPurchaseFlow then
			logUnifiedPurchaseTelemetryCounter(
				UnifiedPurchaseTelemetry.UnifiedProductPurchaseModalCancelButtonClickedCounter,
				self.props.purchaseAnalyticsMetadata.surface,
				self.props.purchaseAnalyticsMetadata.productType
			)
		end
		local cancelButtonAction = self.getCancelButtonAction(self.props.promptState, self.props.requestType)
		if cancelButtonAction ~= nil then
			cancelButtonAction()
		end
	end

	function self.configContextActionService(windowState)
		if windowState == WindowState.Shown then
			ContextActionService:BindCoreAction(
				"ProductPurchaseConfirmButtonBind",
				function(_, userInputState, _)
					if FFlagLuaAppsEnablePromptVIPServerPurchase and isShowingVIPServerPostPurchase(self.props) then -- inferred equivalent call
						return Enum.ContextActionResult.Pass
					end
					if userInputState == Enum.UserInputState.Begin then
						self.confirmButtonPressed()
					end
				end,
				false,
				Enum.KeyCode.ButtonA
			)
			ContextActionService:BindCoreAction(
				"ProductPurchaseCancelButtonBind",
				function(_, userInputState, _)
					if FFlagLuaAppsEnablePromptVIPServerPurchase and isShowingVIPServerPostPurchase(self.props) then -- inferred equivalent call
						return Enum.ContextActionResult.Pass
					end
					if userInputState == Enum.UserInputState.Begin then
						self.cancelButtonPressed()
					end
				end,
				false,
				Enum.KeyCode.ButtonB
			)
		else
			ContextActionService:UnbindCoreAction("ProductPurchaseConfirmButtonBind")
			ContextActionService:UnbindCoreAction("ProductPurchaseCancelButtonBind")
		end
	end

	function self.getVPCModalType(promptState)
		if promptState == PromptState.EnablePurchaseVPCModal then
			return VPCModalType.toRawValue(VPCModalType.EnablePurchase)
		end
		return VPCModalType.toRawValue(VPCModalType.None)
	end

	function self.onBuyItemButtonMounted(p)
		local purchaseAnalyticsMetadata = self.props.purchaseAnalyticsMetadata or {}

		logUnifiedPurchaseTelemetryCounter(
			UnifiedPurchaseTelemetry.UnifiedProductPurchaseModalShownCounter,
			purchaseAnalyticsMetadata.surface,
			purchaseAnalyticsMetadata.productType
		)

		self.emitUnifiedProductPurchaseFlowEvent(UnifiedPurchaseEventNameEnum.BuyItemModalShown)

		if
			FFlagAddPerformanceMetricsToUnifiedPurchaseModal
			and purchaseAnalyticsMetadata
			and purchaseAnalyticsMetadata.surface
		then
			emitPerformanceMetrics(
				Constants.PerformanceMetrics.IntervalName.ProductPurchaseContainerShown,
				purchaseAnalyticsMetadata.surface
			)
		end

		if self.props.purchaseCallbacks and self.props.purchaseCallbacks.onBuyItemButtonMounted then
			self.props.purchaseCallbacks.onBuyItemButtonMounted(p)
		end
	end
end

function extended:didMount()
	local purchaseFlow = self.props.purchaseFlow
	local requestType = self.props.requestType

	if self.props.windowState == WindowState.Shown and isRelevantRequestType(requestType, purchaseFlow) then
		self:setState({ isAnimating = true })
		self.configContextActionService(self.props.windowState)

		if defineFastFlag2 then
			GuiService:SetPurchasePromptIsShown(true)
		else
			GuiService.SetPurchasePromptIsShown(true)
		end
	end
end

function extended:willUpdate(p)
	if self.props.expectedPrice ~= p.expectedPrice then
		self:setState({})
	end
end

function extended:didUpdate(p, _)
	if
		not FFlagEnablePurchaseFlowUUIDMigration
		and self.props.promptState ~= p.promptState
		and self.props.promptState == PromptState.None
	then
		local purchaseFlowUUID = HttpService:GenerateGUID(false)
		self.props.setPurchaseFlowUUID(purchaseFlowUUID)

		LoggingProtocol.default:logRobloxTelemetryCounter(
			PurchaseFlowUUIDTelemetry.ProductPurchaseContainerMigrationCounter,
			1,
			{ method = "ProductPurchaseContainerDidUpdate" }
		)
	end

	if FFlagPurchasePromptGamePausedOnlyHideShownWindow then
		if Players.LocalPlayer.GameplayPaused and self.props.windowState == WindowState.Shown then
			self.props.onAnalyticEvent("PurchasePromptGamePausedDetected", { place_id = game.PlaceId })
			self.props.hideWindow()
		end
	elseif Players.LocalPlayer.GameplayPaused then
		self.props.onAnalyticEvent("PurchasePromptGamePausedDetected", { place_id = game.PlaceId })
		self.props.hideWindow()
	end

	local purchaseFlow = self.props.purchaseFlow
	local requestType = self.props.requestType

	if p.windowState ~= self.props.windowState and isRelevantRequestType(requestType, purchaseFlow) then
		self:setState({ isAnimating = true })
		self.configContextActionService(self.props.windowState)

		GuiService:SetPurchasePromptIsShown(self.props.windowState == WindowState.Shown)

		if self.props.windowState == WindowState.Hidden then
			self.props.completeRequest()
		end
	end

	if
		requestType == RequestType.AvatarCreationFee
		and self.props.promptState == PromptState.PurchaseComplete
		and p.promptState ~= PromptState.PurchaseComplete
	then
		PublishAssetAnalytics.sendPageLoad(PublishAssetAnalytics.Section.ProcessCompleteModal)
	end

	if p.promptState ~= self.props.promptState then
		self.emitPurchaseFlowEvent("ViewShown")
	end
end

function extended:getMessageKeysFromPromptState()
	local promptState = self.props.promptState
	local productInfo = self.props.productInfo
	local purchaseError = self.props.purchaseError

	if promptState == PromptState.PurchaseComplete then
		return {
			messageText = {
				key = "CoreScripts.PurchasePrompt.PurchaseMessage.Succeeded",
				params = { ITEM_NAME = productInfo.name },
			},
			okText = { key = "CoreScripts.PurchasePrompt.Button.OK" },
			titleText = { key = "CoreScripts.PurchasePrompt.Title.BuyItem" },
		}
	elseif promptState == PromptState.U13PaymentModal then
		return {
			messageText = { key = "CoreScripts.PurchasePrompt.PurchaseDetails.ScaryModalOne" },
			okText = { key = "CoreScripts.PurchasePrompt.Button.OK" },
			titleText = { key = "CoreScripts.PurchasePrompt.Title.BuyItem" },
		}
	elseif promptState == PromptState.U13MonthlyThreshold1Modal then
		return {
			messageText = { key = "CoreScripts.PurchasePrompt.PurchaseDetails.ScaryModalTwo" },
			okText = { key = "CoreScripts.PurchasePrompt.Button.OK" },
			titleText = { key = "CoreScripts.PurchasePrompt.Title.BuyItem" },
		}
	elseif promptState == PromptState.U13MonthlyThreshold2Modal then
		return {
			messageText = { key = "CoreScripts.PurchasePrompt.PurchaseDetails.ScaryModalParental" },
			okText = { key = "CoreScripts.PurchasePrompt.Button.OK" },
			titleText = { key = "CoreScripts.PurchasePrompt.Title.BuyItem" },
		}
	elseif promptState == PromptState.ParentalConsentWarningPaymentModal13To17 then
		return {
			messageText = { key = "CoreScripts.PurchasePrompt.PurchaseDetails.ParentalConsent" },
			okText = { key = "CoreScripts.PurchasePrompt.Button.OK" },
			titleText = { key = "CoreScripts.PurchasePrompt.Title.BuyItem" },
		}
	elseif promptState == PromptState.Error then
		if purchaseError == PurchaseError.UnknownFailure then
			return {
				messageText = {
					key = LocalizationService.getErrorKey(purchaseError),
					params = { ITEM_NAME = productInfo.name },
				},
				okText = { key = "CoreScripts.PurchasePrompt.Button.OK" },
				titleText = { key = "CoreScripts.PremiumModal.Title.Error" },
			}
		elseif purchaseError == PurchaseError.TwoFactorNeededSettings or isGenericChallengeResponse(purchaseError) then
			return {
				messageText = { key = "CoreScripts.PurchasePrompt.PurchaseFailed.Enable2SVLogout" },
				okText = { key = "CoreScripts.PurchasePrompt.Button.Settings" },
				cancelText = { key = "CoreScripts.PurchasePrompt.CancelPurchase.Cancel" },
				titleText = { key = "CoreScripts.PurchasePrompt.Title.VerificationRequired" },
			}
		end

		return {
			messageText = { key = LocalizationService.getErrorKey(purchaseError) },
			okText = { key = "CoreScripts.PurchasePrompt.Button.OK" },
			titleText = { key = "CoreScripts.PremiumModal.Title.Error" },
		}
	end
end

function extended:determinePrompt()
	local purchaseFlow = self.props.purchaseFlow
	local promptState = self.props.promptState
	local requestType = self.props.requestType
	local purchaseError = self.props.purchaseError

	local productInfo = self.props.productInfo
	local accountInfo = self.props.accountInfo
	local isTestPurchase = self.props.isTestPurchase

	if self.props.windowState ~= WindowState.Shown then
		return nil
	end

	if promptState == PromptState.None or not isRelevantRequestType(
		requestType,
		purchaseFlow,
		if FFlagUnifiedPurchaseAddSkeleton then promptState else nil
	) then
		return nil
	elseif
		promptState == PromptState.PromptPurchase
		or promptState == PromptState.PurchaseInProgress
		or FFlagUnifiedPurchaseAddSkeleton and promptState == PromptState.InitializingPurchase
	then
		if self.props.isUserEligibleForUnifiedPurchaseFlow then
			local isFiatProduct = getIsFiatProduct(requestType, productInfo, self.props.productPrice) -- inferred equivalent call

			local function onBlackbirdUpsellActivated()
				self.props.setPromptState(PromptState.BlackbirdUpsellInProgress)
				self.props.setWindowState(WindowState.Suspended)

				local purchaseFlowUUID = self.props.purchaseFlowUUID
				local clientSessionId = if purchaseFlowUUID and purchaseFlowUUID ~= "" then purchaseFlowUUID else nil

				local clientSessionId2
				if clientSessionId then
					clientSessionId2 = {
						clientSessionIdType = PurchaseClientSessionIdType.PurchaseFlowUUID,
						clientSessionId = clientSessionId,
					}
				end

				local v = SurfaceName.UnifiedProductPurchaseModal

				if FFlagVIPServerPlusUpsellUsePrivateServerUpsellSurface and requestType == RequestType.VIPServer then
					v = SurfaceName.PrivateServerUpsell
				end

				RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase(
					{ showBackButton = true },
					{
						onFlowComplete = function(p)
							if p == RobloxSubscriptionFlowCompleteReason.UpsellPurchaseSucceeded then
								if
									FFlagAddOnRobloxSubscriptionUpsellSuccessCallbackToUnifiedPurchaseModal
									and self.props.purchaseCallbacks
									and self.props.purchaseCallbacks.onRobloxSubscriptionUpsellSuccess
								then
									self.props.purchaseCallbacks.onRobloxSubscriptionUpsellSuccess()
								end
								self.props.retryPurchaseAfterUpsell()
							elseif
								p == RobloxSubscriptionFlowCompleteReason.UpsellDismissed
								or p == RobloxSubscriptionFlowCompleteReason.UpsellPurchaseFailed
							then
								self.props.completeRequest()
							else
								self.props.completeRequest()
							end
						end,
						onBackButtonActivated = function()
							self.props.setPromptState(PromptState.PromptPurchase)
							self.props.setWindowState(WindowState.Shown)
						end,
					},
					nil,
					v,
					if AppContext.get() == AppContext.Enum.IN_APP then SurfaceContext.InApp else SurfaceContext.InGame,
					nil,
					if clientSessionId2 then { clientSessionId = clientSessionId2 } else nil
				)
			end

			local price = if isFiatProduct then nil else self.props.price

			local cartPricingView = deriveCartPricingView(self.props.cartPricingResponse)
			local unifiedPurchaseModalType = getUnifiedPurchaseModalType(requestType)
			local v = self.props.productPrice
			if
				not isFiatProduct
				and cartPricingView ~= nil
				and unifiedPurchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem
			then
				v = cartPricingView.priceAfterDiscount
			end

			local result = shouldShowBlackbirdUpsell(
				price,
				self.props.requestType,
				isFiatProduct,
				if FFlagBlackbirdUpsellGateResaleAndTimedOption then self.props.productPayload else nil
			)

			local blackbirdUpsellBannerProductInfo = if result and self.props.robloxSubscriptionProducts
				then getBlackbirdUpsellBannerProductInfo(self.props.robloxSubscriptionProducts)
				else nil

			local function fn(p)
				self.onBuyItemButtonMounted(p)
				if FFlagEnableSubscriptionUpsellUnifiedPurchaseEventTelemetry and blackbirdUpsellBannerProductInfo then
					self.emitUnifiedProductPurchaseFlowEvent(UnifiedPurchaseEventNameEnum.SubscriptionUpsellBannerShown)
				end
				if FFlagEnableBlackbirdUpsellImpressionGating and blackbirdUpsellBannerProductInfo then
					BlackbirdUpsellImpressionTracker.incrementImpressionCount()
				end
			end

			local onBuyItemButtonMounted
			if
				FFlagEnableSubscriptionUpsellUnifiedPurchaseEventTelemetry
				or FFlagEnableBlackbirdUpsellImpressionGating
			then
				onBuyItemButtonMounted = fn
			else
				onBuyItemButtonMounted = self.onBuyItemButtonMounted
			end

			local function onCartOfferAppliedChanged(_: boolean, p)
				if p ~= nil then
					local requestType = self.props.requestType
					if requestType == RequestType.GamePass or requestType == RequestType.Product then
						self.props.fetchInGameItemCartPricing(p)
					else
						self.props.fetchCartPricing(p)
					end
				end
			end

			if FFlagAddCenterDialogForUnifiedPurchaseModal and AppContext.get() == AppContext.Enum.IN_APP then
				return Roact.createElement(UnifiedProductPurchaseModalV2, {
					product = {
						itemIcon = productInfo.imageUrl,
						itemName = productInfo.name,
						itemRobuxCost = if isFiatProduct then nil else v,
						itemDisplayPrice = if isFiatProduct then productInfo.displayPrice else nil,
						itemPrice = price,
						model = self.props.humanoidModel,
					},
					subtitleView = if FFlagPurchasePromptSubtitleForTimedOptions then self.props.subtitleView else nil,
					buttons = {
						buyItemActivated = self.confirmButtonPressed,
						buyItemEnableInputDelayed = self.isWindowShowAndDoneAnimating()
							and self.buyButtonUsesFoundationInputDelay
							and not (FFlagSkipBuyDelayForExperienceShop and self.isFromShopSkip()),
						cancelActivated = self.cancelButtonPressed,
						isDisabled = promptState == PromptState.PurchaseInProgress,
					},
					postPurchaseActions = self.props.postPurchaseActions,
					setPostPurchaseActions = self.props.setPostPurchaseActions,
					onBuyItemButtonMounted = onBuyItemButtonMounted,
					purchaseModalType = getUnifiedPurchaseModalType(self.props.requestType),
					robuxBalanceAmount = accountInfo.balance,
					isTestPurchase = isTestPurchase,
					isLoading =
						if FFlagUnifiedPurchaseAddSkeleton then promptState == PromptState.InitializingPurchase else nil,

					isCartPricingLoading = self.props.isCartPricingLoading,
					onBlackbirdUpsellActivated = onBlackbirdUpsellActivated,
					BlackbirdUpsellBannerProductInfo = blackbirdUpsellBannerProductInfo,
					cartPricingResponse = self.props.cartPricingResponse,
					onCartOfferAppliedChanged = onCartOfferAppliedChanged,
				})
			end
			return Roact.createElement(UnifiedProductPurchaseModal, {
				product = {
					itemIcon = productInfo.imageUrl,
					itemName = productInfo.name,
					itemRobuxCost = if isFiatProduct then nil else self.props.productPrice,
					itemDisplayPrice = if isFiatProduct then productInfo.displayPrice else nil,
					itemPrice = price,
					model = self.props.humanoidModel,
				},
				buttons = {
					buyItemActivated = self.confirmButtonPressed,
					buyItemEnableInputDelayed = self.isWindowShowAndDoneAnimating()
						and self.buyButtonUsesFoundationInputDelay
						and not (FFlagSkipBuyDelayForExperienceShop and self.isFromShopSkip()),
					cancelActivated = self.cancelButtonPressed,
					isDisabled = promptState == PromptState.PurchaseInProgress,
				},
				postPurchaseActions = self.props.postPurchaseActions,
				setPostPurchaseActions = self.props.setPostPurchaseActions,
				onBuyItemButtonMounted = onBuyItemButtonMounted,
				purchaseModalType = getUnifiedPurchaseModalType(self.props.requestType),
				robuxBalanceAmount = accountInfo.balance,
				isTestPurchase = isTestPurchase,
				isMonthlyPrice = if FFlagLuaAppsEnablePromptVIPServerPurchase then productInfo.isMonthlyPrice else nil,
				isFreeWithRobloxPlus =
					if FFlagLuaAppsEnablePromptVIPServerPurchase then productInfo.isFreeWithRobloxPlus else nil,

				isCartPricingLoading = self.props.isCartPricingLoading,
				onBlackbirdUpsellActivated = onBlackbirdUpsellActivated,
				BlackbirdUpsellBannerProductInfo = blackbirdUpsellBannerProductInfo,
				cartPricingResponse = self.props.cartPricingResponse,
				onCartOfferAppliedChanged = onCartOfferAppliedChanged,
				hideUserRobuxBalance = isFiatProduct
					or (if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then self.props.purchaseAnalyticsMetadata and self.props.purchaseAnalyticsMetadata.surface == ProductPurchaseSurface.Catalog else nil),
			})
		end

		if DesktopUpsellExperiment.shouldShowNewModal() then
			return Roact.createElement(ProductPurchaseModal, {
				screenSize = self.state.screenSize,
				product = {
					itemIcon = productInfo.imageUrl,
					itemName = productInfo.name,
					itemRobuxCost = self.props.productPrice,
				},
				balanceAmount = accountInfo.balance,
				balanceAmountValid = game:DefineFastFlag("BalanceNotShowingInExperimentIssueFix", false)
					and not accountInfo.hasFailed,
				buttons = {
					isDisabled = promptState == PromptState.PurchaseInProgress,
					buyItemActivated = self.confirmButtonPressed,
					buyItemControllerIcon = self.props.isGamepadEnabled
						and "rbxasset://textures/ui/Controls/DesignSystem/ButtonA.png"
						or nil,
					buyItemIsDelayedInput = self.hasDelayedInput(),
					buyItemEnableInputDelayed = self.isWindowShowAndDoneAnimating(),
					cancelActivated = self.cancelButtonPressed,
				},
			})
		end
		return Roact.createElement(ProductPurchase, {
			screenSize = self.state.screenSize,

			isDisabled = promptState == PromptState.PurchaseInProgress,
			model = self.props.humanoidModel,
			itemIcon = productInfo.imageUrl,
			itemName = productInfo.name,
			itemRobuxCost = self.props.productPrice,
			currentBalance = accountInfo.balance,
			currentBalanceValid = not accountInfo.hasFailed,
			testPurchase = isTestPurchase,
			isDelayedInput = self.hasDelayedInput(),
			enableInputDelayed = self.isWindowShowAndDoneAnimating(),

			buyItemControllerIcon = self.props.isGamepadEnabled
				and "rbxasset://textures/ui/Controls/DesignSystem/ButtonA.png"
				or nil,
			cancelControllerIcon = self.props.isGamepadEnabled
				and "rbxasset://textures/ui/Controls/DesignSystem/ButtonB.png"
				or nil,

			buyItemActivated = self.confirmButtonPressed,
			cancelPurchaseActivated = self.cancelButtonPressed,

			isLuobu = self.state.isLuobu,
		})
	elseif promptState == PromptState.RobuxUpsell or promptState == PromptState.UpsellInProgress then
		if DesktopUpsellExperiment.shouldShowNewModal() then
			return Roact.createElement(RobuxUpsellModal, {
				screenSize = self.state.screenSize,

				product = {
					model = self.props.humanoidModel,
					itemIcon = productInfo.imageUrl,
					itemName = productInfo.name,
					itemRobuxCost = self.props.productPrice,
				},

				upsell = {
					balanceAmount = accountInfo.balance,
					robuxPurchaseAmount = self.props.robuxPurchaseAmount,
					robuxPurchaseAmountBeforeBonus = self.props.robuxAmountBeforeBonus,
					robuxPurchaseCost = self.props.robuxPurchaseCost,
				},

				buttons = {
					buyItemActivated = function()
						self.confirmButtonPressed()
						self.emitPurchaseFlowEvent("UserInput", "Buy")
					end,
					buyItemDisabled = promptState == PromptState.UpsellInProgress,
					buyItemControllerIcon = self.props.isGamepadEnabled
						and "rbxasset://textures/ui/Controls/DesignSystem/ButtonA.png"
						or nil,
					buyItemisDelayedInput = self.hasDelayedInput(),
					buyItemEnableInputDelayed = self.isWindowShowAndDoneAnimating()
						and not (FFlagSkipBuyDelayForExperienceShop and self.isFromShopSkip()),

					cancelPurchaseActivated = function()
						self.cancelButtonPressed()
						self.emitPurchaseFlowEvent("UserInput", "Cancel")
					end,
					cancelControllerIcon = self.props.isGamepadEnabled
						and "rbxasset://textures/ui/Controls/DesignSystem/ButtonB.png"
						or nil,
					opensBuyRobuxPage = DesktopUpsellExperiment.getVariant() == DesktopUpsellExperiment.variants.OpenRobuxStore,
				},
			})
		end
		return Roact.createElement(ProductPurchaseRobuxUpsell, {
			screenSize = self.state.screenSize,

			isDisabled = promptState == PromptState.UpsellInProgress,
			model = self.props.humanoidModel,
			itemIcon = productInfo.imageUrl,
			itemName = productInfo.name,
			itemRobuxCost = self.props.productPrice,
			robuxPurchaseAmount = self.props.robuxPurchaseAmount,
			robuxPurchaseAmountBeforeBonus = self.props.robuxAmountBeforeBonus,
			balanceAmount = accountInfo.balance,

			isDelayedInput = self.hasDelayedInput(),
			enableInputDelayed = self.isWindowShowAndDoneAnimating()
				and not (FFlagSkipBuyDelayForExperienceShop and self.isFromShopSkip()),

			buyItemControllerIcon = self.props.isGamepadEnabled
				and "rbxasset://textures/ui/Controls/DesignSystem/ButtonA.png"
				or nil,
			cancelControllerIcon = self.props.isGamepadEnabled
				and "rbxasset://textures/ui/Controls/DesignSystem/ButtonB.png"
				or nil,

			buyItemActivated = function()
				self.confirmButtonPressed()
				self.emitPurchaseFlowEvent("UserInput", "Buy")
			end,
			cancelPurchaseActivated = function()
				self.cancelButtonPressed()
				self.emitPurchaseFlowEvent("UserInput", "Cancel")
			end,
			isLuobu = self.state.isLuobu,
			isVng = GetFFlagOpenVngTosForVngRobuxUpsell() and getAppFeaturePolicies().getShowVNGTosForRobuxUpsell(),
		})
	elseif promptState == PromptState.LeaveRobloxWarning then
		return Roact.createElement(LeaveRobloxAlert, {
			screenSize = self.state.screenSize,

			cancelActivated = self.cancelButtonPressed,
			continueActivated = self.confirmButtonPressed,
		})
	end
	if FFlagLuaAppsEnablePromptVIPServerPurchase and isShowingVIPServerPostPurchase(self.props) then -- inferred equivalent call
		return React.createElement(VIPServerPostPurchaseContainer, {
			onClose = self.props.hideWindow,
		})
	end
	if promptState == PromptState.PurchaseComplete and requestType == RequestType.AvatarCreationFee then
		return Roact.createElement(InteractiveAlert, {
			bodyText = RobloxTranslator:FormatByKey("CoreScripts.PublishAvatarPrompt.PurchaseCompleteDescription"),
			buttonStackInfo = {
				buttons = {
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							onActivated = self.confirmButtonPressed,
							text = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.ResultModalOk"),
							inputIcon = self.props.isGamepadEnabled
								and "rbxasset://textures/ui/Controls/DesignSystem/ButtonA.png"
								or nil,
						},
					},
				},
			},
			screenSize = self.state.screenSize,
			title = RobloxTranslator:FormatByKey("CoreScripts.BulkPurchasePrompt.CompletedPrompt.SuccessHeading"),
		})
	end
	if
		promptState == PromptState.Error and purchaseError == PurchaseError.TwoFactorNeededSettings
		or isGenericChallengeResponse(purchaseError)
	then
		return React.createElement(ProductPurchasePrompt, {
			screenSize = self.state.screenSize,
			titleIcon = Images["icons/status/error_large"],
			promptState = promptState,
			productInfo = productInfo,
			purchaseError = purchaseError,
			economicRestrictionError = self.props.economicRestrictionError or {},
			isGamepadEnabled = self.props.isGamepadEnabled,
			cancelButtonPressed = self.cancelButtonPressed,
			confirmButtonPressed = self.confirmButtonPressed,
			includeCancelButton = true,
			isGenericChallengeResponse = isGenericChallengeResponse,
			useUnifiedPurchaseCompletionModal = self.props.isUserEligibleForUnifiedPurchaseFlow,
			surface = if FFlagAddSurfaceAndProductTypeToPromptCounter
				then self.props.purchaseAnalyticsMetadata and self.props.purchaseAnalyticsMetadata.surface
				else nil,

			productType = if FFlagAddSurfaceAndProductTypeToPromptCounter
				then self.props.purchaseAnalyticsMetadata and self.props.purchaseAnalyticsMetadata.productType
				else nil,
		})
	end
	if promptState == PromptState.EnablePurchaseVPCModal then
		return Roact.createElement(Animator, {
			shouldAnimate = true,
			shouldShow = promptState == PromptState.EnablePurchaseVPCModal,
			renderChildren = function()
				return Roact.createElement(verifiedParentalConsentDialog, {
					screenSize = self.state.screenSize,
					isActionable = false,
					modalType = self.getVPCModalType(promptState),
					onDismiss = function()
						self.confirmButtonPressed()
					end,
				})
			end,
		})
	end
	if
		promptState == PromptState.Error
		and purchaseError == PurchaseError.NotEnoughRobuxXbox
		and DesktopUpsellExperiment.shouldShowNewModal()
	then
		return Roact.createElement(RobuxUpsellModalTooExpensiveFallback, {
			screenSize = self.state.screenSize,
			product = {
				itemIcon = productInfo.imageUrl,
				itemName = productInfo.name,
				itemRobuxCost = self.props.productPrice,
			},
			balanceAmount = accountInfo.balance,
			doneActivated = function()
				self.cancelButtonPressed()
				self.emitPurchaseFlowEvent("UserInput", "Cancel")
			end,
		})
	end

	local flag = promptState == PromptState.PurchaseComplete and self.props.launchAfterPurchaseRootPlaceId ~= nil

	return React.createElement(ProductPurchasePrompt, {
		screenSize = self.state.screenSize,
		promptState = promptState,
		productInfo = productInfo,
		purchaseError = purchaseError,
		economicRestrictionError = self.props.economicRestrictionError or {},
		isGamepadEnabled = self.props.isGamepadEnabled,
		cancelButtonPressed = self.cancelButtonPressed,
		confirmButtonPressed = self.confirmButtonPressed,
		includeCancelButton = false,
		isGenericChallengeResponse = isGenericChallengeResponse,
		useUnifiedPurchaseCompletionModal = self.props.isUserEligibleForUnifiedPurchaseFlow,
		isMultiItem = getUnifiedPurchaseModalType(self.props.requestType) == UnifiedPurchaseModalTypeEnum.MultiItem,
		timedOptionDays = if FFlagPurchasePromptSubtitleForTimedOptions then self.props.timedOptionDays else nil,
		completionMessage = if FFlagPurchaseModalTimedOptionExtension then self.props.completionMessage else nil,

		launchAfterPurchaseButtonPressed = if flag then self.launchAfterPurchaseButtonPressed else nil,

		launchAfterPurchaseButtonShown = if flag then self.launchAfterPurchaseButtonShown else nil,

		surface = if FFlagAddSurfaceAndProductTypeToPromptCounter
			then self.props.purchaseAnalyticsMetadata and self.props.purchaseAnalyticsMetadata.surface
			else nil,

		productType = if FFlagAddSurfaceAndProductTypeToPromptCounter
			then self.props.purchaseAnalyticsMetadata and self.props.purchaseAnalyticsMetadata.productType
			else nil,
	})
end

function extended:render()
	local promptState = self.props.promptState
	local prompt = self:determinePrompt()

	if FFlagSetMenuOnPurchasePrompt then
		if prompt ~= nil then
			self.menuOpenedBySelf = true
		end
		GuiService:SetMenuIsOpen(prompt ~= nil, "ProductPurchaseContainer")
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		[Roact.Change.AbsoluteSize] = self.changeScreenSize,
		BackgroundTransparency = 1,
	}, {
		Animator = Roact.createElement(Animator2, {
			shouldShow = self.props.windowState == WindowState.Shown,
			onShown = function()
				if
					self.props.requestType == RequestType.AvatarCreationFee
					and promptState == PromptState.PromptPurchase
				then
					PublishAssetAnalytics.sendPageLoad(PublishAssetAnalytics.Section.BuyItemModal)
				end
				self:setState({
					isAnimating = false,
					doneAnimatingTime = os.clock(),
				})
			end,
			onHidden = function()
				self:setState({ isAnimating = nil, doneAnimatingTime = nil })
			end,
			skipAnimation = self.props.isUserEligibleForUnifiedPurchaseFlow,
			[Roact.Ref] = self.animatorRef,
		}, {
			Prompt = prompt,
			ModalFix = prompt ~= nil and Roact.createElement("ImageButton", {
				BackgroundTransparency = 0,
				Modal = true,
				Size = UDim2.new(0, 0, 0, 0),
			}) or nil,
		}),
		OnCoreGuiMenuOpened = Roact.createElement(ExternalEventConnection, {
			event = GuiService.MenuOpened,
			callback = function()
				if FFlagSetMenuOnPurchasePrompt and self.menuOpenedBySelf then
					self.menuOpenedBySelf = false
					return
				end
				if self.props.hideWindow then
					self.props.hideWindow()
				end
			end,
		}),
		OnUserGuiRenderingChanged = Roact.createElement(ExternalEventConnection, {
			event = CoreGui.UserGuiRenderingChanged,
			callback = function(a, b)
				if not a or not b then
					self.props.hideWindow()
				end
			end,
		}),
	})
end

local function mapStateToProps(data)
	local mockingPurchases = isMockingPurchases(data.promptRequest.requestType)

	local desktopUpsellExpVariant = if data.abVariations then data.abVariations.DesktopUpsellExpVariant else nil

	return {
		purchaseFlowUUID = data.purchaseFlowUUID,
		purchaseFlow = data.purchaseFlow,
		promptState = data.promptState,
		requestType = data.promptRequest.requestType,
		humanoidModel = data.promptRequest.humanoidModel,
		expectedPrice = data.promptRequest.expectedPrice,
		windowState = data.windowState,
		purchaseError = data.purchaseError,
		economicRestrictionError = data.economicRestrictionError,
		productInfo = data.productInfo,
		accountInfo = data.accountInfo,
		robuxPurchaseAmount = SelectedRobuxPackage.getRobuxPurchaseAmount(data),
		robuxAmountBeforeBonus = SelectedRobuxPackage.getRobuxAmountBeforeBonus(data),
		robuxPurchaseCost = SelectedRobuxPackage.getPrice(data),
		isTestPurchase = mockingPurchases,
		isGamepadEnabled = data.gamepadEnabled,
		desktopUpsellExpVariant = desktopUpsellExpVariant,
		postPurchaseActions = data.postPurchaseActions,
		purchaseCallbacks = data.purchaseCallbacks,
		isUserEligibleForUnifiedPurchaseFlow = data.isUserEligibleForUnifiedPurchaseFlow,
		purchaseAnalyticsMetadata = data.purchaseAnalyticsMetadata,
		productPrice = selectProductPrice(data),
		price = if selectPrice then selectPrice(data) else nil,
		timedOptionDays = if FFlagPurchasePromptSubtitleForTimedOptions and data.productPayload
			then data.productPayload.timedOptionDays
			else nil,

		completionMessage = if FFlagPurchaseModalTimedOptionExtension and data.purchaseOptions
			then data.purchaseOptions.completionMessage
			else nil,

		launchAfterPurchaseRootPlaceId = if data.purchaseOptions and data.purchaseOptions.launchAfterPurchaseRootPlaceId ~= nil and data.purchaseOptions.launchAfterPurchaseRootPlaceId ~= ""
			then data.purchaseOptions.launchAfterPurchaseRootPlaceId
			else nil,

		robloxSubscriptionProducts = data.robloxSubscriptionProducts,
		productPayload = if FFlagBlackbirdUpsellGateResaleAndTimedOption or FFlagSkipBuyDelayForExperienceShop
			then data.productPayload
			else nil,

		cartPricingResponse = selectCartPricingResponse(data),
		isCartPricingLoading = selectIsCartPricingFetching(data),
	}
end

local function mapDispatchToProps(callback)
	return {
		setPurchaseFlowUUID = function(purchaseFlowUUID)
			callback(SetPurchaseFlowUUID(purchaseFlowUUID))
		end,
		onBuy = function()
			callback(purchaseItem())
		end,
		completePurchase = function()
			callback(completePurchase())
		end,
		onScaryModalConfirm = function()
			callback(launchRobuxUpsell())
		end,
		onOpenSecuritySettings = function(purchaseError: string?)
			if purchaseError then
				callback(openSecuritySettings(purchaseError))
			else
				callback(openSecuritySettings())
			end
		end,
		onRobuxUpsell = function()
			callback(initiateUserPurchaseSettingsPrecheck())
		end,
		hideWindow = function()
			callback(hideWindow())
		end,
		retryPurchaseAfterUpsell = function()
			callback(retryPurchaseAfterUpsell())
		end,
		setWindowState = function(windowState)
			callback(SetWindowState(windowState))
		end,
		completeRequest = function()
			if FFlagAddCursorProviderToPurchasePromptApp then
				GuiService.SelectedCoreObject = nil
			end
			callback(completeRequest())
		end,
		onAnalyticEvent = function(a, b)
			callback(sendEvent(a, b))
		end,
		setPostPurchaseActions = function(postPurchaseActions)
			callback(SetPostPurchaseActions(postPurchaseActions))
		end,
		setPromptState = function(promptState)
			callback(SetPromptState(promptState))
		end,
		fetchCartPricing = function(p)
			callback(fetchCartPricing(p))
		end,
		fetchInGameItemCartPricing = function(p)
			callback(fetchInGameItemCartPricing(p))
		end,
	}
end

extended = connectToStore(mapStateToProps, mapDispatchToProps)(extended)

return extended