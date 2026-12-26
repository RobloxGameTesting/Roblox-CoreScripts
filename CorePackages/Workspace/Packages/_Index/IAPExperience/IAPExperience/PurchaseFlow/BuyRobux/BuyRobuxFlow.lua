local HttpService = game:GetService("HttpService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)

local BuyRobuxFlowState = require(parent.BuyRobuxFlowState)

local Constants = require(parent3.Generic.Constants)
local LoadingOverlay = require(parent3.Generic.LoadingOverlay)
local LoadingOverlayState = require(parent3.Generic.LoadingOverlayState)
local BuyRobuxPage = require(parent3.BuyRobux.BuyRobuxPage)
local PurchaseErrorPrompt = require(parent3.Generic.PurchaseErrorPrompt)
local U13ConfirmPrompt = require(parent3.Generic.U13ConfirmPrompt)

local getModalShownEventData = require(parent3.Utility.getModalShownEventData)
local getUserInputEventData = require(parent3.Utility.getUserInputEventData)

local VerifiedParentalConsentDialog = require(parent4.VerifiedParentalConsentDialog)
local verifiedParentalConsentDialog = VerifiedParentalConsentDialog.VerifiedParentalConsentDialog

local BuyRobuxFlow = Roact.Component:extend(script.Name)

function BuyRobuxFlow:init()
	self.state = {
		analyticId = if self.props.analyticId then self.props.analyticId else HttpService:GenerateGUID(false),
	}
end

function BuyRobuxFlow:didUpdate(p, _)
	local props = self.props

	if p.purchaseState ~= props.purchaseState then
		self:reportModalShown()
		self:dispatchAndRenderModal(props)
	end
end

function BuyRobuxFlow:dispatchAndRenderModal(props)
	if props.purchaseState == BuyRobuxFlowState.Error then
		props.dispatchCentralOverlay(Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR, {
			shouldAnimate = props.shouldAnimate,
			shouldShow = props.purchaseState == BuyRobuxFlowState.Error,
			renderChildren = function()
				return Roact.createElement(PurchaseErrorPrompt, {
					screenSize = props.screenSize,

					errorType = props.errorType,
					economicRestrictionError = props.economicRestrictionError,

					doneControllerIcon = props.acceptControllerIcon,

					doneActivated = function()
						self:reportUserInput("Done")
						props.flowComplete()
						props.dispatchCentralOverlay()
					end,
				})
			end,
		})
		return
	end

	if props.purchaseState == BuyRobuxFlowState.PurchaseWarning then
		props.dispatchCentralOverlay(Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR, {
			shouldAnimate = props.shouldAnimate,
			shouldShow = props.purchaseState == BuyRobuxFlowState.PurchaseWarning,
			renderChildren = function()
				return Roact.createElement(U13ConfirmPrompt, {
					screenSize = props.screenSize,

					modalType = props.u13ConfirmType,

					doneActivated = function()
						self:reportUserInput("Confirm")
						props.acceptPurchaseWarning()
						props.dispatchCentralOverlay()
					end,
					cancelActivated = function()
						self:reportUserInput("Cancel")
						props.cancelPurchase()
						props.dispatchCentralOverlay()
					end,
				})
			end,
		})
		return
	end

	if props.purchaseState == BuyRobuxFlowState.PurchaseVPC then
		props.dispatchCentralOverlay(Constants.CENTRAL_OVERLAY_TYPE_ANIMATOR, {
			shouldAnimate = props.shouldAnimate,
			shouldShow = props.purchaseState == BuyRobuxFlowState.PurchaseVPC,
			renderChildren = function()
				return Roact.createElement(verifiedParentalConsentDialog, {
					screenSize = props.screenSize,
					isActionable = false,
					modalType = props.purchaseVPCType,
					onDismiss = function()
						self:reportUserInput("Close")
						props.flowComplete()
						props.dispatchCentralOverlay()
					end,
				})
			end,
		})
	end
end

function BuyRobuxFlow:reportModalShown()
	local props = self.props
	local state = self.state

	if not self.props.onAnalyticEvent then
		return
	end

	local modalShownEventData = getModalShownEventData(
		state.analyticId,
		"",
		"BuyRobux",
		BuyRobuxFlowState.toRawValue(props.purchaseState)
	)

	props.onAnalyticEvent("UserPurchaseFlow", modalShownEventData)
end

function BuyRobuxFlow:reportUserInput(input: string)
	local props = self.props
	local state = self.state

	if not self.props.onAnalyticEvent then
		return
	end

	local userInputEventData = getUserInputEventData(
		state.analyticId,
		"",
		"BuyRobux",
		BuyRobuxFlowState.toRawValue(props.purchaseState),
		input
	)

	props.onAnalyticEvent("UserPurchaseFlow", userInputEventData)
end

function BuyRobuxFlow:purchaseStateToOverlayState(purchaseState)
	if purchaseState == BuyRobuxFlowState.Loading then
		return LoadingOverlayState.Loading
	elseif purchaseState == BuyRobuxFlowState.RobuxPurchasePending then
		return LoadingOverlayState.PurchasingRobux
	elseif purchaseState == BuyRobuxFlowState.RobuxGrantPending then
		return LoadingOverlayState.WaitingForRobux
	elseif purchaseState == BuyRobuxFlowState.PurchaseWarning then
		return LoadingOverlayState.None
	elseif purchaseState == BuyRobuxFlowState.None then
		return LoadingOverlayState.None
	end
	return nil
end

function BuyRobuxFlow:render()
	local props = self.props
	local state = self.state
	local purchaseState = props.purchaseState

	local loadingState = self:purchaseStateToOverlayState(props.purchaseState)

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		BuyRobuxFrame = Roact.createElement(BuyRobuxPage, {
			showCloseButton = props.showCloseButton,
			showBackground = props.showBackground,
			isConsoleSize = props.isConsoleSize,

			robuxBalance = props.robuxBalance,
			robuxPackages = props.robuxPackages,

			robuxPackageActivated = function(p: string)
				self:reportUserInput("Confirm")
				props.purchaseRobux(p)
			end,
			onPageClose = props.onPageClose,
			hasNativePurchaseSucceeded = purchaseState == BuyRobuxFlowState.Succeed,
			shouldAnimate = props.shouldAnimate,
			analyticId = state.analyticId,
			onAnalyticEvent = props.onAnalyticEvent,
		}),
		LoadingOverlay = Roact.createElement(LoadingOverlay, {
			shouldAnimate = false,
			showOverlay = loadingState ~= nil,
			loadingState = loadingState,
		}),
	})
end

return BuyRobuxFlow