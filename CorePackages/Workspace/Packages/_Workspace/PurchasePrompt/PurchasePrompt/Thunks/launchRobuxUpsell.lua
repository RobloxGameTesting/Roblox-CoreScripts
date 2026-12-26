local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local Players = game:GetService("Players")
local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local SetPromptState = require(PurchasePrompt.Actions.SetPromptState)
local UpsellFlow = require(PurchasePrompt.Enums.UpsellFlow)
local PromptState = require(PurchasePrompt.Enums.PromptState)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local PurchaseFlow = require(PurchasePrompt.Enums.PurchaseFlow)
local getUpsellFlow = require(PurchasePrompt.NativeUpsell.getUpsellFlow)
local Constants = require(PurchasePrompt.Misc.Constants)
local postPurchaseWarningAcknowledge = require(PurchasePrompt.Network.postPurchaseWarningAcknowledge)
local Analytics = require(PurchasePrompt.Services.Analytics)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local Network = require(PurchasePrompt.Services.Network)
local PlatformInterface = require(PurchasePrompt.Services.PlatformInterface)
local Thunk = require(PurchasePrompt.Thunk)
local Promise = require(PurchasePrompt.Promise)

local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies
local GetFStringVNGWebshopUrl = require(parent.SharedFlags).GetFStringVNGWebshopUrl

local retryAfterUpsell = require(script.Parent.retryAfterUpsell)

local IAPExperience = require(parent.IAPExperience)
local PreparePaymentCheck = IAPExperience.PreparePaymentCheck
local GetEnableConsolePreparePaymentCheck = IAPExperience.GetEnableConsolePreparePaymentCheck

local SelectedRobuxPackage = require(PurchasePrompt.Utils.SelectedRobuxPackage)
local DesktopUpsellExperiment = IAPExperience.Utility.DesktopUpsellExperiment

local list = {
	Analytics,
	ExternalSettings,
	Network,
	PlatformInterface,
}

