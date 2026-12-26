local Package = script.Parent.Parent

local Counter = require(Package.Enums.Counter)
local PurchaseFlow = require(Package.Enums.PurchaseFlow)
local PaymentPlatform = require(Package.Enums.PaymentPlatform)

local Analytics = require(Package.Services.Analytics)
local ExternalSettings = require(Package.Services.ExternalSettings)

local getPaymentPlatform = require(Package.Utils.getPaymentPlatform)
local getCounterCombinations = require(Package.Utils.getCounterCombinations)
local SelectedRobuxPackage = require(Package.Utils.SelectedRobuxPackage)

local Thunk = require(Package.Thunk)

local list = {
	Analytics,
	ExternalSettings,
}

local function sendCounter(p)
	return Thunk.new(script.Name, list, function(object, analytics)
		local analytics2 = analytics[Analytics]
		local externalSettings = analytics[ExternalSettings]

		local rawValue = Counter.toRawValue(p)

		local state = object:getState()

		local purchaseFlow = state.purchaseFlow
		local rawValue2 = if purchaseFlow ~= nil then PurchaseFlow.toRawValue(purchaseFlow) else nil

		local robuxPurchaseAmount = SelectedRobuxPackage.getRobuxPurchaseAmount(state)

		local platform = externalSettings.getPlatform()
		local paymentPlatform = getPaymentPlatform(platform)
		local rawValue3 = PaymentPlatform.toRawValue(paymentPlatform)

		local counterCombinations = getCounterCombinations(
			"PurchasePrompt",
			rawValue,
			rawValue3,
			rawValue2,
			robuxPurchaseAmount
		)

		for _, counterCombination in counterCombinations do
			analytics2.sendCounter(counterCombination)
		end
	end)
end

return sendCounter