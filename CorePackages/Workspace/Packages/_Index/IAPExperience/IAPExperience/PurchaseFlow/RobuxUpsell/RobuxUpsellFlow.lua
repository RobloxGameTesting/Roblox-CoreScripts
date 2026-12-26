local HttpService = game:GetService("HttpService")
local ContextActionService = game:GetService("ContextActionService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)

local RobuxUpsellFlowState = require(parent.RobuxUpsellFlowState)

local VirtualItemBadgeType = require(parent3.Enums.VirtualItemBadgeType)

local Animator = require(parent3.Generic.Animator)
local Constants = require(parent3.Generic.Constants)
local LoadingOverlay = require(parent3.Generic.LoadingOverlay)
local LoadingOverlayState = require(parent3.Generic.LoadingOverlayState)
local PurchaseErrorPrompt = require(parent3.Generic.PurchaseErrorPrompt)
local PurchaseErrorType = require(parent3.Enums.PurchaseErrorType)
local U13ConfirmPrompt = require(parent3.Generic.U13ConfirmPrompt)
local TwoStepReqPrompt = require(parent3.Generic.TwoStepReqPrompt)
local InsufficientRobuxPrompt = require(parent3.Generic.InsufficientRobuxPrompt)

local InsufficientRobuxProductPrompt = require(parent3.ProductPurchaseRobuxUpsell.InsufficientRobuxProductPrompt)
local LeaveRobloxPrompt = require(parent3.Generic.LeaveRobloxPrompt)
local RobuxUpsellSuccessPrompt = require(parent3.ProductPurchaseRobuxUpsell.RobuxUpsellSuccessPrompt)
local RobuxUpsellPrompt = require(parent3.ProductPurchaseRobuxUpsell.RobuxUpsellPrompt)
local RobuxUpsellModal = require(parent3.ProductPurchaseRobuxUpsell.v2.RobuxUpsellModal)

local RobuxUpsellModalMultiplePackage = require(parent3.ProductPurchaseRobuxUpsell.v2.RobuxUpsellModalMultiplePackage)

local RobuxUpsellModalTooExpensive = require(parent3.ProductPurchaseRobuxUpsell.v2.RobuxUpsellModalTooExpensive)

local RobuxUpsellModalTooExpensiveFallback = require(parent3.ProductPurchaseRobuxUpsell.v2.RobuxUpsellModalTooExpensiveFallback)
local UnifiedRobuxUpsellModal = require(parent3.ProductPurchaseRobuxUpsell.v3.UnifiedRobuxUpsellModal)

local UnifiedRobuxUpsellModalTooExpensive = require(parent3.ProductPurchaseRobuxUpsell.v3.UnifiedRobuxUpsellModalTooExpensive)
local PurchasePromptLite = require(parent4.PurchasePromptLite)
local getTTIEventName = PurchasePromptLite.getTTIEventName
local TimeToInteractiveTracker = require(parent4.TimeToInteractiveTracker).TimeToInteractiveTracker
local ProductPurchaseSurface = PurchasePromptLite.Enums.ProductPurchaseSurface
local getModalShownEventData = require(parent3.Utility.getModalShownEventData)
local getUserInputEventData = require(parent3.Utility.getUserInputEventData)

local shouldShowNewUpsellModalExperiment = require(parent3.Utility.Experiments.shouldShowNewUpsellModalExperiment)
local overlayInGameMenu = require(parent3.Utility.overlayInGameMenu)

local DesktopUpsellExperiment = require(parent3.Utility.Experiments.DesktopUpsellExperiment)

local getEnableCentralOverlayForUpsellPrompt = require(parent3.Flags.getEnableCentralOverlayForUpsellPrompt)
local getAppContext = require(parent3.Utility.getAppContext)

local FFlagMobilePopularItemBadgingExperimentEnabled = require(parent3.Flags.FFlagMobilePopularItemBadgingExperimentEnabled)
local UnifiedPurchaseCompletionModalV2 = require(parent3.Generic.UnifiedPurchaseCompletionModalV2)

local RobuxUpsellFlow = Roact.Component:extend(script.Name)

local default = require(parent4.LoggingProtocol).default
local InGameRobuxUpsellEvent = require(parent.Events.InGameRobuxUpsellEvent)
local Players = game:GetService("Players")
local IntervalPerformanceTracker = require(parent4.IntervalPerformanceTracker).IntervalPerformanceTracker

local VerifiedParentalConsentDialog = require(parent4.VerifiedParentalConsentDialog)
local verifiedParentalConsentDialog = VerifiedParentalConsentDialog.VerifiedParentalConsentDialog
local UnifiedRobuxUpsellModalV2 = require(parent3.ProductPurchaseRobuxUpsell.v4.UnifiedRobuxUpsellModalV2)

local UnifiedRobuxUpsellModalTooExpensiveV2 = require(parent3.ProductPurchaseRobuxUpsell.v4.UnifiedRobuxUpsellModalTooExpensiveV2)
local cartPricingResponseLineItem = require(parent3.ProductPurchase.v4.cartPricingResponseLineItem)

local UnifiedPurchaseModalTypeEnum = require(parent3.Enums.UnifiedPurchaseModalTypeEnum)
local UnifiedPurchaseCompletionModal = require(parent3.Generic.UnifiedPurchaseCompletionModal)

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(parent4.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(parent4.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local FFlagAddPerformanceMetricsToUnifiedPurchaseModal = require(parent4.SharedFlags).FFlagAddPerformanceMetricsToUnifiedPurchaseModal
local FIntLegacyPurchaseFPSTrackingTimeout = require(parent4.SharedFlags).FIntLegacyPurchaseFPSTrackingTimeout
local FIntTTIUnifiedPurchaseSamplingRate = require(parent4.SharedFlags).FIntTTIUnifiedPurchaseSamplingRate

local FFlagAddCenterDialogForUnifiedPurchaseModal = require(parent4.SharedFlags).FFlagAddCenterDialogForUnifiedPurchaseModal

local FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint = require(parent3.Flags.FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint)

game:DefineFastFlag("DisableNonSchematizedInGameRobuxUpsellEvent", false)

local defineFastFlag = game:DefineFastFlag("FixUnifiedUpsellCompletionModal", false)
local PricingTypes = require(parent3.ProductPurchase.PricingTypes)
local UnifiedProductPurchaseModalTypes = require(parent3.ProductPurchase.v3.UnifiedProductPurchaseModalTypes)

local GetUpsellSuggestionsTypes = require(parent3.Api.PaymentsGateway.GetUpsellSuggestionsTypes)

function RobuxUpsellFlow:init()
	local props = self.props

	self.state = {
		analyticId = if props.analyticId then props.analyticId else HttpService:GenerateGUID(false),

		isDelayedInput = props.isDelayedInput,
		enableInputDelayed = false,
	}

	function self.closeModal()
		local props = self.props
		self:reportUserInput("Cancel")
		props.cancelPurchase()

		self:closeCentralOverlay()
		self:UnbindActions()
	end
end

function RobuxUpsellFlow:didMount()
	if FFlagAddPerformanceMetricsToUnifiedPurchaseModal and (self.props or {}).eventPrefix == "UACatalog" then
		IntervalPerformanceTracker:startTracking(
			"PurchaseModal_RobuxUpsellModalShown_Catalog",
			FIntLegacyPurchaseFPSTrackingTimeout,
			nil,
			true,
			true
		)
		IntervalPerformanceTracker:startTracking(
			"PurchaseModal_LegacyFlowRobuxUpsellModalShown_Catalog",
			FIntLegacyPurchaseFPSTrackingTimeout,
			nil,
			true,
			true
		)
		local ttiEventName = getTTIEventName(ProductPurchaseSurface.Catalog)
		TimeToInteractiveTracker.trackEnd(ttiEventName, {
			samplingRateOverride = FIntTTIUnifiedPurchaseSamplingRate,
		})
	end
end

function RobuxUpsellFlow:didUpdate(p, _)
	local props = self.props

	if p.purchaseState ~= props.purchaseState then
		self:reportModalShown()
		self:dispatchCentralOverlayAndRenderModal(props)
	end
end

function RobuxUpsellFlow:UnbindActions()
	if getEnableCentralOverlayForUpsellPrompt() and self.props.dispatchCentralOverlay then
		ContextActionService:UnbindAction(Constants.CLOSE_MODAL_ACTION)
	end
end

function RobuxUpsellFlow:BindCancelAction()
	if getEnableCentralOverlayForUpsellPrompt() and self.props.dispatchCentralOverlay then
		ContextActionService:BindAction(
			Constants.CLOSE_MODAL_ACTION,
			self.closeModal,
			false,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.Escape
		)
	end
end

function RobuxUpsellFlow:closeCentralOverlay()
	local props = self.props

	if getEnableCentralOverlayForUpsellPrompt() and props.dispatchCentralOverlay then
		props.dispatchCentralOverlay()
	end
end

function RobuxUpsellFlow:constructRobuxUpsellPromptAnimatorObj()
	local props = self.props
	local state = self.state

	self:BindCancelAction()

	return {
		shouldAnimate = props.shouldAnimate,
		shouldShow = props.purchaseState == RobuxUpsellFlowState.PurchaseModal,

		skipAnimation = props.useUnifiedProductPurchaseModal,
		onShown = props.isDelayedInput and function()
			self:setState({ enableInputDelayed = true })
			delay(3, function()
				self:setState({
					isDelayedInput = false,
					enableInputDelayed = false,
				})
				if props.onDelayedInputComplete then
					props.onDelayedInputComplete()
				end
			end)
		end or nil,
		onHidden = props.isDelayedInput and function()
			self:setState({
				isDelayedInput = props.isDelayedInput,
				enableInputDelayed = false,
			})
		end or nil,
		renderChildren = function()
			if props.useUnifiedProductPurchaseModal then
				if FFlagAddCenterDialogForUnifiedPurchaseModal and getAppContext() == "UA" then
					return Roact.createElement(UnifiedRobuxUpsellModalV2, {
						product = {
							model = props.model,
							itemIcon = props.itemIcon,
							itemName = props.itemName,
							itemRobuxCost = props.itemRobuxCost,
							badgeType = props.virtualItemBadgeType,
							itemPrice = props.virtualItemPrice,
						},
						userBalance = props.beforeRobuxBalance,
						upsellSuggestions = props.upsellSuggestions,
						selectedUpsellIndex = props.selectedUpsellIndex,
						onUpsellSuggestionsSelected = props.onUpsellSuggestionsSelected,
						purchaseModalType = props.unifiedProductPurchaseModalType,
						onBuyItemButtonMounted = props.onBuyItemButtonMounted,
						hideUserRobuxBalance = if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
							then props.hideUserRobuxBalance
							else nil,

						isMarketplacePurchase = if FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint
							then props.isMarketplacePurchase
							else nil,

						cartPricingResponse = props.cartPricingResponse,
						collectibleItemId = props.collectibleItemId,
						isCartPricingLoading = props.isCartPricingLoading,
						onCartOfferAppliedChanged = props.onCartOfferAppliedChanged,
						postPurchaseActions = props.postPurchaseActions,
						setPostPurchaseActions = props.setPostPurchaseActions,
						onRobloxPlusButtonActivated = props.onRobloxPlusButtonActivated,
						robloxPlusDiscountPercentage = props.robloxPlusDiscountPercentage,
						buttons = {
							buyItemActivated = function()
								self:reportUserInput("Buy")
								props.purchaseRobux()
								self:closeCentralOverlay()
							end,
							buyItemControllerIcon = props.acceptControllerIcon,
							buyItemisDelayedInput = state.isDelayedInput,
							buyItemEnableInputDelayed = state.enableInputDelayed and getAppContext() == "IN_EXPERIENCE",
							cancelPurchaseActivated = function()
								self:reportUserInput("Cancel")
								props.cancelPurchase()
								self:closeCentralOverlay()
							end,
							cancelControllerIcon = props.cancelControllerIcon,
						},
						termsOfUseActivated = props.showTermsOfUse and function()
							self:reportUserInput("TermsOfService")
							props.showTermsOfUse()
							props.flowComplete()
						end or nil,
						screenSize = props.screenSize,
					})
				end
				return Roact.createElement(UnifiedRobuxUpsellModal, {
					product = {
						model = props.model,
						itemIcon = props.itemIcon,
						itemName = props.itemName,
						itemRobuxCost = props.itemRobuxCost,
						badgeType = props.virtualItemBadgeType,
						itemPrice = props.virtualItemPrice,
					},
					userBalance = props.beforeRobuxBalance,
					upsellSuggestions = props.upsellSuggestions,
					selectedUpsellIndex = props.selectedUpsellIndex,
					onUpsellSuggestionsSelected = props.onUpsellSuggestionsSelected,
					purchaseModalType = props.unifiedProductPurchaseModalType,
					onBuyItemButtonMounted = props.onBuyItemButtonMounted,
					hideUserRobuxBalance =
						if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then props.hideUserRobuxBalance else nil,

					isMarketplacePurchase =
						if FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint then props.isMarketplacePurchase else nil,

					cartPricingResponse = props.cartPricingResponse,
					isCartPricingLoading = props.isCartPricingLoading,
					onCartOfferAppliedChanged = props.onCartOfferAppliedChanged,
					onRobloxPlusButtonActivated = props.onRobloxPlusButtonActivated,
					robloxPlusDiscountPercentage = props.robloxPlusDiscountPercentage,
					isMonthlyPrice = if FFlagLuaAppsEnablePromptVIPServerPurchase then props.isMonthlyPrice else nil,
					buttons = {
						buyItemActivated = function()
							self:reportUserInput("Buy")
							props.purchaseRobux()
							self:closeCentralOverlay()
						end,
						buyItemControllerIcon = props.acceptControllerIcon,

						buyItemisDelayedInput = state.isDelayedInput,
						buyItemEnableInputDelayed = state.enableInputDelayed and getAppContext() == "IN_EXPERIENCE",

						cancelPurchaseActivated = function()
							self:reportUserInput("Cancel")
							props.cancelPurchase()
							self:closeCentralOverlay()
						end,
						cancelControllerIcon = props.cancelControllerIcon,
					},
					termsOfUseActivated = props.showTermsOfUse and function()
						self:reportUserInput("TermsOfService")
						props.showTermsOfUse()
						props.flowComplete()
					end or nil,
					screenSize = props.screenSize,
				})
			end
			if props.useUpsellSuggestions then
				return overlayInGameMenu(Roact.createElement(RobuxUpsellModalMultiplePackage, {
					product = {
						model = props.model,
						itemIcon = props.itemIcon,
						itemName = props.itemName,
						itemRobuxCost = props.itemRobuxCost,
						badgeType = props.virtualItemBadgeType,
					},
					userBalance = props.beforeRobuxBalance,
					upsellSuggestions = props.upsellSuggestions,
					selectedUpsellIndex = props.selectedUpsellIndex,
					onUpsellSuggestionsSelected = props.onUpsellSuggestionsSelected,
					buttons = {
						buyItemActivated = function()
							self:reportUserInput("Buy")
							props.purchaseRobux()
							self:closeCentralOverlay()
						end,
						buyItemControllerIcon = props.acceptControllerIcon,

						buyItemisDelayedInput = state.isDelayedInput,
						buyItemEnableInputDelayed = state.enableInputDelayed,

						cancelPurchaseActivated = function()
							self:reportUserInput("Cancel")
							props.cancelPurchase()
							self:closeCentralOverlay()
						end,
						cancelControllerIcon = props.cancelControllerIcon,
					},
					isQuest = props.isQuest,
					isVng = props.isVng,
					screenSize = props.screenSize,
				}))
			end
			if shouldShowNewUpsellModalExperiment() or DesktopUpsellExperiment.shouldShowNewModal() then
				return overlayInGameMenu(Roact.createElement(RobuxUpsellModal, {
					product = {
						model = props.model,
						itemIcon = props.itemIcon,
						itemName = props.itemName,
						itemRobuxCost = props.itemRobuxCost,
						badgeType = props.virtualItemBadgeType,
					},
					upsell = {
						balanceAmount = props.beforeRobuxBalance,
						robuxPurchaseAmount = props.iapRobuxAmount,
						robuxPurchaseCost = props.iapCostStr,
						robuxPurchaseAmountBeforeBonus = props.iapRobuxAmountBeforeBonus,
					},
					buttons = {
						buyItemActivated = function()
							self:reportUserInput("Buy")
							props.purchaseRobux()
							self:closeCentralOverlay()
						end,
						buyItemControllerIcon = props.acceptControllerIcon,

						buyItemisDelayedInput = state.isDelayedInput,
						buyItemEnableInputDelayed = state.enableInputDelayed,

						cancelPurchaseActivated = function()
							self:reportUserInput("Cancel")
							props.cancelPurchase()
							self:closeCentralOverlay()
						end,
						cancelControllerIcon = props.cancelControllerIcon,
						opensBuyRobuxPage = DesktopUpsellExperiment.getVariant() == DesktopUpsellExperiment.variants.OpenRobuxStore,
					},
					isQuest = props.isQuest,
					isVng = props.isVng,
					termsOfUseActivated = props.showTermsOfUse and function()
						self:reportUserInput("TermsOfService")
						props.showTermsOfUse()
					end or nil,
					screenSize = props.screenSize,
				}))
			end
			return Roact.createElement(RobuxUpsellPrompt, {
				screenSize = props.screenSize,

				isDelayedInput = state.isDelayedInput,
				enableInputDelayed = state.enableInputDelayed,

				model = props.model,
				itemIcon = props.itemIcon,
				itemName = props.itemName,
				itemRobuxCost = props.itemRobuxCost,
				robuxPurchaseAmount = props.iapRobuxAmount,
				robuxPurchaseAmountBeforeBonus = props.iapRobuxAmountBeforeBonus,
				balanceAmount = props.beforeRobuxBalance,

				buyItemControllerIcon = props.acceptControllerIcon,
				cancelControllerIcon = props.cancelControllerIcon,
				itemProductId = FFlagMobilePopularItemBadgingExperimentEnabled and tostring(props.itemProductId) or nil,
				buyItemActivated = function()
					self:reportUserInput("Buy")
					props.purchaseRobux()
					self:closeCentralOverlay()
				end,
				cancelPurchaseActivated = function()
					self:reportUserInput("Cancel")
					props.cancelPurchase()
					self:closeCentralOverlay()
				end,
				termsOfUseActivated = props.showTermsOfUse and function()
					self:reportUserInput("TermsOfService")
					props.showTermsOfUse()
				end or nil,
				isQuest = self.props.isQuest,
				isVng = self.props.isVng,
			})
		end,
	}
end

function RobuxUpsellFlow:constructU13ConfirmPromptAnimatorObj()
	local props = self.props

	self:BindCancelAction()

	return {
		shouldAnimate = props.shouldAnimate,
		shouldShow = props.purchaseState == RobuxUpsellFlowState.PurchaseWarning,
		renderChildren = function()
			return Roact.createElement(U13ConfirmPrompt, {
				screenSize = props.screenSize,

				modalType = props.u13ConfirmType,

				doneControllerIcon = props.acceptControllerIcon,
				cancelControllerIcon = props.cancelControllerIcon,

				doneActivated = function()
					self:reportUserInput("Confirm")
					props.acceptPurchaseWarning()
					self:closeCentralOverlay()
				end,
				cancelActivated = function()
					self:reportUserInput("Cancel")
					props.cancelPurchase()
					self:closeCentralOverlay()
				end,
			})
		end,
	}
end

function RobuxUpsellFlow:constructPurchaseErrorPromptAnimatorObj()
	local props = self.props

	self:BindCancelAction()

	return {
		shouldAnimate = props.shouldAnimate,
		shouldShow = props.purchaseState == RobuxUpsellFlowState.Error,
		renderChildren = function()
			if props.errorType == PurchaseErrorType.NotEnoughRobuxInApp then
				if FFlagAddCenterDialogForUnifiedPurchaseModal then
					return (Roact.createElement(UnifiedRobuxUpsellModalTooExpensiveV2, {
						product = {
							model = props.model,
							itemIcon = props.itemIcon,
							itemName = props.itemName,
							itemRobuxCost = props.itemRobuxCost,
						},
						balanceAmount = props.beforeRobuxBalance,
						buttons = {
							buyItemActivated = function()
								self:reportUserInput("Buy Robux")
								props.openBuyRobux()
								props.flowComplete()
								self:closeCentralOverlay()
							end,
							cancelPurchaseActivated = function()
								self:reportUserInput("Cancel")
								props.flowComplete()
								self:closeCentralOverlay()
							end,
						},
						purchaseModalType = props.unifiedProductPurchaseModalType,
						screenSize = props.screenSize,
					}))
				end
				return (Roact.createElement(UnifiedRobuxUpsellModalTooExpensive, {
					product = {
						model = props.model,
						itemIcon = props.itemIcon,
						itemName = props.itemName,
						itemRobuxCost = props.itemRobuxCost,
					},
					balanceAmount = props.beforeRobuxBalance,
					hideUserRobuxBalance =
						if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then props.hideUserRobuxBalance else nil,

					buttons = {
						buyItemActivated = function()
							self:reportUserInput("Buy Robux")
							props.openBuyRobux()
							props.flowComplete()
							self:closeCentralOverlay()
						end,

						cancelPurchaseActivated = function()
							self:reportUserInput("Cancel")
							props.flowComplete()
							self:closeCentralOverlay()
						end,
					},
					isQuest = props.isQuest,
					screenSize = props.screenSize,
					purchaseModalType = props.unifiedProductPurchaseModalType,
				}))
			end

			if
				props.errorType == PurchaseErrorType.NotEnoughRobux
				and (shouldShowNewUpsellModalExperiment() or DesktopUpsellExperiment.shouldShowNewModal())
			then
				return Roact.createElement(RobuxUpsellModalTooExpensiveFallback, {
					product = {
						model = props.model,
						itemIcon = props.itemIcon,
						itemName = props.itemName,
						itemRobuxCost = props.itemRobuxCost,
					},
					balanceAmount = props.beforeRobuxBalance,
					doneActivated = function()
						self:reportUserInput("Done")
						props.flowComplete()
						self:closeCentralOverlay()
					end,
					doneControllerIcon = props.acceptControllerIcon,
					isQuest = props.isQuest,
					screenSize = props.screenSize,
				})
			end
			return Roact.createElement(PurchaseErrorPrompt, {
				screenSize = props.screenSize,

				errorType = props.errorType,
				economicRestrictionError = props.economicRestrictionError,

				doneControllerIcon = props.acceptControllerIcon,

				doneActivated = function()
					self:reportUserInput("Done")
					props.flowComplete()
					self:closeCentralOverlay()
				end,
			})
		end,
	}
end

function RobuxUpsellFlow:constructTwoStepRequiredAnimatorObj()
	local props = self.props

	self:BindCancelAction()

	return {
		shouldAnimate = props.shouldAnimate,
		shouldShow = props.purchaseState == RobuxUpsellFlowState.TwoStepRequired,
		renderChildren = function()
			return Roact.createElement(TwoStepReqPrompt, {
				screenSize = props.screenSize,

				doneControllerIcon = props.acceptControllerIcon,

				openSecuritySettings = function()
					self:reportUserInput("GoToSecuritySettings")
					props.openSecuritySettings()
					props.flowComplete()
					self:closeCentralOverlay()
				end,
				closePrompt = function()
					self:reportUserInput("Cancel")
					props.flowComplete()
					self:closeCentralOverlay()
				end,
			})
		end,
	}
end

function RobuxUpsellFlow:constructRobuxUpsellSuccessPromptAnimatorObj()
	local props = self.props

	self:BindCancelAction()

	return {
		shouldAnimate = props.shouldAnimate,
		shouldShow = props.purchaseState == RobuxUpsellFlowState.Success,
		renderChildren = function()
			local difference = props.beforeRobuxBalance - props.itemRobuxCost

			local balance = if difference < 0 then difference + props.iapRobuxAmount else difference

			if props.useUnifiedProductPurchaseModal then
				if defineFastFlag and getAppContext() == "UA" then
					return Roact.createElement(UnifiedPurchaseCompletionModalV2, {
						buttons = {
							onActivated = function()
								self:reportUserInput("Done")
								props.flowComplete()
								self:closeCentralOverlay()
							end,
						},
						isMultiItem = props.unifiedProductPurchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem,
						itemName = props.itemName,
					})
				end
				return Roact.createElement(UnifiedPurchaseCompletionModal, {
					buttons = {
						onActivated = function()
							self:reportUserInput("Done")
							props.flowComplete()
							self:closeCentralOverlay()
						end,
					},
					isMultiItem = props.unifiedProductPurchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem,
					itemName = props.itemName,
				})
			end
			return Roact.createElement(RobuxUpsellSuccessPrompt, {
				screenSize = props.screenSize,
				model = props.model,
				itemIcon = props.itemIcon,
				itemName = props.itemName,
				balance = balance,
				confirmControllerIcon = props.acceptControllerIcon,
				cancelControllerIcon = props.cancelControllerIcon,

				doneActivated = function()
					self:reportUserInput("Done")
					props.flowComplete()
					self:closeCentralOverlay()
				end,
				equipActivated = props.equipItem and function()
					self:reportUserInput("Equip")
					props.equipItem()
					self:closeCentralOverlay()
				end or nil,
			})
		end,
	}
end

function RobuxUpsellFlow:constructInsufficientRobuxAnimatorObj()
	local props = self.props

	self:BindCancelAction()

	return {
		shouldAnimate = props.shouldAnimate,
		shouldShow = props.purchaseState == RobuxUpsellFlowState.GenericPurchaseModal,
		renderChildren = function()
			if shouldShowNewUpsellModalExperiment() or DesktopUpsellExperiment.shouldShowNewModal() then
				return Roact.createElement(RobuxUpsellModalTooExpensive, {
					product = {
						model = props.model,
						itemIcon = props.itemIcon,
						itemName = props.itemName,
						itemRobuxCost = props.itemRobuxCost,
					},
					balanceAmount = props.beforeRobuxBalance,
					buttons = {
						buyItemActivated = function()
							self:reportUserInput("Buy Robux")
							props.openBuyRobux()
							props.flowComplete()
							self:closeCentralOverlay()
						end,
						buyItemControllerIcon = props.acceptControllerIcon,

						cancelPurchaseActivated = function()
							self:reportUserInput("Cancel")
							props.flowComplete()
							self:closeCentralOverlay()
						end,
						cancelControllerIcon = props.cancelControllerIcon,
					},
					isQuest = props.isQuest,
					screenSize = props.screenSize,
				})
			end
			return Roact.createElement(InsufficientRobuxPrompt, {
				screenSize = props.screenSize,

				robuxBalance = props.beforeRobuxBalance,

				buyRobux = function()
					self:reportUserInput("Buy Robux")
					props.openBuyRobux()
					props.flowComplete()
					self:closeCentralOverlay()
				end,
				closePrompt = function()
					self:reportUserInput("Cancel")
					props.flowComplete()
					self:closeCentralOverlay()
				end,
			})
		end,
	}
end

function RobuxUpsellFlow:constructInsufficientRobuxProductAnimatorObj()
	local props = self.props

	self:BindCancelAction()

	return {
		shouldAnimate = props.shouldAnimate,
		shouldShow = props.purchaseState == RobuxUpsellFlowState.LargeRobuxPurchaseModal,
		renderChildren = function()
			return Roact.createElement(InsufficientRobuxProductPrompt, {
				screenSize = props.screenSize,

				model = props.model,
				itemIcon = props.itemIcon,
				itemName = props.itemName,
				itemRobuxCost = props.itemRobuxCost,
				balanceAmount = props.beforeRobuxBalance,

				acceptControllerIcon = props.acceptControllerIcon,
				cancelControllerIcon = props.cancelControllerIcon,

				robuxStoreActivated = function()
					self:reportUserInput("Go to Robux store")
					props.openBuyRobux()
					self:closeCentralOverlay()
				end,
				cancelPurchaseActivated = function()
					self:reportUserInput("Cancel")
					props.flowComplete()
					self:closeCentralOverlay()
				end,
			})
		end,
	}
end

function RobuxUpsellFlow:constructLeaveRobloxPromptAnimatorObj()
	local props = self.props

	self:BindCancelAction()

	return {
		shouldAnimate = props.shouldAnimate,
		shouldShow = props.purchaseState == RobuxUpsellFlowState.LeaveRobloxWarning,
		renderChildren = function()
			return Roact.createElement(LeaveRobloxPrompt, {
				screenSize = props.screenSize,

				cancelActivated = function()
					self:closeCentralOverlay()
				end,
				continueActivated = function()
					props.openVngShop()
				end,
			})
		end,
	}
end

function RobuxUpsellFlow:constructPurchaseVPCPromptAnimatorObj()
	local props = self.props

	self:BindCancelAction()

	return {
		shouldAnimate = props.shouldAnimate,
		shouldShow = props.purchaseState == RobuxUpsellFlowState.PurchaseVPCModal,
		renderChildren = function()
			return Roact.createElement(verifiedParentalConsentDialog, {
				screenSize = props.screenSize,
				isActionable = props.openSettingsPage ~= nil,
				modalType = props.purchaseVPCType,
				onAction = props.openSettingsPage and function()
					self:reportUserInput("Confirm")
					props.openSettingsPage()
					props.flowComplete()
				end,
				onDismiss = function()
					self:reportUserInput("Cancel")
					props.cancelPurchase()
					self:closeCentralOverlay()
				end,
			})
		end,
	}
end

function RobuxUpsellFlow:dispatchCentralOverlayAndRenderModal(props)
	if not getEnableCentralOverlayForUpsellPrompt() or not props.dispatchCentralOverlay then
		return
	end

	local purchaseState = props.purchaseState

	if purchaseState == RobuxUpsellFlowState.PurchaseModal then
		props.dispatchCentralOverlay(
			Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR,
			self:constructRobuxUpsellPromptAnimatorObj()
		)
		return
	end

	if purchaseState == RobuxUpsellFlowState.PurchaseWarning then
		props.dispatchCentralOverlay(
			Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR,
			self:constructU13ConfirmPromptAnimatorObj()
		)
	end

	if purchaseState == RobuxUpsellFlowState.Error then
		props.dispatchCentralOverlay(
			Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR,
			self:constructPurchaseErrorPromptAnimatorObj()
		)
	end

	if purchaseState == RobuxUpsellFlowState.TwoStepRequired then
		props.dispatchCentralOverlay(
			Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR,
			self:constructTwoStepRequiredAnimatorObj()
		)
	end

	if purchaseState == RobuxUpsellFlowState.Success then
		props.dispatchCentralOverlay(
			Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR,
			self:constructRobuxUpsellSuccessPromptAnimatorObj()
		)
	end

	if purchaseState == RobuxUpsellFlowState.GenericPurchaseModal then
		props.dispatchCentralOverlay(
			Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR,
			self:constructInsufficientRobuxAnimatorObj()
		)
	end

	if purchaseState == RobuxUpsellFlowState.LargeRobuxPurchaseModal then
		props.dispatchCentralOverlay(
			Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR,
			self:constructInsufficientRobuxProductAnimatorObj()
		)
	end

	if purchaseState == RobuxUpsellFlowState.LeaveRobloxWarning then
		props.dispatchCentralOverlay(
			Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR,
			self:constructLeaveRobloxPromptAnimatorObj()
		)
	end

	if purchaseState == RobuxUpsellFlowState.PurchaseVPCModal then
		props.dispatchCentralOverlay(
			Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR,
			self:constructPurchaseVPCPromptAnimatorObj()
		)
	end
end

function RobuxUpsellFlow:reportModalShown()
	local props = self.props
	local state = self.state

	if not self.props.onAnalyticEvent then
		return
	end

	local modalShownEventData = getModalShownEventData(
		state.analyticId,
		props.eventPrefix,
		"RobuxUpsell",
		RobuxUpsellFlowState.toRawValue(props.purchaseState),
		HttpService:JSONEncode({
			universe_id = tostring(game.GameId),
			item_product_id = tostring(props.itemProductId),
			item_name = props.itemName,
			price = tostring(props.itemRobuxCost),
			user_balance = tostring(props.beforeRobuxBalance) or nil,
			package_robux_amount = tostring(props.iapRobuxAmount) or nil,
			package_cost = props.iapCostStr or nil,
		})
	)
	props.onAnalyticEvent("UserPurchaseFlow", modalShownEventData)
end

function RobuxUpsellFlow:reportUserInput(input_type: string)
	local props = self.props
	local state = self.state

	local userInputEventData = getUserInputEventData(
		state.analyticId,
		props.eventPrefix,
		"RobuxUpsell",
		RobuxUpsellFlowState.toRawValue(props.purchaseState),
		input_type,
		HttpService:JSONEncode({
			universe_id = tostring(game.GameId),
			item_product_id = tostring(props.itemProductId),
			item_name = props.itemName,
			price = tostring(props.itemRobuxCost),
			user_balance = tostring(props.beforeRobuxBalance) or nil,
			package_robux_amount = tostring(props.iapRobuxAmount) or nil,
			package_cost = props.iapCostStr or nil,
		})
	)
	if not game:GetFastFlag("DisableNonSchematizedInGameRobuxUpsellEvent") and self.props.onAnalyticEvent then
		props.onAnalyticEvent("UserPurchaseFlow", userInputEventData)
	end

	local userId
	if Players.LocalPlayer and Players.LocalPlayer.UserId > 0 then
		userId = Players.LocalPlayer.UserId
	end
	default:logRobloxTelemetryEvent(InGameRobuxUpsellEvent, { Enum.TelemetryStandardizedField.AddOsInfo }, {
		universe_id = game.GameId,
		price = props.itemRobuxCost,
		view_name = userInputEventData.view_name,
		purchase_event_type = userInputEventData.purchase_event_type,
		input_type = input_type,
		user_id = tostring(userId),
	})
end

function RobuxUpsellFlow:purchaseStateToOverlayState(purchaseState)
	if purchaseState == RobuxUpsellFlowState.Loading then
		return LoadingOverlayState.Loading
	elseif purchaseState == RobuxUpsellFlowState.RobuxPurchasePending then
		return LoadingOverlayState.PurchasingRobux
	elseif purchaseState == RobuxUpsellFlowState.RobuxGrantPending then
		return LoadingOverlayState.WaitingForRobux
	elseif purchaseState == RobuxUpsellFlowState.ItemPurchasePending then
		return LoadingOverlayState.PurchasingItem
	elseif purchaseState == RobuxUpsellFlowState.None then
		return nil
	end
	return LoadingOverlayState.None
end

function RobuxUpsellFlow:getChildrenElements()
	return {
		RobuxUpsellPromptAnimator = Roact.createElement(Animator, self:constructRobuxUpsellPromptAnimatorObj()),
		U13ConfirmPromptAnimator = Roact.createElement(Animator, self:constructU13ConfirmPromptAnimatorObj()),
		PurchaseErrorPromptAnimator = Roact.createElement(Animator, self:constructPurchaseErrorPromptAnimatorObj()),
		TwoStepRequiredAnimator = Roact.createElement(Animator, self:constructTwoStepRequiredAnimatorObj()),
		RobuxUpsellSuccessPromptAnimator = Roact.createElement(
			Animator,
			self:constructRobuxUpsellSuccessPromptAnimatorObj()
		),
		InsufficientRobuxAnimator = Roact.createElement(Animator, self:constructInsufficientRobuxAnimatorObj()),
		InsufficientRobuxProductAnimator = Roact.createElement(
			Animator,
			self:constructInsufficientRobuxProductAnimatorObj()
		),
		PurchaseVPCPromptAnimator = Roact.createElement(Animator, self:constructPurchaseVPCPromptAnimatorObj()),
	}
end

function RobuxUpsellFlow:render()
	local props = self.props

	local childrenElements = {}
	if not getEnableCentralOverlayForUpsellPrompt() or not props.dispatchCentralOverlay then
		childrenElements = self:getChildrenElements()
	end

	return Roact.createElement(LoadingOverlay, {
		shouldAnimate = props.shouldAnimate,
		loadingState = self:purchaseStateToOverlayState(props.purchaseState),
	}, childrenElements)
end

return RobuxUpsellFlow