local function launchRobuxUpsell()
	return Thunk.new(script.Name, list, function(object, analytics)
		local analytics2 = analytics[Analytics]
		local externalSettings = analytics[ExternalSettings]
		local network = analytics[Network]
		local platformInterface = analytics[PlatformInterface]
		local state = object:getState()

		local upsellFlow = getUpsellFlow(externalSettings.getPlatform())

		local robuxProductId = upsellFlow ~= UpsellFlow.Web and SelectedRobuxPackage.getRobuxProductId(state)
		local productId = state.productInfo.productId
		if GetEnableConsolePreparePaymentCheck() and not PreparePaymentCheck(robuxProductId) then
			object:dispatch(ErrorOccurred(PurchaseError.NotEnoughRobuxNoUpsell))
			return
		end

		if state.promptState == PromptState.U13PaymentModal then
			analytics2.signalScaryModalConfirmed(productId, "U13PaymentModal", robuxProductId)
		elseif state.promptState == PromptState.U13MonthlyThreshold1Modal then
			analytics2.signalScaryModalConfirmed(productId, "U13MonthlyThreshold1Modal", robuxProductId)
		elseif state.promptState == PromptState.U13MonthlyThreshold2Modal then
			analytics2.signalScaryModalConfirmed(productId, "U13MonthlyThreshold2Modal", robuxProductId)
		elseif state.promptState == PromptState.ParentalConsentWarningPaymentModal13To17 then
			analytics2.signalScaryModalConfirmed(
				productId,
				"ConfirmedParentalConsentWarningPaymentModal13To17",
				robuxProductId
			)
		end

		if state.promptState == PromptState.U13PaymentModal then
			postPurchaseWarningAcknowledge.Post(
				network,
				postPurchaseWarningAcknowledge.UserActionType.ConfirmedU13PaymentModal
			)
		elseif state.promptState == PromptState.U13MonthlyThreshold1Modal then
			postPurchaseWarningAcknowledge.Post(
				network,
				postPurchaseWarningAcknowledge.UserActionType.ConfirmedU13MonthlyThreshold1Modal
			)
		elseif state.promptState == PromptState.U13MonthlyThreshold2Modal then
			postPurchaseWarningAcknowledge.Post(
				network,
				postPurchaseWarningAcknowledge.UserActionType.ConfirmedU13MonthlyThreshold2Modal
			)
		elseif state.promptState == PromptState.ParentalConsentWarningPaymentModal13To17 then
			postPurchaseWarningAcknowledge.Post(
				network,
				postPurchaseWarningAcknowledge.UserActionType.ConfirmedParentalConsentWarningPaymentModal13To17
			)
		end

		if externalSettings.getFFlagDisableRobuxUpsell() then
			object:dispatch(ErrorOccurred(PurchaseError.NotEnoughRobuxNoUpsell))
			return
		end

		if upsellFlow == UpsellFlow.Web then
			local requestType = state.requestType
			analytics2.signalProductPurchaseUpsellConfirmed(
				productId,
				requestType,
				SelectedRobuxPackage.getProductId(state)
			)
			if getAppFeaturePolicies().getRedirectBuyRobuxToVNG() then
				if state.promptState == PromptState.LeaveRobloxWarning then
					network.getVngShopUrl(network)
						:andThen(function(p)
							platformInterface.openVngStore(p.vngShopRedirectUrl)
							object:dispatch(SetPromptState(PromptState.UpsellInProgress))
						end)
						:catch(function()
							platformInterface.openVngStore(GetFStringVNGWebshopUrl())
							object:dispatch(SetPromptState(PromptState.UpsellInProgress))
						end)
				else
					object:dispatch(SetPromptState(PromptState.LeaveRobloxWarning))
				end
			else
				local v = { analyticId = state.purchaseFlowUUID }

				local variant = DesktopUpsellExperiment.getVariant()
				if variant == DesktopUpsellExperiment.variants.OpenRobuxStore then
					platformInterface.openRobuxStoreWithContext(v, SelectedRobuxPackage.getProductId(state))
				elseif variant == DesktopUpsellExperiment.variants.OpenPaymentsPage then
					platformInterface.openPaymentsPageWithContext(v, SelectedRobuxPackage.getProductId(state))
				else
					platformInterface.startRobuxUpsellWebByFlowWithContext(
						v,
						state.purchaseFlow,
						SelectedRobuxPackage.getProductId(state)
					)
				end
				object:dispatch(SetPromptState(PromptState.UpsellInProgress))
			end
		elseif upsellFlow == UpsellFlow.Mobile then
			local robuxProductId2 = SelectedRobuxPackage.getRobuxProductId(state)
			local productInfoProductId = state.productInfo.productId
			local requestType = state.requestType
			local localPlayer = Players.LocalPlayer

			analytics2.signalProductPurchaseUpsellConfirmed(productInfoProductId, requestType, robuxProductId2)
			if game:GetEngineFeature("NativePurchaseWithLocalPlayer") then
				platformInterface.promptNativePurchaseWithLocalPlayer(robuxProductId2)
			else
				platformInterface.promptNativePurchase(localPlayer, robuxProductId2)
			end
			object:dispatch(SetPromptState(PromptState.UpsellInProgress))
		elseif upsellFlow == UpsellFlow.Xbox then
			local robuxProductId2 = SelectedRobuxPackage.getRobuxProductId(state)
			local productInfoProductId = state.productInfo.productId
			local requestType = state.requestType

			analytics2.signalProductPurchaseUpsellConfirmed(productInfoProductId, requestType, robuxProductId2)
			object:dispatch(SetPromptState(PromptState.UpsellInProgress))
			return Promise.new(function(resolve, reject)
				local result

				local success, result2 = pcall(function()
					result = platformInterface.beginPlatformStorePurchase(robuxProductId2)
				end)

				if success then
					resolve(result)
				else
					reject(result2)
				end
			end):andThen(function(p)
				if p == Constants.PlatformPurchaseResult.PurchaseResult_Success then
					analytics2.signalXboxInGamePurchaseSuccess(productInfoProductId, requestType, robuxProductId2)
				elseif p == Constants.PlatformPurchaseResult.PurchaseResult_UserCancelled then
					analytics2.signalXboxInGamePurchaseCanceled(productInfoProductId, requestType, robuxProductId2)
				else
					analytics2.signalXboxInGamePurchaseFailure(productInfoProductId, requestType, robuxProductId2)
				end

				if
					p == Constants.PlatformPurchaseResult.PurchaseResult_Success
					or p == Constants.PlatformPurchaseResult.PurchaseResult_RobuxUpdated
				then
					return object:dispatch(retryAfterUpsell())
				end
				return object:dispatch(ErrorOccurred(PurchaseError.UnknownFailure))
			end)
		elseif upsellFlow == UpsellFlow.Unavailable then
			object:dispatch(ErrorOccurred(PurchaseError.NotEnoughRobuxNoUpsell))
		else
			warn("Need more Robux: platform not supported for Robux purchase")
		end
	end)
end

return launchRobuxUpsell