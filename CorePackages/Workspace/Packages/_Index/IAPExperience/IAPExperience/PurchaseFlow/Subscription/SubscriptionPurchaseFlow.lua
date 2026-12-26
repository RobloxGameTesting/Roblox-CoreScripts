local HttpService = game:GetService("HttpService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)

local UIBlox = require(parent4.UIBlox)
local getPartialPageModalMiddleContentWidth = UIBlox.App.Dialog.Modal.getPartialPageModalMiddleContentWidth

local SubscriptionPurchaseFlowState = require(parent.SubscriptionPurchaseFlowState)

local Animator = require(parent3.Generic.Animator)
local PurchaseErrorPrompt = require(parent3.Generic.PurchaseErrorPrompt)

local SubscriptionPurchasePrompt = require(parent3.Subscription.SubscriptionPurchasePrompt)

local formatSubscriptionPurchaseEventData = require(parent3.Utility.formatSubscriptionPurchaseEventData)

local SubscriptionPurchaseFlow = Roact.Component:extend(script.Name)

local generic = parent3.Generic
local PurchaseFlowType = require(generic.PurchaseFlowType)

local VerifiedParentalConsentDialog = require(parent4.VerifiedParentalConsentDialog)
local verifiedParentalConsentDialog = VerifiedParentalConsentDialog.VerifiedParentalConsentDialog

function SubscriptionPurchaseFlow:init()
	self.state = {
		analyticId = HttpService:GenerateGUID(false),
	}
end

function SubscriptionPurchaseFlow:didUpdate(p, _)
	local props = self.props

	if p.purchaseState ~= props.purchaseState then
		self:reportPurchaseEvent("ViewShown")
	end
end

function SubscriptionPurchaseFlow:reportUserInput(input: string)
	self:reportPurchaseEvent("UserInput", input)
end

function SubscriptionPurchaseFlow:reportPurchaseEvent(p: string, p2: string?)
	local props = self.props

	if not props.onAnalyticEvent then
		return
	end

	local result = formatSubscriptionPurchaseEventData(
		self.state.analyticId,
		p,
		SubscriptionPurchaseFlowState.toRawValue(props.purchaseState),
		p2,
		props.subscriptionProviderId,
		props.subscriptionId,
		props.name,
		props.description,
		props.period,
		props.priceTier,
		props.displayPrice
	)
	props.onAnalyticEvent("SubscriptionPurchase", result)
end

function SubscriptionPurchaseFlow:render()
	local props = self.props
	local purchaseState = props.purchaseState

	local partialPageModalMiddleContentWidth = getPartialPageModalMiddleContentWidth(props.screenSize.X)

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		SubscriptionPurchasePromptAnimator = Roact.createElement(Animator, {
			shouldShow = purchaseState == SubscriptionPurchaseFlowState.PurchaseModal,
			shouldAnimate = true,
			animateDown = partialPageModalMiddleContentWidth == 492,
			renderChildren = function()
				return Roact.createElement(SubscriptionPurchasePrompt, {
					name = props.name,
					subscriptionProviderName = props.subscriptionProviderName,
					displayPrice = props.displayPrice,
					period = props.period,
					disclaimerText = props.disclaimerText,
					description = props.description,
					itemIcon = props.itemIcon,
					disablePurchase = props.disablePurchase,
					disablePurchaseText = props.disablePurchaseText,
					shouldUseNewModalDesign = props.shouldUseNewModalDesign,
					isRobuxSubscription = props.isRobuxSubscription,
					creatorName = props.creatorName,
					creatorVerified = props.creatorVerified,

					primaryPaymentMethod = props.primaryPaymentMethod,
					secondaryPaymentMethod = props.secondaryPaymentMethod,

					isTestingMode = props.isTestingMode,
					screenSize = props.screenSize,

					purchaseSubscriptionActivated = function(p: string)
						self:reportUserInput("Subscribe")
						props.purchaseSubscription(p)
						if props.isTestingMode then
							props.flowComplete()
						end
					end,
					cancelPurchaseActivated = function()
						self:reportUserInput("Cancel")
						props.cancelPurchase()
					end,
					onReport = if props.shouldUseNewModalDesign then props.onReport else nil,
					onShare = if props.shouldUseNewModalDesign then props.onShare else nil,
				})
			end,
		}),
		PurchaseErrorPromptAnimator = Roact.createElement(Animator, {
			shouldShow = purchaseState == SubscriptionPurchaseFlowState.Error,
			shouldAnimate = true,
			renderChildren = function()
				return Roact.createElement(PurchaseErrorPrompt, {
					screenSize = props.screenSize,

					errorType = props.errorType,
					economicRestrictionError = props.economicRestrictionError,

					flowType = PurchaseFlowType.Subscription,
					doneControllerIcon = props.acceptControllerIcon,
					doneActivated = function()
						self:reportUserInput("Done")
						props.flowComplete()
					end,
				})
			end,
		}),
		PurchaseVPCPromptAnimator = Roact.createElement(Animator, {
			shouldShow = purchaseState == SubscriptionPurchaseFlowState.PurchaseVPCModal,
			shouldAnimate = true,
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
					end,
				})
			end,
		}),
	})
end

return SubscriptionPurchaseFlow