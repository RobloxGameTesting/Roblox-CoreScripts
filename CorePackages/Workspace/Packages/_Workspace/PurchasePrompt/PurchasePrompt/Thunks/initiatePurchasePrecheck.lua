local Package = script.Parent.Parent
local UserInputService = game:GetService("UserInputService")

local SetButtonState = require(Package.Actions.SetButtonState)
local PurchaseWarning = require(Package.Enums.PurchaseWarning)
local ButtonState = require(Package.Enums.ButtonState)
local UpsellFlow = require(Package.Enums.UpsellFlow)
local Network = require(Package.Services.Network)
local getPurchaseWarning = require(Package.Network.getPurchaseWarning)
local getUpsellFlow = require(Package.NativeUpsell.getUpsellFlow)
local Analytics = require(Package.Services.Analytics)
local ExternalSettings = require(Package.Services.ExternalSettings)
local Thunk = require(Package.Thunk)

local SelectedRobuxPackage = require(Package.Utils.SelectedRobuxPackage)

local resolvePurchasePrecheck = require(script.Parent.resolvePurchasePrecheck)
local SetPromptState = require(Package.Actions.SetPromptState)
local PromptState = require(Package.Enums.PromptState)

local list = {
	Analytics,
	Network,
	ExternalSettings,
}

local function initiatePurchasePrecheck()
	return Thunk.new(script.Name, list, function(object, analytics)
		local state = object:getState()
		local analytics2 = analytics[Analytics]
		local network = analytics[Network]
		local externalSettings = analytics[ExternalSettings]

		local studio = externalSettings.isStudio()

		if studio then
			return resolvePurchasePrecheck(PurchaseWarning.NoAction)
		end

		local upsellFlow = getUpsellFlow(externalSettings.getPlatform())

		local productId = state.productInfo.productId
		local robuxProductId = SelectedRobuxPackage.getRobuxProductId(state)
		local productId2
		local flag = state.accountInfo.membershipType == 4

		if upsellFlow == UpsellFlow.Web then
			productId2 = SelectedRobuxPackage.getProductId(state)
			robuxProductId = nil
		else
			productId2 = nil
		end

		object:dispatch(SetButtonState(ButtonState.Disabled))
		return getPurchaseWarning(network, robuxProductId, productId2, flag)
			:andThen(function(p)
				object:dispatch(SetButtonState(ButtonState.Enabled))

				if p then
					if p.action == "U13PaymentModal" then
						analytics2.signalScaryModalShown(productId, "U13PaymentModal", robuxProductId or productId2)
						return object:dispatch(resolvePurchasePrecheck(PurchaseWarning.U13PaymentModal))
					elseif p.action == "U13MonthlyThreshold1Modal" then
						analytics2.signalScaryModalShown(
							productId,
							"U13MonthlyThreshold1Modal",
							robuxProductId or productId2
						)
						return object:dispatch(resolvePurchasePrecheck(PurchaseWarning.U13MonthlyThreshold1Modal))
					end

					if p.action == "U13MonthlyThreshold2Modal" then
						analytics2.signalScaryModalShown(
							productId,
							"U13MonthlyThreshold2Modal",
							robuxProductId or productId2
						)
						return object:dispatch(resolvePurchasePrecheck(PurchaseWarning.U13MonthlyThreshold2Modal))
					elseif p.action == "ParentalConsentWarningPaymentModal13To17" then
						analytics2.signalScaryModalShown(
							productId,
							"ParentalConsentWarningPaymentModal13To17",
							robuxProductId or productId2
						)
						return object:dispatch(
							resolvePurchasePrecheck(PurchaseWarning.ParentalConsentWarningPaymentModal13To17)
						)
					end
				end

				object:dispatch(resolvePurchasePrecheck(PurchaseWarning.NoAction))
			end)
			:catch(function(_)
				object:dispatch(SetButtonState(ButtonState.Enabled))
				object:dispatch(resolvePurchasePrecheck(PurchaseWarning.NoAction))
			end)
	end)
end

return initiatePurchasePrecheck